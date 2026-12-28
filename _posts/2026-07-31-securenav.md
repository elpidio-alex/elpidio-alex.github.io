---
title: "SecureNav: encrypting the requests HTTPS leaves exposed"
description: "A video claimed HTTP requests cannot be hidden. We turned that into our first-year project: a Chrome extension and a Python middleware that encrypt API calls on top of HTTPS."
date: 2026-07-31 18:00:00 +0000
last_modified_at: 2026-12-28 23:00:00 +0000
categories: [Projects]
tags: [securenav, crypto, chrome-extension, python, aes-gcm, rsa]
image:
  path: /assets/img/posts/securenav/cover.png
  alt: "SecureNav: a Chrome extension and a Python middleware, separated by a proxy that cannot read anything"
---

HTTP requests are impossible to hide.

That is, in essence, what I heard in a TikTok video by ZMB Stack, in the middle of a penetration test on a web platform. I could have scrolled on. Instead, a question stayed with me: **why not?** Why couldn't we encrypt the requests between an application and its server, so that whoever intercepts them understands nothing?

That question became SecureNav, our first-year project at IPNet. This is the whole story: the idea, the two months spent on the architecture, a first version that seemed to work but was full of holes, and the one that now holds up in front of a proxy.

> This article is dated from the end of the project, 31 July 2026. It was updated on 28 December 2026 with version 2.1.
{: .prompt-info }

## At a glance

| Item | Details |
|:---|:---|
| **Project** | SecureNav, version 2.1 |
| **Goal** | Encrypt a web application's calls to its API, on top of HTTPS |
| **Components** | Chrome extension (Manifest V3) and Python middleware |
| **Cryptography** | AES-256-GCM, RSA-OAEP, HKDF-SHA256 |
| **Context** | IPNet Institute of Technology, PPE 300 project, 2025-2026 |
| **Team** | AMOUSSOU Elpidio Alexis, KALETI Ariel, KWAMI Timothée Komi |
| **Supervision** | Daniel BATANA, with advice from Mr. AHOUNDA |
| **Tests** | 101 on the server side, 28 in a real Chromium browser |
| **Code** | [github.com/elpidio-alex/SecureNav](https://github.com/elpidio-alex/SecureNav) |

## The problem: HTTPS sometimes stops halfway

When the padlock shows up in the browser, we assume nobody can read the exchange. Along the way, that is true. But on many networks, there is a stop along the way.

An inspection proxy, for example, receives the encrypted connection, opens it, looks inside, then seals it again before passing it to the server. A load balancer can do the same. At that exact point, everything is in the clear:

- the content sent and received;
- the full address, with its parameters;
- the headers, and therefore the access tokens;
- the cookies, and therefore the sessions.

Whoever controls that equipment, or has compromised it, has nothing to break. Reading is enough. We mostly had small businesses in mind, the ones that host their management applications on a local server and run their entire activity through it.

SecureNav fits in one sentence: **encrypt a second time, inside the browser, and only decrypt right in front of the application.**

## Where the idea came from

At first, we were not supposed to build this at all.

In the first year at IPNet, each group picks one project for the year. Ours was called "development of a file encryptor with digital signature": AES and RSA combined for encryption, hashing for the signature. We even had a small program that encrypted files, and it worked.

But we wanted something to present at the JPOPE, the school's open day. We talked it over with our supervisor, then with Mr. AHOUNDA, another supervisor at IPNet. Through those discussions, the idea of encrypting requests rather than files took shape. It met the question that video had left me with.

The building blocks stayed the same: AES, RSA, hybrid encryption. The ground they stood on changed completely.

## Two months for one diagram

The project was approved step by step. The first step, understanding the protocols, went through. The second, the architecture, held us for about two months, between classes and exams. We had to present it roughly four times.

The criticism never changed: our diagram did not explain how the system worked. We kept drawing a **network architecture**, with machines, ports and arrows. It showed where things were, but not the part that mattered: **how the keys are exchanged.**

At the time, it was frustrating. Looking back, it was the right question. In an encryption system, the machines are a detail. Everything comes down to three answers: who creates the key, who receives it, and who can see it go by.

![Version 1 diagram, in French: client zone with Chrome, service worker and local proxy, server zone with middleware, backend and keys](/assets/img/posts/securenav/v1-architecture.png){: .shadow .rounded-10 }
_The version 1 architecture, as it appears in our first deployment manual (in French)_

Here is the diagram I wish I had known how to draw back then. It shows nothing but the key exchange:

![Sequence diagram: the public key is verified, the extension encrypts a secret with RSA, the middleware opens it and replies with a second key](/assets/img/posts/securenav/echange-cles-en.svg){: .shadow .rounded-10 }
_The full journey of one call in the current version_

## Version 1: it works, so we're done?

Once the architecture was approved, we moved on to the code, then to a small deployment on two virtual machines: a Windows Server for the server, and a Windows machine for the employee's workstation. We put a small site on the server and sent requests.

![Windows Server terminal: the three tasks SecureNavBackend, SecureNavHTTP and SecureNavMiddleware are running](/assets/img/posts/securenav/v1-serveur-taches.png){: .shadow .rounded-10 }
_Server side: the three components start with Windows_

![SecureNav 1.0 extension menu showing the ACTIF (active) state](/assets/img/posts/securenav/v1-extension-active.png){: .shadow .rounded-10 }
_Workstation side: the extension is active_

Then came the deployment manual, the tests in front of our teacher, and the presentation, which went well. The project was approved.

And yet, look closely at this screenshot. It comes from our manual, at the "full pipeline test" step:

![Version 1 test page: the displayed response contains ciphertext, encrypted_key, iv and the symmetric mode](/assets/img/posts/securenav/v1-test-cle-visible.png){: .shadow .rounded-10 }
_The version 1 test, right after clicking "Tester le chiffrement" (test the encryption)_

There are two problems in this picture.

**The first one is obvious.** The page displays encrypted text. The extension did encrypt the request, but it never decrypted the response: the application received a packet it could not read.

**The second one is far worse.** The `encrypted_key` field does not live up to its name. In `symmetric` mode, the server put the AES key there **in the clear**, right next to the message it protects. It is an armoured door with the key taped to it. Our own code said so, in a comment ("AES key in the clear"):

```python
return {
    'encrypted_key': handler.get_key(),  # clé AES en clair
    'iv':            iv,
    'ciphertext':    ciphertext
}
```

We had noticed that the response stayed encrypted. But the step was already approved, and I did not push further. That is exactly how a flaw survives: not because nobody sees it, but because everything else seems to work.

## The autopsy

In December, I reopened the project and analysed it as if it were someone else's. The list was long.

| Version 1 flaw | Consequence | Fix |
|:---|:---|:---|
| AES key sent along with the response | Every response readable by whoever intercepts it | One key per direction, and the response key never travels |
| Responses never decrypted | Unusable application | The extension decrypts and hands back a normal response |
| Fallback to clear text on error | Triggering a failure was enough to read everything | The call fails, and the server refuses clear text |
| AES-CBC without authentication | A modified frame could go through | AES-GCM: a single changed byte is detected |
| No replay protection | A copied request was accepted a second time | Authenticated timestamp and single-use identifier |
| Server's private key present on the client machine | One stolen workstation was enough to decrypt everything | It no longer leaves the server |
| Project folder served on port 5500 | The private key could be downloaded without a password | Only the test page is served, and the old key is retired |
| Plain HTTP transport | The public key could be swapped on the way | HTTPS required, and the key fingerprint is pinned |
| Extension active on every site | Risk of breaking any website | Only the declared API is affected |
{: .wrap-table }

My favourite one to tell is the clear-text fallback, because it starts from a good intention. If encryption failed, the extension sent the request normally, so as not to bother the user:

```javascript
} catch (error) {
  console.error('[SecureNav] ERREUR CHIFFREMENT :', error.message, error);
  return originalFetch(input, init);   // the request leaves in the clear
}
```

So an attacker did not need to break AES. Making the encryption fail was enough. **Security that steps aside when something goes wrong is not security.**

## Version 2: starting again from the keys

I rewrote the protocol. All of the code, from version 1 to version 2.1, was written with the assistance of Claude, an AI.

![SecureNav 2.1 architecture: web page, Chrome extension, proxy that only sees encrypted frames, Python middleware and API](/assets/img/posts/securenav/architecture-en.svg){: .shadow .rounded-10 }
_The current architecture_

### One secret per call

For each call, the extension draws 32 random bytes. That secret does not encrypt anything directly. It goes through HKDF, which derives separate keys from it: one for the request, one for the response.

```javascript
const secret = crypto.getRandomValues(new Uint8Array(32));
const material = await subtle.importKey('raw', secret, 'HKDF', false, ['deriveKey']);
const [requestKey, responseKey, encrypted] = await Promise.all([
  deriveKey(material, 'request', 'encrypt'),
  deriveKey(material, 'response', 'decrypt'),
  subtle.encrypt({ name: 'RSA-OAEP' }, publicKey, secret)
]);
```

Only the secret travels, encrypted with the server's RSA public key. The middleware opens it with its private key, runs the same computation and gets the same two keys. The response key therefore **never** needs to travel. The version 1 hole was not patched: it no longer has a reason to exist.

### Why two algorithms

| Algorithm | Strength | Limit | Role here |
|:---|:---|:---|:---|
| **RSA** | Encrypts without sharing a secret beforehand | Slow, and limited to small messages | Carry 32 bytes |
| **AES-GCM** | Very fast, and detects any modification | Both sides need the same key | Encrypt the data |
{: .wrap-table }

This is hybrid encryption: RSA carries the key, AES carries the data. It is also what our original file encryptor did. The idea was not wasted.

### What actually travels

Here is a real frame, captured during a test and split field by field:

![Breakdown of a frame: SNV2 marker, key id, timestamp, length, encrypted secret, IV and encrypted request](/assets/img/posts/securenav/trame-en.svg){: .shadow .rounded-10 }
_The 551 bytes of one API call_

The beginning stays readable, because the server has to know which key to use and when the request was made. But AES-GCM authenticates it: you can read it, not change it. The method, the URL, the headers, the API cookies and the body are all in the unreadable part.

### Replay

Encrypting is not enough. Picture a request that says "transfer 50,000 FCFA", perfectly encrypted. An attacker cannot read it, but can copy it and send it ten times.

So the server checks the timestamp, then records an identifier derived from the secret. If it sees it again, it refuses:

```python
if replay_id in self._seen:
    raise ProtocolError("replayed_request")
```

The order matters: the identifier is only recorded **after** the frame has been verified. Otherwise, anyone could fill that memory with junk frames.

### The flaw I had let through

Version 2.0 looked finished. Reading it again with hostile eyes, one detail stood out: cookies still travelled outside the tunnel, protected by HTTPS alone.

And the server's public key is, by definition, public. A proxy that reads a session cookie can build **its own** request, encrypt it properly and pass for the user. The test confirmed it: a request forged with someone else's cookie was accepted.

In version 2.1, the API cookies travel inside the encrypted frame. The extension keeps them in memory, and pages have no access to them. The lesson is clear: the best encryption in the world is worth nothing if the access badge travels beside it.

## The proof

A security promise is only worth something once you try to break it. So I placed a proxy that decrypts HTTPS between the browser and the server, precisely the kind SecureNav was designed against. Then I sent "Bonjour SecureNav" ("Hello SecureNav").

![Top: the readable request sent by the page. Bottom: the same request as seen by the proxy, unreadable bytes](/assets/img/posts/securenav/preuve-en.svg){: .shadow .rounded-10 }
_The same request, seen from both sides_

| Searched for in the 11,038 bytes read by the proxy | Found |
|:---|:---:|
| The message "Bonjour SecureNav" | No |
| The session cookie | No |
| The path `/api/test` | No |
| The parameter `source=page` | No |

Meanwhile, in the browser, the application works normally:

![Version 2 test page: the server's response is readable and contains the message Bonjour SecureNav](/assets/img/posts/securenav/v2-page.png){: .shadow .rounded-10 }
_The page finally receives a readable response_

![SecureNav 2.1 extension menu, in French: active protection, key fingerprint, key verified by pinning](/assets/img/posts/securenav/v2-extension.png){: .shadow .rounded-10 }
_The fingerprint starts with `35a5e650cb8b9784`: that is the key id found in the frame above_

And if you try to call the API directly, without the extension, the server answers with a 426 error: `encryption_required`.

These checks are automated: 101 tests on the server side and 28 in a real Chromium, run again by GitHub on every push. They cover replay, frame tampering, a fake server, clear-text calls and a key change during use.

## So, was the video wrong?

Yes and no, and that is the most interesting thing this project taught me.

**No**, because the user sitting in front of the browser will always be able to see their own requests. They only have to look before the encryption happens. If an application relies on the secrecy of its requests to protect itself from its own users, it has already lost. On that point, the sentence is right.

**Yes**, because along the way, against someone who controls neither the workstation nor the server, a request can be made unreadable, even once HTTPS has been opened. That is what SecureNav does.

So the real question is not "can a request be hidden?", but "**hidden from whom?**".

## What SecureNav does not do

> SecureNav is an academic project. It should be audited by an independent third party before any use with sensitive data.
{: .prompt-warning }

- **It does not stop an active proxy.** Equipment able to modify the web page can slip in its own script and read the data before it is encrypted. SecureNav protects against those who watch, not those who rewrite.
- **It only encrypts API calls.** Pages, images and scripts go through ordinary HTTPS.
- **It does not protect a compromised workstation.** Spyware sees what the user sees.
- **It has no forward secrecy.** If the private key is stolen one day, old recorded exchanges could be decrypted.
- **It still lacks real-world trials.** Version 2.1 was tested on a single machine. Installation as a Windows service, AWS KMS and deployment through group policy remain to be tried in real conditions.

## A good project, but not a product

In the end, SecureNav was not presented at the JPOPE. We wanted to bring a project a company would agree to pay for. Yet in Togo, we could not see any small business buying SecureNav, for a simple reason: most would not know what it is for.

No cryptography course teaches that lesson. You can solve a real problem and stay invisible, because the people who have it do not know they have it. That thinking led to another project, [LockFile, which I cover in the next article](/posts/lockfile/).

As for SecureNav, it stops here. It was a school project, and it is finished.

## What I take away

- **Draw the keys before the machines.** It took us about four presentations to understand, but I will not forget it.
- **"It works" and "it is secure" are two different sentences.** Version 1 worked well enough to be approved.
- **Fail loudly.** A security system in trouble must stop, not carry on without protection.
- **Review your work like an attacker.** The worst flaws were in my own code, sometimes flagged by a comment.
- **Write down the limits.** A security tool that claims to cover everything is more dangerous than no tool at all.

## Going further

![Three pages of the deployment manual: cover, architecture and server installation](/assets/img/posts/securenav/manuel-apercu.png){: .shadow .rounded-10 }
_The version 2.1 deployment manual (in French)_

| Document | Content | Link |
|:---|:---|:---|
| **Architecture** | Deployment diagram and request flow, 2 pages, in French | [Download the PDF](/assets/docs/securenav/architecture-securenav-2.1.pdf) |
| **Deployment manual** | Installation, configuration, troubleshooting and operation, 14 pages, in French | [Download the PDF](/assets/docs/securenav/manuel-deploiement-securenav-2.1.pdf) |
| **Source code** | Extension, middleware, tests and documentation | [View on GitHub](https://github.com/elpidio-alex/SecureNav) |
{: .wrap-table }

## Thank you

SecureNav is a group project. I carried the architecture and the code; **KALETI Ariel** and **KWAMI Timothée Komi** contributed to the project documents, such as the bill of materials and the pro forma invoice. My thanks to them.

Thank you to **Daniel BATANA**, our supervisor, and to **Mr. AHOUNDA**, whose discussions with us gave birth to the idea. And thank you to those who sent us back to our diagram again and again: they were right.
