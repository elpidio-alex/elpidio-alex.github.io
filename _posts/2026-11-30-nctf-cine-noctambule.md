---
title: "NCTF 2026: cine-noctambule (obfuscated JS + hidden endpoint)"
description: "Obfuscated JavaScript, a hidden endpoint and a fake flag for players in a hurry."
date: 2026-11-30 12:10:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, web]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Web (easy, 100 pts) |
| **Flag** | `NCTF{345b50b51c0d079db4cfbeab}` |
| **Solved By** | **5KY11D01** |

---

![cine-noctambule: overview](/assets/img/posts/nctf/nctf-cine-noctambule-01-brief.svg){: .shadow .rounded-10 }


### cine-noctambule write-up

A local-cinema site hides a secret in its JavaScript and a hidden endpoint to call correctly. A fake flag is planted to trap hasty players.

> The instance URL below is per-player and ephemeral.
{: .prompt-info }

#### Reconnaissance

Reading the homepage source reveals a debug comment:

```html
<!-- TODO(dev): remove this debug script -->
<script src="/script.js"></script>
```

`script.js` is obfuscated (packed with a final `eval(...)`).

#### Deobfuscation

Replacing the final `eval(` with `console.log(` and running it under Node prints the original code, which contains two things:

```javascript
// 1) a FAKE flag (decoy)
var fake = "NCTF{th1s_1s_n0t_7h3_r34l_fl46}";   // "this is not the real flag"
// 2) a hidden endpoint
var xhr = new XMLHttpRequest();
xhr.open("GET", "/keys.php");
```

The displayed flag is a trap. The real path goes through `/keys.php`.

#### Exploitation

A GET to `/keys.php` returns a hex string; decode it:

```bash
curl -s https://hhycddgiet2o7ilk.t.ctf.tg/keys.php
echo "7072306a336374307230305f6d613574337230306d5f6b3379" | xxd -r -p ; echo
# pr0j3ct0r_r00m_ma5t3r_k3y
```

Submit that key back via POST to "enter the projection room":

```bash
curl -s -X POST -d "key=pr0j3ct0r_r00m_ma5t3r_k3y" https://hhycddgiet2o7ilk.t.ctf.tg/keys.php
# NCTF{345b50b51c0d079db4cfbeab}
```

**Flag:** `NCTF{345b50b51c0d079db4cfbeab}`

#### The logic and the flaws

Security by obscurity plus a decoy. A debug script left in production (revealed by an HTML comment) is reversible (obfuscation protects nothing, it just slows the reader) and exposes a hidden `/keys.php` endpoint. The logical flaw: `/keys.php` hands out the secret (the hex key) to anyone who asks, then accepts that same secret to release the flag. The fake flag traps those who stop too early. Everything was client-side reachable, nothing truly protected.

#### How to fix every flaw

- **Never leave debug code in production.** Remove `script.js` and `TODO` comments; a secret must never transit through the user's browser.
- **Do not rely on obfuscation.** Anything sent to the client (JS, keys, endpoints) is readable; keep secrets server-side.
- **Rework `/keys.php` logic:** an endpoint should not hand out a secret then accept it as proof of identity. Access to the flag must depend on real server-side authentication/authorization, not a publicly retrievable key.
- **Remove the decoys**, which add no security.


![cine-noctambule: exploit run](/assets/img/posts/nctf/nctf-cine-noctambule-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
