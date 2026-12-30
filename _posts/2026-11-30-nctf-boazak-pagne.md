---
title: "NCTF 2026: boazak--pagne (AES-ECB cut-and-paste)"
description: "Cutting and pasting AES-ECB blocks to go from the user role to the admin role."
date: 2026-11-30 12:50:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Crypto (hard, 200 pts) |
| **Flag** | `NCTF{f44e5cef8b736c43aec19979}` |
| **Solved By** | **5KY11D01** |

---

![boazak--pagne: overview](/assets/img/posts/nctf/nctf-boazak-pagne-01-brief.svg){: .shadow .rounded-10 }


### boazak--pagne write-up

The "Pagne" shop encrypts its profile `email=...&role=user` with **AES-ECB**. The goal: cut and paste ciphertext blocks to flip the role to `admin`. In ECB, each 16-byte block is encrypted independently, so identical plaintext blocks give identical ciphertext blocks, and ciphertext blocks are **interchangeable**. Since `/encrypt` is an encryption oracle for a plaintext we partly control, we make the server produce exactly the blocks we need, then reassemble them.

> The instance URL below is per-player and ephemeral.
{: .prompt-info }

#### Step 1: the two routes

```bash
curl -s "https://6zp3lk3hwzl6ul4d.t.ctf.tg/encrypt?email=test@mail.com"
# {"profile":"email=test@mail.com&role=user","cookie":"6d2f...a91c"}

curl -s "https://6zp3lk3hwzl6ul4d.t.ctf.tg/admin?data=6d2f...a91c"
# {"error":"forbidden: role is not admin"}
```

`/encrypt` builds `email=<ours>&role=user`, AES-ECB-encrypts it, and returns the hex. `/admin` decrypts the `data` we give it, reads `role`, and refuses unless it is `admin`.

#### Step 2: block alignment

Plaintext is `email=` (6 bytes) + OUR_EMAIL + `&role=user`. A block is 16 bytes.

Block we need #1, `email=AAAA&role=` (exactly 16 bytes), obtained with `email=AAAA`:

```
 e m a i l = A A A A & r o l e =  | u s e r ...
[----------- BLOCK 0 (16) ------] [-- BLOCK 1 --]
```

Block we need #2, `admin` followed by a valid PKCS#7 padding. `admin` is 5 bytes, so 11 are missing: PKCS#7(11) is eleven `0x0b` bytes. We push this content onto block 1 by first filling block 0 (6 bytes `email=` + 10 bytes) with OUR_EMAIL = `AAAAAAAAAA` + `admin` + eleven `\x0b`:

```
 e m a i l = A..A(10) | a d m i n 0b 0b 0b 0b 0b 0b 0b 0b 0b 0b 0b | & r o l e = u s e r ...
[---- BLOCK 0 (16) --] [-------------- BLOCK 1 (16) -------------] [--- BLOCK 2 ---]
```

Reassembling `block0(#1) || block1(#2)` decrypts to `email=AAAA&role=admin` followed by valid padding. We supply the padding bytes ourselves so the forged message ends cleanly and the server accepts it.

#### Step 3: exploit

```python
import requests

U = "https://6zp3lk3hwzl6ul4d.t.ctf.tg"
B = 16

def encrypt(email):
    r = requests.get(f"{U}/encrypt", params={"email": email})
    return bytes.fromhex(r.json()["cookie"])

c1 = encrypt("AAAA")                              # block 0 = "email=AAAA&role="
c2 = encrypt("A"*10 + "admin" + "\x0b"*11)        # block 1 = "admin" + PKCS#7(11)
forged = c1[0:B] + c2[B:2*B]                       # cut-and-paste

print(requests.get(f"{U}/admin", params={"data": forged.hex()}).text)
# {"flag":"NCTF{f44e5cef8b736c43aec19979}"}
```

**Flag:** `NCTF{f44e5cef8b736c43aec19979}`

> The `\x0b` bytes are non-printable; `requests` URL-encodes them to `%0b`. By hand in curl, write `email=AAAAAAAAAAadmin%0b%0b%0b%0b%0b%0b%0b%0b%0b%0b%0b`.
{: .prompt-warning }

#### The logic and the flaws

The flaw is using **AES-ECB** on data that mixes a user-controlled part (`email`) and a sensitive part (`role`). ECB encrypts each block independently, so blocks are interchangeable, and the encryption oracle lets me harvest exactly the ciphertext blocks I need and splice them. On top of that, the **authorization token is not authenticated** (no signature/MAC), so nothing detects the tampering. PKCS#7 padding is even turned to my advantage: I inject the padding bytes myself so the forged message stays valid.

#### How to fix every flaw

- **Never use AES-ECB.** Use a chaining mode that prevents splicing, preferably an **authenticated** one (AES-GCM, or AES-CTR/CBC with HMAC): tampering is then detected and rejected.
- **Authenticate the token.** Even with good encryption, add a MAC/signature over all the data (encrypt-then-MAC).
- **Separate trusted and user data.** `role` should not live in an encrypted blob returned to the client and resubmitted. Authorization belongs server-side, keyed by an opaque random session id.
- **Validate the input.** Forbid control characters (`\x0b`) and `key=value` separators (`&`, `=`) in `email`, and verify padding in constant time.


![boazak--pagne: exploit run](/assets/img/posts/nctf/nctf-boazak-pagne-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
