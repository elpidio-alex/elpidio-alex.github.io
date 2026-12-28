---
title: "IPNET CYBER BATTLE 2026: Trust the Process (Misc)"
description: "A short misc challenge: identify a hash, recognise MD5, and crack it with an online lookup."
date: 2026-08-29 10:30:00 +0000
categories: [Writeups, IPNET CYBER BATTLE 2026]
hidden: true
tags: [ctf, ipnet-cyber-battle, misc, md5, hash]
image:
  path: /assets/img/posts/ipnet-cyber-battle-2026/trust-the-process-01.png
  alt: The MD5 lookup result on dcode
---

A quick misc challenge to warm up. The whole thing is one hash to recognise and reverse.

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET CYBER BATTLE 2026 |
| **Category** | Misc |
| **Flag** | `IPNET{letmein}` |
| **Solved by** | **5KY11D01** |

---

## Challenge Description

> Catch me now:
>
> `0d107d09f5bbe40cade3de5c71e9e9b7`

---

## Solution

We are given a single string and nothing else. The first job is to figure out what kind of encoding or hash it is.

I head to the dcode site, to its cipher identification section:

- [Cipher Identifier](https://www.dcode.fr/cipher-identifier)

Pasting `0d107d09f5bbe40cade3de5c71e9e9b7` and clicking **Analyze**, the result points to **MD5**. That is consistent with the shape of the string: 32 hexadecimal characters, which is exactly the length of an MD5 digest.

MD5 is a one-way hash, so you cannot mathematically invert it. But it is old and extremely common, so for ordinary words the value is almost always already in public lookup databases. We go to dcode's MD5 tool:

- [MD5](https://www.dcode.fr/md5-hash)

We submit the hash and get the answer:

![The MD5 lookup result on dcode](/assets/img/posts/ipnet-cyber-battle-2026/trust-the-process-01.png){: .shadow .rounded-10 }

The cleartext behind the hash is `letmein`, so the flag is:

```text
IPNET{letmein}
```

The lesson is the same one MD5 keeps teaching: it is not suitable for anything that must stay secret. For a short, common word, the digest is reversible in seconds through a simple online lookup, because the whole internet has already precomputed it.

Challenge solved by **5KY11D01**.
