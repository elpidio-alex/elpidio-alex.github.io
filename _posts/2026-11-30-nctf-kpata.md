---
title: "NCTF 2026: Kpata (Manger attack on RSA-OAEP)"
description: "One leaked bit is enough to decrypt RSA-OAEP without the key: Manger's attack."
date: 2026-11-30 11:10:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Crypto (medium/hard) |
| **Flag** | `NCTF{...}` (per-instance) |
| **Solved By** | **5KY11D01** |

---

![Kpata: overview](/assets/img/posts/nctf/nctf-kpata-01-brief.svg){: .shadow .rounded-10 }


### Kpata write-up

The service decrypts an RSA-**OAEP** ciphertext and exposes an **oracle** that reveals a **single** fact: is the **first byte** of the decrypted block (before OAEP decoding) **zero** or not? This tiny leak is enough to rebuild the whole plaintext, without ever knowing the private key. This is **Manger's attack** (2001).

#### Quick refresher

- RSA: ciphertext `c = m^e mod n`. You can multiply the plaintext by a known constant `f` **blindly**: `c' = c * f^e mod n` decrypts to `m * f mod n`. This is RSA **malleability**.
- OAEP requires that, after decryption, the block starts with a `0x00` byte. So the oracle tells us whether `m * f mod n < B`, where `B = 2^(8*(k-1))` (`k` = module size in bytes). It is an **inequality**.

#### The attack (idea)

By cleverly choosing the multipliers `f` and observing "< B" or ">= B", we **bracket** `m` by bisection. In about `log2(n)` requests (here roughly 1000-1100 for RSA-1024), the interval collapses to a single value: we recover the full OAEP block, which we then **decode** (MGF1/SHA-256) to get the message and the flag.

#### Exploitation

1. Fetch the parameters: `GET /challenge` gives `n`, `e`, `c`.
2. Implement the oracle:

   ```python
   import requests
   def oracle(f):
       cc = (c * pow(f, e, n)) % n
       r = requests.get(URL + "/oracle", params={"c": cc})
       return r.json()["valid"]   # True if first byte is zero (m*f < B)
   ```

3. Run the **three Manger steps** (f1 to find a multiplier crossing B; f2 to frame around n/B; f3: fine bisection narrowing `[mmin, mmax]`):

   ```python
   k = (n.bit_length()+7)//8
   B = 1 << (8*(k-1))
   # Step 1: double f1 while oracle(f1) is true
   # Step 2: search f2 near (n+B)//B
   # Step 3: shrink the interval until mmin == mmax
   m = mmin
   ```

   The exact algorithm is from the paper *"A Chosen Ciphertext Attack on RSA Optimal Asymmetric Encryption Padding (OAEP) as Standardized in PKCS #1 v2.0"*, Manger, CRYPTO 2001.
4. **OAEP-decode** the recovered block `m` (split `maskedSeed` / `maskedDB`, unmask through MGF1-SHA256, recover `seed` and `DB`, strip the `0x01` padding) to get the plaintext, and the flag.

#### The logic behind the challenge

The challenge shows that a **tiny oracle** (one bit: "is the first byte zero?") is **catastrophic** in crypto. It is the "OAEP" counterpart of Bleichenbacher's attack on PKCS#1 v1.5. The deep lesson: the security of a scheme collapses if the implementation **leaks** the reason a decryption failed (a different error message, response time, HTTP code, and so on). The player also handles RSA **malleability**, at the heart of many attacks, and learns that "using OAEP" is not enough if an oracle exists.

#### How to defend against it

Make decryption **indistinguishable** on failure: same response, same timing, no detail about which step failed (exactly what PKCS#1 v2.2 recommends against Manger). Ideally, **do not expose** a decryption oracle at all; if a service must decrypt, use an **authenticated** scheme (for example RSA-KEM hybrid encapsulation plus AEAD) where a tampered ciphertext is rejected by authentication before any information leaks.


![Kpata: exploit run](/assets/img/posts/nctf/nctf-kpata-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
