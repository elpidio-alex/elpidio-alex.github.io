---
title: "NCTF 2026: Atike (CBC padding oracle, Vaudenay)"
description: "Decrypting AES-CBC byte by byte, without the key, through a padding oracle (Vaudenay's attack)."
date: 2026-11-30 11:20:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Crypto (medium) |
| **Flag** | `NCTF{7c0c5c6be6ca8ec3bd10ab23}` |
| **Solved By** | **5KY11D01** |

---

![Atike: overview](/assets/img/posts/nctf/nctf-atike-01-brief.svg){: .shadow .rounded-10 }


### Atike write-up

The service encrypts a message with **AES-CBC** and exposes an oracle that only says whether the **PKCS#7 padding** of the decrypted text is **valid** or not. As with Manger in RSA, this "one bit" is enough to rebuild the whole plaintext, byte by byte, **without the key**. This is **Vaudenay's attack**.

Entry points: `GET /challenge`, `GET /oracle`, `GET /check`.

#### Quick refresher

- In **CBC**, `P_i = D(C_i) XOR C_{i-1}` (the first block `C_0` is the IV). `D` is the raw AES block decryption.
- **PKCS#7 padding** completes the last block: if `N` bytes are missing, you append the byte `N`, `N` times (`\x01`, or `\x02\x02`, ..., `\x10` sixteen times).
- Vaudenay's idea: if I control the preceding block `C'` and send `C' || C_i` to the oracle, I can vary `C'` until I get valid padding. When `D(C_i) XOR C' = \x01` on the last byte, the oracle says "valid", and I deduce `D(C_i)[15] = C'[15] XOR 0x01`. I climb byte by byte, then `P_i = D(C_i) XOR C_{i-1}` (the real preceding block).

#### The trap in this challenge (oracle format)

The "generic" exploit assumes `/oracle?c=<hex>` returning `{"valid": true}`. **Not here.** After probing:

- `GET /oracle?data=<hex IV||CT>` returns **text** "valid padding" (HTTP 200) or "invalid padding" (HTTP 400);
- `c=` / `ct=` / etc. return **500**; the right parameter is **`data`**.
- `GET /check` is used to **submit the plaintext** once found, with the parameter **`pt`**.

> Moral: **always probe the real format** (parameter name, response shape) before firing a canned exploit. An oracle that returns 500 everywhere is not "broken": it is usually the wrong parameter name.
{: .prompt-tip }

#### Exploitation

1. Fetch the target:

   ```bash
   curl -s https://<instance>/challenge
   # {"block_size":16,"target":"<hex>"}  -> 48 bytes = IV + C1 + C2
   ```

2. Define the oracle with the **right format**:

   ```python
   def oracle(iv, ct):
       r = sess.get(B + "/oracle", params={"data": (iv + ct).hex()}, timeout=20)
       return "valid padding" in r.text and "invalid" not in r.text
   ```

3. Decrypt each block (the preceding block acts as a manipulable "fake IV"), handling the **false positive** on `\x01` (reflip the next-to-last byte to confirm). Parallelized version (16 threads) to test all 256 values of a byte at once:

   ```python
   from concurrent.futures import ThreadPoolExecutor
   def decrypt_block(ct, bs=16):
       inter = bytearray(bs)
       for pad in range(1, bs+1):
           pos = bs - pad
           def make_iv(g):
               iv = bytearray(bs)
               for k in range(pos+1, bs): iv[k] = inter[k] ^ pad
               iv[pos] = g
               return bytes(iv)
           with ThreadPoolExecutor(max_workers=16) as ex:
               cands = [g for g in ex.map(lambda g: g if oracle(make_iv(g), ct) else None, range(256)) if g is not None]
           if pad == 1 and len(cands) > 1:   # resolve \x01 vs \x02\x02 ambiguity
               tmp = []
               for g in cands:
                   iv = bytearray(make_iv(g)); iv[pos-1] ^= 0xFF
                   if oracle(bytes(iv), ct): tmp.append(g)
               cands = tmp
           inter[pos] = cands[0] ^ pad
       return bytes(inter)
   ```

   Then `P_i = inter XOR previous_block`.
4. Reconstructed plaintext: `permission:admin@corp.io` (after stripping the `\x08` padding, eight times).
5. **Submit the plaintext** to get the flag:

   ```bash
   curl -s "https://<instance>/check" --data-urlencode "pt=permission:admin@corp.io" -G
   # -> {"flag":"NCTF{...}"}
   ```

#### The logic behind the challenge

Atike is the "symmetric" twin of Kpata: once more, **a single-bit leak** (valid padding or not) destroys confidentiality. CBC is **malleable** and **unauthenticated**; validating the padding before any authentication creates an oracle that turns "I know nothing" into "I read everything, byte by byte". The challenge adds a very realistic teaching layer: half the work is **discovering the protocol** (the right `data` parameter, the text response, submission through `/check?pt=`). In the real world, understanding the interface is worth as much as knowing the attack.

#### How to defend against it

**Never** use CBC alone: move to an **authenticated** mode (AES-GCM, ChaCha20-Poly1305) or, failing that, apply **Encrypt-then-MAC** and **verify the MAC first**: a tampered ciphertext is then rejected before you even look at the padding, so no more oracle. On the implementation side, make the errors **indistinguishable** (invalid padding versus invalid MAC: same message, same timing). And do not expose a "raw" decryption service that reveals padding validity to an attacker.


![Atike: exploit run](/assets/img/posts/nctf/nctf-atike-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
