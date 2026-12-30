---
title: "ESIG Tech Arena CTF 2026: Crypto AES"
description: "An AES key derived from the MD5 of a dictionary word, in ECB mode."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | ESIG Tech Arena CTF 2026 |
| **Category** | Cryptography |
| **Team** | Chibrax2000 |
| **Flag** | `ESIGctf{3cb_m0d3_f41ls}` |
| **Solved By** | **5KY11D01** |

---

This challenge gives us a `crypto-aes.zip` archive, which we unpack with `unzip`. We obtain:

![The two extracted files](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_50.png)
{: .shadow .rounded-10 }

We notice two files: `hint.txt` and `message.enc`. We read them with `cat`:

![The hint and the encrypted message](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_51.png)
{: .shadow .rounded-10 }

The hint is very explicit, so we can search for the password directly.

This command filters rockyou:

```bash
grep -E '^foo[a-zA-Z]{5}$' /usr/share/wordlists/rockyou.txt
```

Here is the output:

![The filtered rockyou candidates](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_52.png)
{: .shadow .rounded-10 }

Out of everything we have, the one tagged "very common" is football, so we go with that as our working option.

Now we assume the AES key is derived by taking the MD5 hash of the password, a common assumption for this kind of challenge, and in most of them it is exactly that.

So we head to:

[MD5](https://www.dcode.fr/hash-md5)

![Computing the MD5 of the password](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_53.png)
{: .shadow .rounded-10 }

**1 - Green:** we type football there.

**2 - Orange:** we click encrypt.

**3 - Purple:** we get our MD5 hash.

Now we head to my favourite tool: CyberChef.

[CyberChef](https://gchq.github.io/CyberChef/)

**1 -** We pick AES Decrypt.

**2 -** We load `message.enc` as the input.

**3 -** We put the MD5 hash of football in the key field.

**4 -** We pick ECB mode.

**5 -** We set the IV to 0.

**6 -** We set Input and Output to raw.

Then we get the result:

![The decrypted flag in CyberChef](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_54.png)
{: .shadow .rounded-10 }

The flag appears: ESIGctf{3cb_m0d3_f41ls}

The flag name says it all: ECB mode fails. Deriving an AES key from the unsalted MD5 of a dictionary word, and using ECB on top, means the whole thing falls to a single wordlist guess. A real design needs a random key (or a salted KDF like PBKDF2/scrypt) and an authenticated mode such as AES-GCM.

### `ESIGctf{3cb_m0d3_f41ls}`

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
