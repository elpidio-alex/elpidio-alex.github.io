---
title: "IPNET CYBER BATTLE 2026: Le Defi des Evala (Reverse)"
description: "Three rituals that look like a game, but the flag is XOR-encoded with a fixed key in the binary. Read it statically, decode it, done."
date: 2026-08-24 11:30:00 +0000
categories: [Writeups, IPNET CYBER BATTLE 2026]
hidden: true
tags: [ctf, ipnet-cyber-battle, reverse, xor, objdump, cpp]
image:
  path: /assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-03.png
  alt: The Evala Kara banner shown by the binary
---

The reverse engineering challenge of the event. On the surface it is a game with three rituals to pass. Underneath, the flag never depends on any of them: it is XOR-encoded with a fixed key, right there in the binary, and a static read is enough to recover it without running the program once.

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET CYBER BATTLE 2026 |
| **Category** | Reverse |
| **Flag** | `IPNET{fr14_h00k_3v4l4_ch4mp10n_k4r4}` |
| **Challenge author** | Default |
| **Solved by** | **5KY11D01** |

---

## Challenge Description

> The initiatory trials of the Evala warriors of Kara are open! Can you instrument the binary and its sacred library to unlock the 3 rituals and become the Grand Champion?
>
> A file `evala_arena.zip` is attached.

---

## Step 1: Reconnaissance

We unzip the file with `unzip evala_arena.zip`:

![Unzipping the archive](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-01.png){: .shadow .rounded-10 }

Two files are extracted: `evala_arena` and `libevala.so`. We check their nature with `file`:

```bash
file evala_arena libevala.so
```

![The file command output](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-02.png){: .shadow .rounded-10 }

- **`evala_arena`**: ELF 64-bit, `pie executable` (relocatable addresses via ASLR), dynamically linked, and importantly **`not stripped`**.
- **`libevala.so`**: ELF 64-bit, `shared object` (a shared library loaded by `evala_arena`), also **`not stripped`**.

The key point for later: since both are non-stripped, the symbol table is intact, so we can list the function names directly with `nm` instead of disassembling blindly.

Before that, we run the binary to see what it looks like with `./evala_arena`:

![The Evala Kara banner shown by the binary](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-03.png){: .shadow .rounded-10 }

We can see right away that it announces 3 rituals to overcome, and that the first ritual asks for an OTP code. Analysing the two files will tell us more, since at this point we have nothing to go on.

## Step 2: Mapping the Functions

With `nm`, we list the function names. `-C` demangles C++ names into a readable form, and `grep ' T '` keeps only the real functions defined in each file (not the imported ones like `printf`):

```bash
nm -C evala_arena | grep ' T '
nm -C libevala.so | grep ' T '
```

![The function listing with nm](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-04.png){: .shadow .rounded-10 }

We now have a fairly clear map. In `evala_arena`:

- `main`: the entry point, where the 3-ritual logic is articulated.
- `type_print(...)`: a display helper (the letter-by-letter typing effect).
- `print_banner()`: prints the ASCII banner we saw at launch.
- `ritual_progress(...)`: the progress bar between rituals.
- `play_drum_animation()`: the drum animation.
- **`print_victory_flag()`**: this one jumps out. It is very likely the function that prints the final flag, called only if you win.

In `libevala.so`:

- `valider_offrandei(int, int)`: "validate the offering", probably one of the rituals.
- `verifier_initiati(char const*)`: "check the initiation", takes a string, probably another ritual.
- `_Z18generer_code_otpi`: the name suggests "generate OTP code", probably linked to Ritual 1.

Three functions in the library match a ritual each, consistent with the "3 rituals" structure. On the main binary side, `print_victory_flag()` is clearly the final target to understand. We disassemble it:

```bash
objdump -d --disassemble=print_victory_flag -M intel evala_arena
```

![The empty objdump output for the demangled name](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-05.png){: .shadow .rounded-10 }

Empty result: no instruction appears. That means `objdump --disassemble=print_victory_flag` did not match a symbol with exactly that name. The demangled name in `nm -C` has parentheses `()` at the end because it is C++, but `objdump --disassemble=NAME` expects the **mangled** name exactly as it appears in the raw symbol table. So we recover the mangled name:

```bash
nm evala_arena | grep -i victory
```

![The mangled name of print_victory_flag](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-06.png){: .shadow .rounded-10 }

The mangled name is `_Z18print_victory_flagv`. We relaunch with that exact name:

```bash
objdump -d --disassemble=_Z18print_victory_flagv -M intel evala_arena
```

The function is long, but it splits into two distinct parts.

**Part 1: many `call ...__ostream_insert...@plt`.** The whole beginning chains calls to `__ostream_insert` with fixed strings and fixed lengths. This is just `std::cout << "text..."` repeated many times, the victory banner. No interesting logic, pure visual dressing.

**Part 2: the interesting loop.** This is where it matters:

```nasm
3400: movdqa xmm0, XMMWORD PTR [rip+0x1f38]   # loads 16 bytes at address 0x5340
3408: mov DWORD PTR [rsp+0x30], 0x3c753375     # writes 4 IMMEDIATE bytes directly
341a: movaps [rsp+0x10], xmm0                  # stores those 16 bytes in the local buffer
341f: movdqa xmm0, XMMWORD PTR [rip+0x1f29]   # loads 16 OTHER bytes at address 0x5350
3427: movaps [rsp+0x20], xmm0                  # stores them too
```

So the code builds a **36-byte buffer** in memory (16 + 16 + 4), from three sources: two 16-byte blocks read from `.rodata` (offsets `0x5340` and `0x5350`), and 4 bytes written directly in the instruction (`0x3c753375`).

Then the loop:

```nasm
36be: movzx esi, BYTE PTR [rbp+0x0]   # loads one byte of the buffer
36c6: xor esi, 0x41                    # XOR with the constant 0x41
36c9: mov BYTE PTR [rsp+0xf], sil      # stores the result
...
call ...put(char)                      # prints the character
```

For each byte of the 36-byte buffer, we XOR with `0x41`, then print it character by character. This is exactly a **fixed-key XOR decryption**, applied just before printing.

What this means concretely: the flag is never stored in clear text in the binary. It is stored **XORed with `0x41`**, split into 36 bytes at address `0x5340` (32 bytes) plus the immediate `0x3c753375` (4 bytes), and only decrypted in memory, right before being printed character by character.

So we need to extract those 36 raw bytes from `.rodata`, at address `0x5340`, over 36 bytes (0x24).

## Step 3: Extract the 36 Raw Bytes

```bash
objdump -s -j .rodata --start-address=0x5340 --stop-address=0x5364 evala_arena
```

![The rodata extraction](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-07.png){: .shadow .rounded-10 }

```text
5340  08110f04 153a2733 70751e29 71712a1e
5350  7237752d 751e2229 752c3170 712f1e2a
```

That is 32 bytes, matching the two 16-byte blocks loaded via `movdqa` at `0x5340` and `0x5350`. The last 4 bytes are not in `.rodata`; they come from the immediate in the disassembly:

```nasm
3408: mov DWORD PTR [rsp+0x30], 0x3c753375
```

These 4 bytes are encoded directly in the instruction. In x86 a 32-bit immediate is stored **little-endian** in the machine code, so `0x3c753375` decomposed in use order (reversed) gives: `75 33 75 3c`.

So the full 36 XORed bytes are:

```text
08 11 0f 04 15 3a 27 33 70 75 1e 29 71 71 2a 1e
72 37 75 2d 75 1e 22 29 75 2c 31 70 71 2f 1e 2a
75 33 75 3c
```

## Step 4: Decode

We apply the XOR with `0x41` on each of the 36 bytes to reveal the clear text. A one-liner in Python does it:

```bash
python3 -c "
xored = bytes([0x08,0x11,0x0f,0x04,0x15,0x3a,0x27,0x33,0x70,0x75,0x1e,0x29,0x71,0x71,0x2a,0x1e,
                0x72,0x37,0x75,0x2d,0x75,0x1e,0x22,0x29,0x75,0x2c,0x31,0x70,0x71,0x2f,0x1e,0x2a,
                0x75,0x33,0x75,0x3c])
print(bytes([c ^ 0x41 for c in xored]))
"
```

![The decoded flag](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-08.png){: .shadow .rounded-10 }

And the flag is there, in clear:

```text
IPNET{fr14_h00k_3v4l4_ch4mp10n_k4r4}
```

## Conclusion

This challenge rests on a chain of protections that looks solid, but does not hold the moment you decide to read the binary rather than play the game:

```text
Layer 1: Ritual 1 (OTP) - a random value, never shown on screen
    (meant to force an honest interaction with the running program)
Layer 2: Ritual 2 (offering) - a hardcoded 10 >= 1000000 comparison
    (gives the illusion of a mini-game, but no user input changes the result)
Layer 3: Ritual 3 (oath) - only checks length=64, first char='E', last='Z'
    (a form check with no content check)
Layer 4: print_victory_flag() - flag XOR-encoded with a fixed key (0x41), shown only on victory
Result: the flag is read straight out of .rodata and decoded in Python, without ever running the binary
```

Each layer gives the impression that you must interact with the program to get the flag. But in practice, **none of the three "trials" actually conditions the value or the decryption of the flag**. `print_victory_flag()` builds its 36-byte buffer and applies the `0x41` XOR from **fixed constants** in the binary (`.rodata` plus an immediate in the instruction itself), not from the OTP, nor the oath, nor anything that depends on a real execution.

The binary being non-stripped, `nm -C` was enough to spot this function by its explicit name. Disassembling that single function revealed the "encryption" algorithm (a one-byte XOR), and a simple raw byte extraction with `objdump -s -j .rodata` gave all the material needed. The final decoding took one line of Python, outside any execution of the program.

### The Most Important Point

The staging of the 3 rituals has **no cryptographic bearing** on the flag. It serves only as narrative: the program *could* print the flag without ever asking for an OTP, an offering or an oath, and the result would be identical. It is this total absence of dependency between "game logic" and "decryption logic" that lets you bypass the execution entirely: the flag is never protected by winning, only by not knowing where to look in the binary, and `nm` and `objdump` are enough to lift that.

### How to Prevent This Weakness

The priority fix would be to **make the flag's decryption depend on the real flow of the program**, not only on static constants: derive the XOR key (or better, a real encryption key) from values computed at runtime and dependent on validated user input (for example, a hash of the OTP actually generated by `rand()`), rather than a hardcoded `0x41` constant. Strip the final binary (`strip evala_arena libevala.so`) so that a simple `nm -C` does not point straight at `print_victory_flag()`. And avoid placing the encrypted data and the decryption algorithm both in clear in the same static, immutable binary: as long as both are present together and independent of any dynamic data, static extraction stays possible, however elaborate the apparent difficulty of the game.

Challenge solved by **5KY11D01**.
