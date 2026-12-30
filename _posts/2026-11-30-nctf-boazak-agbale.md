---
title: "NCTF 2026: boazak-agbale (MD5 length-extension forgery)"
description: "Forging a valid MD5(secret + message) signature without the secret, by length extension."
date: 2026-11-30 12:20:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, crypto]
math: true
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Crypto (length extension) |
| **Flag** | `NCTF{f30e4622da5acde270fc4771}` |
| **Solved By** | **5KY11D01** |

---

![boazak-agbale: overview](/assets/img/posts/nctf/nctf-boazak-agbale-01-brief.svg){: .shadow .rounded-10 }


### boazak-agbale write-up

A server accepts a signed message such as `user=guest` with a signature `MD5(secret + message)`. We make it accept `user=admin` without knowing the secret, via a length-extension attack. The instance flag value is per-player.

> The flag value is per-player; rerun the method on your own instance.
{: .prompt-info }

#### The vulnerability

The MAC is `signature = MD5(secret + message)`. MD5 processes data in 64-byte blocks and exposes its internal state as the final digest. If an attacker knows a valid signature **and** the secret length, they can resume the computation and append their own data, producing a valid signature for:

```text
secret + message + PADDING + attacker_data
```

where `PADDING` is MD5's glue padding. Starting from the signature of `user=guest`, we append `&user=admin`; many servers read the last `user=...`, so admin wins.

The specific twist: the server does `bytes.fromhex(msg)`, expecting the message in **hex**. This matters because the padding contains non-printable bytes (`0x80`, `0x00`) that survive hex encoding but not naive URL encoding.

#### Exploitation

The secret length is unknown, so we brute-force it from 0 to 64 using `hashpumpy`:

```python
import hashpumpy, requests, re
B = "https://<instance>.t.ctf.tg"
known_sig = "fd92543334a3d1b61b24be404ddaadef"   # MD5(secret + "user=guest")
known_msg = b"user=guest"
append    = b"&user=admin"

for secret_len in range(0, 65):
    new_sig, new_msg = hashpumpy.hashpump(known_sig, known_msg, append, secret_len)
    r = requests.get(f"{B}/admin", params={"msg": new_msg.hex(), "sig": new_sig}, timeout=20)
    if "NCTF{" in r.text:
        print(secret_len, re.search(r"NCTF\{[^}]+\}", r.text).group(0)); break
```

Output:

```
16 NCTF{f30e4622da5acde270fc4771}
```

At `secret_len = 16` the server returns 200 and the flag. The forged message is `user=guest` + `\x80\x00...` (MD5 padding) + `&user=admin`, sent as hex with the recomputed signature. **Flag:** `NCTF{f30e4622da5acde270fc4771}`

#### The logic and the flaws

The flaw is a home-made MAC of the form `MD5(secret + message)`, vulnerable to length extension: because MD5 (and SHA-1, SHA-256) exposes its internal state as the output, an attacker knowing a valid signature and the secret length can extend the message and compute a valid signature without the secret. Extending `user=guest` with `&user=admin` yields admin. The hex decoding (`bytes.fromhex`) lets the non-printable padding bytes pass through intact.

#### How to fix every flaw

- **Never use `hash(secret + message)` as a signature.** Use **HMAC** (`hmac.new(secret, message, hashlib.sha256)`), designed to resist length extension.
- **Compare signatures in constant time** (`hmac.compare_digest`) to avoid timing attacks.
- **Canonicalize and validate signed data:** parse parameters properly and reject duplicate keys (two `user=`), so an appended `&user=admin` cannot override the legitimate value.
- **Drop MD5** for any security use; prefer SHA-256/SHA-3 via HMAC.


![boazak-agbale: exploit run](/assets/img/posts/nctf/nctf-boazak-agbale-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
