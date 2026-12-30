---
title: "NCTF 2026: Shallow Fords (smooth-order Diffie-Hellman, Pohlig-Hellman)"
description: "A Diffie-Hellman whose order factors too well: Pohlig-Hellman recovers the secret."
date: 2026-11-30 13:00:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Crypto (medium, 200 pts) |
| **Flag** | `NCTF{the_deep_river_was_forded_by_shallow_crossings}` |
| **Solved By** | **5KY11D01** |

---

![Shallow Fords: overview](/assets/img/posts/nctf/nctf-shallow-fords-01-brief.svg){: .shadow .rounded-10 }


### Shallow Fords write-up

The theme is a river and a griot whose secret "travels in the deep current" and "cannot be crossed". Behind the story is **Diffie-Hellman**. We get `pubkey.txt` (the numbers `p`, `g`, `A`, `g_q`) and `river.enc` (AES-encrypted data), plus a TLS oracle. The goal: recover the private secret `x`, derive the AES key, and decrypt `river.enc`. The designer chose insecure parameters, so the secret falls in milliseconds.

#### The weakness: smooth order

Diffie-Hellman security rests on the discrete log, whose hardness depends on the factorization of `p - 1`. Here `p - 1 = M * q` where `M = 2*3*5*7*11*13*17*19*23*29*31*37*41*43` (only tiny primes, the **smooth** part, about 54 bits) and `q` is a 160-bit prime. The griot assumed the secret lived in the strong part `q`, but `x` is actually small enough to fit entirely within `M`, so **Pohlig-Hellman** recovers it: split the big discrete log into one small log per tiny prime, solve each, and recombine with the Chinese Remainder Theorem (CRT).

The TLS oracle (`ncat --ssl ... 1337`) and the per-connection `g_q` were a red herring: the real solution needs only `pubkey.txt` and `river.enc`.

#### AES details

`river.enc` is AES-256-CBC: the key is `SHA-256(x as bytes)`, and the IV is the first 16 bytes of the file (the ciphertext starts after them).

#### Solve script

```python
#!/usr/bin/env python3
import hashlib, math
from functools import reduce
from Crypto.Cipher import AES
from Crypto.Util.number import long_to_bytes

p = 18736736941112975355948146170840899734557629462200018283315496531
g = 16326998516218999779682044863524121912387380625157210997950312047
A = 9834203014839060825352429660836264532717980906418421253742877219
primes = [2,3,5,7,11,13,17,19,23,29,31,37,41,43]      # smooth part of p-1

def bsgs(h, t, order):          # baby-step giant-step: solve h^e = t (small order)
    m = int(math.isqrt(order)) + 1
    table = {}; cur = 1
    for j in range(m):
        table.setdefault(cur, j); cur = (cur*h) % p
    factor = pow(pow(h, m, p), p-2, p)
    gamma = t
    for i in range(m):
        if gamma in table: return i*m + table[gamma]
        gamma = (gamma*factor) % p
    return None

residues, mods = [], []
for pr in primes:
    h  = pow(g, (p-1)//pr, p)    # element of exact order pr
    tt = pow(A, (p-1)//pr, p)
    residues.append(bsgs(h, tt, pr)); mods.append(pr)   # x mod pr

def crt(res, mod):
    N = reduce(lambda a,b:a*b, mod); x = 0
    for r, m_ in zip(res, mod):
        Ni = N//m_; x += r*Ni*pow(Ni, -1, m_)
    return x % N

x = crt(residues, mods)
print("g^x == A ?", pow(g, x, p) == A)

data = open("river.enc", "rb").read()
key  = hashlib.sha256(long_to_bytes(x)).digest()
iv   = data[:16]
pt   = AES.new(key, AES.MODE_CBC, iv).decrypt(data[16:])
print("FLAG:", pt)
```

Output:

```
g^x == A ? True
FLAG: b'NCTF{the_deep_river_was_forded_by_shallow_crossings}\x0c...'
```

The `\x0c` bytes are PKCS#7 padding. **Flag:** `NCTF{the_deep_river_was_forded_by_shallow_crossings}`

#### The logic and the flaws

The challenge is a homemade Diffie-Hellman. The designer chose a `p` with `p - 1 = M * q` where `M` is entirely small primes (smooth-order group), and a **small secret `x`** that fits in `M`. Those two mistakes make the discrete log trivial through Pohlig-Hellman. The "deep current `g_q`" story and the network oracle are diversions: the secret hides in the weak part, not the strong one.

#### How to fix every flaw

- **Smooth order:** choose `p` so that `p - 1` has a large prime factor. Best practice is a safe prime `p = 2q + 1` and working in the prime-order subgroup of order `q`.
- **Secret too small:** draw `x` uniformly over the full order size (hundreds of bits).
- **Generator:** use a generator of the prime-order subgroup, not of the whole smooth-order group.
- **Better:** do not roll your own DH. Use standard parameters (RFC 3526/7919) or elliptic-curve crypto (X25519) through vetted libraries.
- **Key derivation:** use a real KDF (HKDF) with a salt, not a bare `SHA-256(secret)`, and prefer an authenticated mode (AES-GCM) over CBC.


![Shallow Fords: exploit run](/assets/img/posts/nctf/nctf-shallow-fords-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
