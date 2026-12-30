---
title: "CSSCTF 2026: prince_walk (Reverse)"
description: "A state-dependent VM reimplemented to decrypt the hidden message."
date: 2026-10-22 11:00:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, reverse, vm, memory-editing]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Category** | Reverse / Memory editing + VM |
| **Difficulty** | Medium-Hard |
| **Files** | `prince_walk` (ELF x86-64 PIE, stripped) |
| **Flag** | not kept (printed in-game) |
| **Solved By** | **5KY11D01** |

---

![prince_walk: overview](/assets/img/posts/cssctf/cssctf-prince-walk-01-brief.svg){: .shadow .rounded-10 }


## Overview

`prince_walk` is a 64-bit ELF binary (PIE, stripped): a terminal sandbox designed to practice memory editing with PINCE. The player moves on an infinite, deterministic map; the destination `(999999, 999999)` is far too distant to reach on foot (about two million steps).

Two paths lead to the hidden message: the dynamic path, which edits the two position integers in memory to teleport to the destination, and the static path (used here), which reimplements the decryption virtual machine outside the binary. The message appears only when the position is exactly the destination.

## Technical analysis

### 1. Reconnaissance

```bash
$ file prince_walk
prince_walk: ELF 64-bit LSB pie executable, x86-64, version 1 (SYSV), dynamically linked,
interpreter /lib64/ld-linux-x86-64.so.2, BuildID[sha1]=487a4b68f7e696ad704e6841ce64bfc8d325bfe9,
for GNU/Linux 3.2.0, stripped
```

- **PIE**: addresses are relative. Ghidra loads the image at `0x100000`, so `0x00104a80` in Ghidra matches the virtual address `0x4a80`.
- **Stripped**: no symbols, hence the `FUN_xxxxxxxx` and `DAT_xxxxxxxx`.
- **Dynamic**: we see in the imports `prctl`, `sigaction`, `tcsetattr`, `poll`, `ioctl`. It is an **interactive terminal** program (raw mode, reading key by key).

The `main` (`FUN_00101b4e`) prints without `--help`: *"A terminal sandbox for PINCE Int32 memory-editing practice"*. So the binary is a **sandbox meant for practicing with PINCE** (the Linux equivalent of Cheat Engine). It is not a classic crackme.

### 2. Game analysis

| Function | Role |
|---|---|
| `FUN_00101b4e` | `main`: game loop |
| `FUN_001014c3` | screen rendering (ANSI) |
| `FUN_001021a2` | procedural terrain generation |
| `FUN_00102144` | 64-bit hash (splitmix style) |
| `FUN_001022d0` | is a tile walkable? (false if `T`) |
| `FUN_001022ff` | addition with Int32 saturation |
| `FUN_0010234e` | WASD to a delta (dx, dy) |
| `FUN_001029ca` | events by coordinates |
| `FUN_00102a86` | humorous messages by step count |
| `FUN_00102c52` | **VM that decrypts the hidden message** |
| `FUN_001025b1` | terminal and signal init |

**The terrain**: for a tile outside the start zone, `FUN_001021a2` computes

```
h = hash(x + 0x9e3779b97f4a7c15) ^ hash(y + 0xd1b54a32d192ed03)
caractère = "......,,TT~#"[h % 12]
```

So the world is **deterministic and infinite**: no stored map, everything is recomputed. The tile `(999999, 999999)` is forced to `*` (destination).

**The key data**: the player position is in two **global Int32** values:

```
DAT_00117010 = X
DAT_00117014 = Y
```

That is the ideal target for PINCE: we scan the value, modify it, and teleport.

### 3. Anti-cheat (or rather "cheat detection")

In the main loop, the program remembers the last known position (`local_7c`, `local_78`). If `DAT_00117010/14` differs from these values **without a movement key being pressed**, then:

```c
local_89 = 1;                                   // « le joueur a triché »
local_48 = "Reality appears to have shifted.";  // message affiché 4 s
```

Consequence at the destination (`FUN_001029ca`, tile 999999,999999):

```c
if (triché == 1 || pas < 0x1e847c)   // 0x1e847c = 1 999 996
    return "THE END OF THE WORLD";
else
    return "YOU... ACTUALLY... WALKED HERE?";
```

The second message is only obtained **on foot without cheating** (~2 million keys). For a human, that is unfeasible.

Other details:

- `prctl(0x59616d61, -1, ...)` = `PR_SET_PTRACER` with `PTRACER_ANY`. The program **deliberately allows** any process to attach to it, despite Yama. If the call fails: *"Attach opt-in unavailable; OS debugger rules apply."*
- Movements are Int32-saturated (`FUN_001022ff`).
- The step counter triggers messages at 10, 50, 100, 500 and 1000 (*"Please stop."*). At 100 steps, an achievement is unlocked (*"Reject Debugger, Embrace Walking"*).

### 4. The hidden part: `FUN_00102c52`

This is the heart of the challenge. This function acts only if the position is exactly `(999999, 999999)`. It rebuilds a text **byte by byte** using a small virtual machine.

#### 4.1 Initialization

```c
for i in 0..15:
    reg[i] = mix( ((i+1) * 0x9E3779B9) ^ rotl(999999, i+1) ^ 999999 )
s = mix( (rotl(999999, 0x13) + 999999) ^ 0xA4093822 )
```

With `mix` = 32-bit hash (`lowbias32`):

```c
x = (x ^ x>>16) * 0x7feb352d
x = (x ^ x>>15) * 0x846ca68b     // -0x7b935975 en signé
x =  x ^ x>>16
```

Here, **999999 is the only start state that works**. Changing the seed breaks everything that follows.

#### 4.2 Loop: 8320 instructions (`0x2080`)

At each iteration `a`:

```c
idx = (a * 0xD9 + 0xCD6) % 0x2080          // parcours permuté de la table
w0  = table[2*idx]                          // DAT_00104a80
w1  = table[2*idx + 1]                      // DAT_00104a84

u3  = mix((a * 0x9E3779B9) ^ s) ^ w0        // instruction déchiffrée
u4  = mix(a + s + 0x6A09E667) ^ w1          // opérande déchiffré

d   = (u3 >> 8)  & 0xF                      // registre destination
r6  = (u3 >> 12) & 0xF
A   = reg[r6]
B   = reg[(u3 >> 16) & 0xF]
u7  = (u3 >> 20) & 0x1F
op  = u3 & 0xFF
```

The table in `.rodata` is **encrypted**: we decrypt each entry with a hash that depends on the state `s`, which evolves at each turn. It is a **state-dependent VM**: we cannot decode the table in one block, we have to execute it in order.

#### 4.3 Instruction set

| Opcode | Effect |
|---|---|
| `0x12` | `reg[d] = mix(u4 + A + B)` |
| `0x31` | `reg[d] = (u4 \| 1) * ((u4 + B) ^ A)` |
| `0x48` | `reg[d] = rotl(B + u4, u7) ^ A` |
| `0x71` | `reg[d] = A - rotl(B ^ u4, u7)` |
| `0x83` | **writes a byte** to the output (see below) |
| `0x8b` | `reg[d] = A + rotl(B, u7) + u4` |
| `0xb3` | `reg[d] = (A & u4) \| (~u4 & B)` |
| `0xff` | `reg[d] = rotl(A ^ u4, (B ^ u7) & 31)` |
| other | **immediate failure** (the function returns false) |

The last case matters: with a wrong seed, the decrypted opcodes are almost all invalid and the VM crashes within the first iterations.

Opcode **`0x83`** is the only one that produces output:

```c
pos = u4 >> 25;                         // 0..127
if (pos > 127 || deja_ecrit[pos]) FAIL
b   = (u4 & 0xFF) ^ (A & 0xFF) ^ (rotl(B, u7) & 0xFF)
out[pos] = b;  deja_ecrit[pos] = 1;  compteur++
reg[d] ^= (pos + b) * 0x45d9f3b
```

Each slot of `out[0..127]` must be written **exactly once**: at the end, the counter must be exactly **128**.

#### 4.4 End of the loop: checking the text is valid

After each instruction, the state is updated:

```c
s = a * 0x3C6EF372 + u4 + rotl(reg[d] ^ reg[r6] ^ s ^ u3, 9)
```

At the end, the expected format of `out` is:

```
out[0]            = n          (longueur, 1..123)
out[1 .. n]       = texte ASCII imprimable (ou \n)
out[n+1 .. n+4]   = FNV-1a 32 bits du texte, little-endian
```

The FNV-1a checksum (`0x811c9dc5`, multiplier `0x01000193`) guarantees that the text is **exactly** the intended one. If everything is correct, the text is copied and shown in the game's message box.

### 5. Two ways to solve

#### Path A: dynamic (the spirit of the challenge)

1. Run `./prince_walk` in a real terminal.
2. Attach **PINCE** to the process (the `prctl` makes attaching easier).
3. Scan the Int32 value of `X` shown on screen (then `Y`), move one step, rescan until you isolate `DAT_00117010/14`.
4. Write `999999` into both.
5. The game shows *"Reality appears to have shifted."*, we are at the destination, and we trigger the event (answers `1`/`2` if the event offers them). The message is decrypted by `FUN_00102c52`.

#### Path B: static (the one used here)

No need to run the game: we reproduce the VM outside the program.

1. In Ghidra, locate the table `DAT_00104a80` (0x2080 entries of 8 bytes, that is 66,560 bytes).
2. Convert the virtual address `0x4a80` to a file offset (via the `PT_LOAD`).
3. Read the 16,640 `uint32` and run the VM with the initial state `999999`.
4. Check the format and the checksum: if it is correct, the message is the right one.

### 6. Solve script

```python
#!/usr/bin/env python3
# Décodeur du message caché de prince_walk (port de FUN_00102c52)
# Usage : python3 decode.py prince_walk

import struct
import sys

M = 0xFFFFFFFF
GOLD = 0x9E3779B9          # -0x61c88647 mod 2^32
TABLE_VADDR = 0x4A80       # 0x00104a80 dans Ghidra (base 0x100000)
N_ITER = 0x2080            # 8320 itérations
START = 999999             # X = Y = 999999

def rotl(x, n):
    """FUN_00102bf8 : rotation gauche 32 bits."""
    n &= 31
    return ((x << n) | (x >> (32 - n))) & M

def mix(x):
    """FUN_00102c18 : hash 32 bits (lowbias32)."""
    x &= M
    x = ((x >> 16) ^ x) * 0x7FEB352D & M
    x = ((x >> 15) ^ x) * 0x846CA68B & M   # -0x7b935975 mod 2^32
    return ((x >> 16) ^ x) & M

def vaddr_to_offset(data, vaddr):
    """Convertit une adresse virtuelle en offset fichier (ELF64)."""
    e_phoff = struct.unpack_from("<Q", data, 0x20)[0]
    e_phentsize = struct.unpack_from("<H", data, 0x36)[0]
    e_phnum = struct.unpack_from("<H", data, 0x38)[0]
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        p_type, _fl, p_off, p_vaddr, _pa, p_filesz, _ms, _al = struct.unpack_from(
            "<IIQQQQQQ", data, off
        )
        if p_type == 1 and p_vaddr <= vaddr < p_vaddr + p_filesz:
            return p_off + (vaddr - p_vaddr)
    raise ValueError("adresse introuvable dans les segments PT_LOAD")

def decode(table):
    x = START
    regs = []
    for i in range(16):
        v = rotl(x, i + 1)
        v = mix((((i + 1) * GOLD) & M) ^ v ^ x)
        regs.append(v)

    s = mix((rotl(x, 0x13) + x) & M ^ 0xA4093822)

    out = [0] * 128
    used = [False] * 128
    count = 0

    for a in range(N_ITER):
        idx = (a * 0xD9 + 0xCD6) % N_ITER
        w0 = table[2 * idx]
        w1 = table[2 * idx + 1]

        u3 = mix((((a * GOLD) & M) ^ s)) ^ w0
        u4 = mix((a + s + 0x6A09E667) & M) ^ w1

        d = (u3 >> 8) & 0xF
        r6 = (u3 >> 12) & 0xF
        u7 = (u3 >> 20) & 0x1F
        A = regs[r6]
        B = regs[(u3 >> 16) & 0xF]
        op = u3 & 0xFF

        if op == 0xFF:
            regs[d] = rotl(A ^ u4, (B ^ u7) & 0x1F)
        elif op == 0xB3:
            regs[d] = ((A & u4) | (~u4 & B)) & M
        elif op == 0x8B:
            regs[d] = (A + rotl(B, u7) + u4) & M
        elif op == 0x83:
            pos = u4 >> 25
            if pos > 0x7F or used[pos]:
                return None, f"échec opcode 0x83 à l'itération {a} (pos={pos})"
            b = (u4 & 0xFF) ^ (A & 0xFF) ^ (rotl(B, u7) & 0xFF)
            out[pos] = b
            used[pos] = True
            count += 1
            regs[d] = (regs[d] ^ (((pos + b) * 0x45D9F3B) & M)) & M
        elif op == 0x71:
            regs[d] = (A - rotl(B ^ u4, u7)) & M
        elif op == 0x48:
            regs[d] = rotl((B + u4) & M, u7) ^ A
        elif op == 0x12:
            regs[d] = mix((u4 + A + B) & M)
        elif op == 0x31:
            regs[d] = (((u4 | 1) * (((u4 + B) & M) ^ A))) & M
        else:
            return None, f"opcode inconnu 0x{op:02x} à l'itération {a}"

        t = rotl(regs[d] ^ regs[r6] ^ s ^ u3, 9)
        s = (a * 0x3C6EF372 + u4 + t) & M

    if count != 0x80:
        return None, f"seulement {count}/128 octets écrits"

    n = out[0]
    if n == 0 or n > 0x7B:
        return None, f"longueur invalide : {n}"

    h = 0x811C9DC5
    for i in range(1, n + 1):
        b = out[i]
        if (b < 0x20 and b != 10) or b > 0x7E:
            return None, f"octet non imprimable à l'index {i} : 0x{b:02x}"
        h = ((b ^ h) * 0x1000193) & M

    stored = 0
    for i in range(4):
        stored |= out[n + 1 + i] << (8 * i)

    if stored != h:
        return None, f"checksum FNV-1a incorrect : attendu {h:#010x}, lu {stored:#010x}"

    return bytes(out[1 : n + 1]).decode("ascii"), "ok"

def main():
    path = sys.argv[1] if len(sys.argv) > 1 else "prince_walk"
    data = open(path, "rb").read()

    off = vaddr_to_offset(data, TABLE_VADDR)
    print(f"[i] table à l'offset fichier 0x{off:x}")
    table = struct.unpack_from(f"<{2 * N_ITER}I", data, off)

    msg, status = decode(table)
    if msg is None:
        print("[!] Échec :", status)
        sys.exit(1)

    print("[+] Message déchiffré :\n")
    print(msg)

if __name__ == "__main__":
    main()
```

### 7. Result

```
$ python3 decode.py prince_walk
[i] table à l'offset fichier 0x...
[+] Message déchiffré :

le message final (non conservé)
```

The valid FNV-1a checksum proves that the decryption is exact: a single wrong bit in the VM would have failed the check.

---

## The logic behind the challenge

The core of the challenge is a state-dependent virtual machine, hidden in an encrypted table in the `.rodata` section. Each instruction is decrypted with a hash that depends on the current state, which evolves at every turn: the table cannot be decoded in one block, it must be executed in order, from the correct seed (999999).

The path to the message: recognize the sandbox and its cheat detection, locate the table in `.rodata` (converting the Ghidra address to a file offset via the `PT_LOAD`), reimplement the interpreter and its opcodes, run it with the initial state 999999, then validate the result by its format and its FNV-1a checksum.

## Hardening and remediation

This binary is deliberately built to be bypassed (it even allows a debugger to attach via `PR_SET_PTRACER`), so there is no flaw to fix in the strict sense. If the goal were to protect a real secret, the lessons are clear: never trust a position or a state stored client-side, do not rely on a mere cheat detection that only changes a message, and remember that a table in `.rodata` and a home-made VM can always be reimplemented statically.

## Phase summary

1. **Recon**: identify the stripped PIE ELF and the PINCE sandbox.
2. **Reverse**: analyse the game loop, the cheat detection and the hidden function `FUN_00102c52`.
3. **Location**: find the encrypted table in `.rodata`, convert the address via the `PT_LOAD`.
4. **Modeling**: reimplement the state-dependent VM and its opcodes.
5. **Execution**: run with state 999999, validate by the format and the FNV-1a checksum.


![prince_walk: exploit run](/assets/img/posts/cssctf/cssctf-prince-walk-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
