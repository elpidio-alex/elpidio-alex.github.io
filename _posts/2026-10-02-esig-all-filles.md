---
title: "ESIG Tech Arena CTF 2026: All&filles"
description: "A four-stage license checker solved by inverting a XOR-and-add equation."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, reverse]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | ESIG Tech Arena CTF 2026 |
| **Category** | Reverse |
| **Team** | Chibrax2000 |
| **Flag** | `EthACTF{byt3_by_byt3_r3v3rs1ng_2026}` |
| **Solved By** | **5KY11D01** |

---

I am given a `files_2.zip` file with a `CHALLENGE.md` and a `license_checker` binary. I always start the same way, by identifying what I am holding:

```bash
file license_checker
```

Here is the output of that command:

![Identifying the binary](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_69.png)
{: .shadow .rounded-10 }

Result: `ELF 64-bit LSB pie executable, x86-64 ... stripped`. "Stripped" means the symbols were removed from the binary: no function names, no variable names. It will make reading the disassembly a bit harder, but nothing insurmountable.

I make the binary executable and look at all the readable strings it contains, with no filter, just to see what is inside; sometimes you land directly on the flag in clear, or on useful hints:

```bash
chmod +x license_checker
strings -n 4 license_checker
```

We get this:

![The raw strings output](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_70.png)
{: .shadow .rounded-10 }

It spits out a good hundred lines: plenty of libc function names (`fgets`, `strncmp`, `__libc_start_main`, etc.), linker-related things... Nothing directly exploitable. But while scanning the list, I notice that several lines come back with the word "Stage": `Stage 1 OK: length accepted`, `Stage 2 OK: format accepted`, and so on, up to `LICENSE VALID`. No flag in clear this time, but a valuable piece of information: validation happens in **4 successive stages**.

I run `strings` again with a `grep` to isolate those lines cleanly and cut the noise:

```bash
strings -n 4 license_checker | grep -iE "stage|fail|valid|licen|length|enter"
```

Here is the result:

![The filtered stage strings](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_71.png)
{: .shadow .rounded-10 }

It confirms: 4 stages, plus a final `LICENSE VALID` message. I now know that I will have to understand and satisfy these 4 stages one by one in the disassembly.

## Diving into the disassembly

We use **`objdump`** **for the disassembly**:

```bash
objdump -d -M intel license_checker > disasm.txt
objdump -s -j .rodata license_checker
```

The first command dumps the whole disassembly into a file that I will go through calmly. The second shows me the raw content of the `.rodata` section; that is often where the constants used in comparisons hide (tables, keys, expected checksums), so I may as well check right away what is in there.

Since the binary is stripped, I do not have a clearly identified `main` symbol. I have to spot myself, in the `disasm.txt` file, the function that calls `strlen`, `strncmp`, and company, to follow the program's logic thread.

Here is the output of the 2 commands:

```bash
license_checker:     format de fichier elf64-x86-64

Contenu de la section .rodata :
 402000 01000200 00000000 00000000 00000000  ................
 402010 00000000 00000000 00000000 00000000  ................
 402020 4b1a7e33 995c0000 00000000 00000000  K.~3.\..........
 402030 00000000 00000000 00000000 00000000  ................
 402040 0e6f1875 de0d1368 2453f77a 2085157b  .o.u...h$S.z ..{
 402050 0b36513c 3556c041 9081271d 13583247  .6Q<5V.A..'..X2G
 402060 6e22d144 95457468 41435446 7b000000  n".D.EthACTF{...
 402070 5b2d5d20 53746167 65203120 4641494c  [-] Stage 1 FAIL
 402080 45443a20 696e7661 6c696420 6c696365  ED: invalid lice
 402090 6e736520 6c656e67 74680000 00000000  nse length......
 4020a0 5b2b5d20 53746167 65203120 4f4b3a20  [+] Stage 1 OK: 
 4020b0 6c656e67 74682061 63636570 74656400  length accepted.
 4020c0 5b2d5d20 53746167 65203220 4641494c  [-] Stage 2 FAIL
 4020d0 45443a20 696e7661 6c696420 6c696365  ED: invalid lice
 4020e0 6e736520 666f726d 61740000 00000000  nse format......
 4020f0 5b2b5d20 53746167 65203220 4f4b3a20  [+] Stage 2 OK: 
 402100 666f726d 61742061 63636570 74656400  format accepted.
 402110 5b2d5d20 53746167 65203320 4641494c  [-] Stage 3 FAIL
 402120 45443a20 63686563 6b73756d 206d6973  ED: checksum mis
 402130 6d617463 68000000 5b2b5d20 53746167  match...[+] Stag
 402140 65203320 4f4b3a20 63686563 6b73756d  e 3 OK: checksum
 402150 20616363 65707465 64000000 00000000   accepted.......
 402160 5b2d5d20 53746167 65203420 4641494c  [-] Stage 4 FAIL
 402170 45443a20 7369676e 61747572 65206d69  ED: signature mi
 402180 736d6174 63680000 5b2b5d20 53746167  smatch..[+] Stag
 402190 65203420 4f4b3a20 7369676e 61747572  e 4 OK: signatur
 4021a0 65206163 63657074 65640000 00000000  e accepted......
 4021b0 3d3d3d3d 3d3d3d3d 3d3d3d3d 3d3d3d3d  ================
 4021c0 3d3d3d3d 3d3d3d3d 3d3d3d3d 3d3d3d3d  ================
 4021d0 3d3d3d3d 3d3d3d3d 3d3d3d3d 3d3d3d3d  ================
 4021e0 3d3d3d00 00000000 20456e74 65727072  ===..... Enterpr
 4021f0 69736520 4c696365 6e736520 56616c69  ise License Vali
 402200 6461746f 72207633 2e310045 6e746572  dator v3.1.Enter
 402210 206c6963 656e7365 206b6579 3a20000a   license key: ..
 402220 00000000 00000000 0a3e3e3e 204c4943  .........>>> LIC
 402230 454e5345 2056414c 49442e20 41636365  ENSE VALID. Acce
 402240 73732067 72616e74 65642e00 00000000  ss granted......
 402250 0a3e3e3e 204c4943 454e5345 20494e56  .>>> LICENSE INV
 402260 414c4944 2e204163 63657373 2064656e  ALID. Access den
 402270 6965642e 00                          ied.. 
```

### Breaking it down stage by stage

I go back into `disasm.txt` and spot 4 distinct functions (the binary actually keeps the PLT symbols, so I clearly see the calls). I take them one at a time.

**Stage 1**: at address `0x4011f6`:

```nasm
4011f6: endbr64401202: mov    QWORD PTR [rbp-0x8],rdi40120d: call   4010d0 <strlen@plt>401212: cmp    eax,0x24401215: sete   al
```

`strlen(input)` then a comparison to `0x24` (36 in decimal). The license must be exactly **36 characters** long.

**Stage 2**: at address `0x40121d`:

```nasm
401231: mov    edx,0x8401236: lea    rcx,[rip+0xe28]        # 402065401243: call   4010b0 <strncmp@plt>401248: test   eax,eax40124a: je     401253
```

`strncmp(input, [0x402065], 8)`. Looking at `0x402065` in the `.rodata` dump, I land right on `EthACTF{`. Then, a bit lower:

```nasm
401253: mov    rax,QWORD PTR [rbp-0x8]401257: add    rax,0x2340125b: movzx  eax,BYTE PTR [rax]40125e: cmp    al,0x7d
```

`input[0x23]` (index 35, the 36th character) compared to `0x7d`, which is the ASCII code of `}`. So the expected format is indeed an `EthACTF{` prefix and a `}` suffix in the last position, consistent with the length of 36 found in stage 1.

**Stage 3** at address `0x401270`:

```nasm
40128c: mov    eax,DWORD PTR [rbp-0x8]401296: add    rax,rdx401299: movzx  eax,BYTE PTR [rax]40129f: add    DWORD PTR [rbp-0x4],eax     ; accumulateur += input[i]4012a2: add    DWORD PTR [rbp-0x8],0x1     ; i++4012a6: cmp    DWORD PTR [rbp-0x8],0x234012aa: jle    40128c                      ; boucle tant que i <= 0x23
```

It is a simple loop that sums all the bytes of the input (from index 0 to 35 inclusive). Right after:

```nasm
4012ac: mov    eax,DWORD PTR [rbp-0x4]4012af: movzx  edx,al4012b2: mov    eax,0xffffff954012b7: movzx  eax,al4012ba: cmp    edx,eax
```

The compiler loads `0xffffff95` but keeps only the low byte (`movzx eax,al`), so the comparison is actually done against `0x95`. The sum of all the bytes, modulo 256, must equal **0x95** (149).

**Stage 4**: at address `0x4012c4`, the most interesting part:

```nasm
4012ef: movsxd rax,ecx4012f2: imul   rax,rax,0x2aaaaaab4012f9: shr    rax,0x204012fd: mov    rdx,rax401300: mov    eax,ecx401302: sar    eax,0x1f401305: sub    edx,eax401307: mov    eax,edx401309: add    eax,eax          ; edx*240130b: add    eax,edx          ; edx*2 + edx = edx*340130d: add    eax,eax          ; (edx*3)*2 = edx*6  <- deuxième "add eax,eax" !40130f: sub    ecx,eax          ; k = i - edx*6
```

I almost miss it on the first pass: I mechanically count the `add eax,eax` instructions thinking there is only one, which would give `edx*3` and a modulo 3. But reading line by line, there are indeed **two** consecutive ones (`40130d` in addition to `401309`), so the final result is `edx*6`, not `edx*3`. It is `0x2aaaaaab` combined with this double doubling that betrays a magic division by 6, a classic compiler replacement of a division by a constant. So `k = i % 6`, not `i % 3` as I had first believed.

The rest of stage 4 confirms it, with the key and the table:

```nasm
401316: lea    rdx,[rip+0xd03]        # 402020   <- table clé40131d: movzx  eax,BYTE PTR [rax+rdx*1]   ; eax = clé[k]401321: xor    al,BYTE PTR [rbp-0x5]      ; clé[k] ^ input[i]401324: mov    BYTE PTR [rbp-0x6],al40132a: add    BYTE PTR [rbp-0x6],al      ; (en fait += i, cf plus haut mov eax,[rbp-0x4])401332: lea    rdx,[rip+0xd07]        # 402040   <- table cible401339: movzx  eax,BYTE PTR [rax+rdx*1]40133d: cmp    BYTE PTR [rbp-0x6],al
```

So for each `i` from 0 to 35: `(key[i%6] XOR input[i]) + i (mod 256)` must equal `target[i]`, where `key` is at `0x402020` and `target` at `0x402040`.

### Extracting the right constants

I go back to fetch precisely the bytes at the two identified addresses:

```bash
objdump -s -j .rodata license_checker
```

```
402020: 4b1a7e33 995c0000 ...
402040: 0e6f1875 de0d1368 2453f77a 2085157b
402050: 0b36513c 3556c041 9081271d 13583247
402060: 6e22d144
```

- **Key** (first 6 usable bytes, consistent with the modulo 6): `4b 1a 7e 33 99 5c`
- **Target table** (36 bytes): `0e6f1875de0d13682453f77a2085157b0b36513c3556c0419081271d135832476e22d144`

### Solving the equation backwards

Since XOR and addition are reversible operations, there is no need to bruteforce anything; I solve the equation backwards directly in Python:

```python
key6 = bytes.fromhex("4b1a7e33995c")
target = bytes.fromhex("0e6f1875de0d13682453f77a2085157b0b36513c3556c0419081271d135832476e22d144")

recovered = bytearray(36)
for i in range(36):
    val = (target[i] - i) % 256
    recovered[i] = key6[i % 6] ^ val

print(recovered.decode())
```

The result shows up, and it is the flag.
That one was hard.

![The recovered flag](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_72.png)
{: .shadow .rounded-10 }

### **`EthACTF{byt3_by_byt3_r3v3rs1ng_2026}`**

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
