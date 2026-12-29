---
title: "ESIG Tech Arena CTF 2026: Nested Dolls"
date: 2026-09-17 12:00:00 +0000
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
| **Flag** | `EthACTF{v1rtu4l_m4ch1n3s_4ll_th3_w4y_d0wn_t34vm}` |
| **Solved By** | **5KY11D01** |

---

This challenge gives us an archive named **`Reverse_vi.zip`** with the following description:

Only "true blue teamers" can pass here, trust me.

The binary contains no string comparison. It also does not contain the algorithm that validates your flag. It contains the program that runs the algorithm that validates your flag.

`./crackme <flag>` -> `Correct!`

Let us go.

So, to start, we extract the content of the archive with `unzip`. Here is the output:

![Extracting the archive](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_62.png)
{: .shadow .rounded-10 }

We notice a `crackme` file inside a `Reverse` folder. We move into that folder, run `file` on `crackme`, and prepare it with `chmod` and `readelf`.

So we have 4 commands to type in this order:

```bash
cd Reverse
file crackme
chmod +x crackme 
readelf -S crackme
```

Here is the output of the four commands:

![file and readelf output, part 1](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_63.png)
{: .shadow .rounded-10 }

![file and readelf output, part 2](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_64.png)
{: .shadow .rounded-10 }

`chmod +x` grants the execution rights needed to run the binary later, `file` identifies the file type (here a 64-bit stripped ELF, which confirms that reverse engineering without symbols will be needed), and `readelf -S` lists the binary's sections (`.text`, `.data`, `.rodata`, etc.) with their addresses and sizes.

### <u>**Result**</u>: we see a stripped x86-64 ELF, with a small `.text` section and a `.data` section at `0x4000` of size `0x24c`.

Now we disassemble the main function with `objdump`, using the following command:

```bash
objdump -d -M intel crackme --start-address=0x1180 --stop-address=0x1440 > main.txt
cat main.txt
```

Here is the output of that command:

```bash
Déassemblage de la section .text :

0000000000001180 <.text>:
    1180:       f3 0f 1e fa             endbr64
    1184:       41 56                   push   r14
    1186:       41 55                   push   r13
    1188:       41 54                   push   r12
    118a:       55                      push   rbp
    118b:       53                      push   rbx
    118c:       48 81 ec 50 01 00 00    sub    rsp,0x150
    1193:       64 48 8b 04 25 28 00    mov    rax,QWORD PTR fs:0x28
    119a:       00 00 
    119c:       48 89 84 24 48 01 00    mov    QWORD PTR [rsp+0x148],rax
    11a3:       00 
    11a4:       31 c0                   xor    eax,eax
    11a6:       83 ff 02                cmp    edi,0x2
    11a9:       0f 85 5e 01 00 00       jne    130d <__fprintf_chk@plt+0x19d>
    11af:       48 8b 5e 08             mov    rbx,QWORD PTR [rsi+0x8]
    11b3:       48 89 df                mov    rdi,rbx
    11b6:       e8 55 ff ff ff          call   1110 <strlen@plt>
    11bb:       48 83 f8 30             cmp    rax,0x30
    11bf:       0f 85 0d 01 00 00       jne    12d2 <__fprintf_chk@plt+0x162>
    11c5:       49 89 e4                mov    r12,rsp
    11c8:       b9 0c 00 00 00          mov    ecx,0xc
    11cd:       48 89 de                mov    rsi,rbx
    11d0:       4c 89 e7                mov    rdi,r12
    11d3:       f3 a5                   rep movs DWORD PTR [rdi],DWORD PTR [rsi]
    11d5:       bf 2c 02 00 00          mov    edi,0x22c
    11da:       e8 71 ff ff ff          call   1150 <malloc@plt>
    11df:       48 8d 35 3a 2e 00 00    lea    rsi,[rip+0x2e3a]        # 4020 <__fprintf_chk@plt+0x2eb0>
    11e6:       b9 45 00 00 00          mov    ecx,0x45
    11eb:       48 89 c7                mov    rdi,rax
    11ee:       48 89 c5                mov    rbp,rax
    11f1:       f3 48 a5                rep movs QWORD PTR [rdi],QWORD PTR [rsi]
    11f4:       8b 06                   mov    eax,DWORD PTR [rsi]
    11f6:       48 8d 35 23 0f 00 00    lea    rsi,[rip+0xf23]        # 2120 <__fprintf_chk@plt+0xfb0>
    11fd:       89 07                   mov    DWORD PTR [rdi],eax
    11ff:       48 8d 3d 1c 0f 00 00    lea    rdi,[rip+0xf1c]        # 2122 <__fprintf_chk@plt+0xfb2>
    1206:       e8 55 ff ff ff          call   1160 <fopen@plt>
    120b:       49 89 c5                mov    r13,rax
    120e:       48 85 c0                test   rax,rax
    1211:       0f 84 2b 01 00 00       je     1342 <__fprintf_chk@plt+0x1d2>
    1217:       49 be 54 72 61 63 65    movabs r14,0x6950726563617254
    121e:       72 50 69 
    1221:       48 8d 5c 24 40          lea    rbx,[rsp+0x40]
    1226:       66 2e 0f 1f 84 00 00    cs nop WORD PTR [rax+rax*1+0x0]
    122d:       00 00 00 
    1230:       4c 89 ea                mov    rdx,r13
    1233:       be 00 01 00 00          mov    esi,0x100
    1238:       48 89 df                mov    rdi,rbx
    123b:       e8 f0 fe ff ff          call   1130 <fgets@plt>
    1240:       48 85 c0                test   rax,rax
    1243:       0f 84 bd 00 00 00       je     1306 <__fprintf_chk@plt+0x196>
    1249:       4c 39 33                cmp    QWORD PTR [rbx],r14
    124c:       75 e2                   jne    1230 <__fprintf_chk@plt+0xc0>
    124e:       66 81 7b 08 64 3a       cmp    WORD PTR [rbx+0x8],0x3a64
    1254:       75 da                   jne    1230 <__fprintf_chk@plt+0xc0>
    1256:       48 8d 7c 24 4a          lea    rdi,[rsp+0x4a]
    125b:       ba 0a 00 00 00          mov    edx,0xa
    1260:       31 f6                   xor    esi,esi
    1262:       bb a5 a5 a5 a5          mov    ebx,0xa5a5a5a5
    1267:       e8 d4 fe ff ff          call   1140 <strtol@plt>
    126c:       85 c0                   test   eax,eax
    126e:       0f 84 92 00 00 00       je     1306 <__fprintf_chk@plt+0x196>
    1274:       4c 89 ef                mov    rdi,r13
    1277:       e8 84 fe ff ff          call   1100 <fclose@plt>
    127c:       89 d8                   mov    eax,ebx
    127e:       48 89 ea                mov    rdx,rbp
    1281:       48 8d b5 2c 02 00 00    lea    rsi,[rbp+0x22c]
    1288:       35 de c0 ad de          xor    eax,0xdeadc0de
    128d:       0f 1f 00                nop    DWORD PTR [rax]
    1290:       69 c0 6d 4e c6 41       imul   eax,eax,0x41c64e6d
    1296:       05 39 30 00 00          add    eax,0x3039
    129b:       89 c1                   mov    ecx,eax
    129d:       c1 e9 10                shr    ecx,0x10
    12a0:       30 0a                   xor    BYTE PTR [rdx],cl
    12a2:       48 83 c2 01             add    rdx,0x1
    12a6:       48 39 d6                cmp    rsi,rdx
    12a9:       75 e5                   jne    1290 <__fprintf_chk@plt+0x120>
    12ab:       4c 89 e6                mov    rsi,r12
    12ae:       48 89 ef                mov    rdi,rbp
    12b1:       e8 8a 01 00 00          call   1440 <__fprintf_chk@plt+0x2d0>
    12b6:       85 c0                   test   eax,eax
    12b8:       74 75                   je     132f <__fprintf_chk@plt+0x1bf>
    12ba:       48 8d 3d 59 0e 00 00    lea    rdi,[rip+0xe59]        # 211a <__fprintf_chk@plt+0xfaa>
    12c1:       e8 2a fe ff ff          call   10f0 <puts@plt>
    12c6:       48 89 ef                mov    rdi,rbp
    12c9:       e8 12 fe ff ff          call   10e0 <free@plt>
    12ce:       31 c0                   xor    eax,eax
    12d0:       eb 11                   jmp    12e3 <__fprintf_chk@plt+0x173>
    12d2:       48 8d 3d 41 0e 00 00    lea    rdi,[rip+0xe41]        # 211a <__fprintf_chk@plt+0xfaa>
    12d9:       e8 12 fe ff ff          call   10f0 <puts@plt>
    12de:       b8 01 00 00 00          mov    eax,0x1
    12e3:       48 8b 94 24 48 01 00    mov    rdx,QWORD PTR [rsp+0x148]
    12ea:       00 
    12eb:       64 48 2b 14 25 28 00    sub    rdx,QWORD PTR fs:0x28
    12f2:       00 00 
    12f4:       75 47                   jne    133d <__fprintf_chk@plt+0x1cd>
    12f6:       48 81 c4 50 01 00 00    add    rsp,0x150
    12fd:       5b                      pop    rbx
    12fe:       5d                      pop    rbp
    12ff:       41 5c                   pop    r12
    1301:       41 5d                   pop    r13
    1303:       41 5e                   pop    r14
    1305:       c3                      ret
    1306:       31 db                   xor    ebx,ebx
    1308:       e9 67 ff ff ff          jmp    1274 <__fprintf_chk@plt+0x104>
    130d:       48 8b 0e                mov    rcx,QWORD PTR [rsi]
    1310:       48 8b 3d 49 2f 00 00    mov    rdi,QWORD PTR [rip+0x2f49]        # 4260 <stderr@GLIBC_2.2.5>
    1317:       48 8d 15 ea 0d 00 00    lea    rdx,[rip+0xdea]        # 2108 <__fprintf_chk@plt+0xf98>
    131e:       be 02 00 00 00          mov    esi,0x2
    1323:       e8 48 fe ff ff          call   1170 <__fprintf_chk@plt>
    1328:       b8 02 00 00 00          mov    eax,0x2
    132d:       eb b4                   jmp    12e3 <__fprintf_chk@plt+0x173>
    132f:       48 8d 3d 09 0e 00 00    lea    rdi,[rip+0xe09]        # 213f <__fprintf_chk@plt+0xfcf>
    1336:       e8 b5 fd ff ff          call   10f0 <puts@plt>
    133b:       eb 89                   jmp    12c6 <__fprintf_chk@plt+0x156>
    133d:       e8 de fd ff ff          call   1120 <__stack_chk_fail@plt>
    1342:       31 db                   xor    ebx,ebx
    1344:       e9 33 ff ff ff          jmp    127c <__fprintf_chk@plt+0x10c>
    1349:       0f 1f 80 00 00 00 00    nop    DWORD PTR [rax+0x0]
    1350:       f3 0f 1e fa             endbr64
    1354:       31 ed                   xor    ebp,ebp
    1356:       49 89 d1                mov    r9,rdx
    1359:       5e                      pop    rsi
    135a:       48 89 e2                mov    rdx,rsp
    135d:       48 83 e4 f0             and    rsp,0xfffffffffffffff0
    1361:       50                      push   rax
    1362:       54                      push   rsp
    1363:       45 31 c0                xor    r8d,r8d
    1366:       31 c9                   xor    ecx,ecx
    1368:       48 8d 3d 11 fe ff ff    lea    rdi,[rip+0xfffffffffffffe11]        # 1180 <__fprintf_chk@plt+0x10>
    136f:       ff 15 63 2c 00 00       call   QWORD PTR [rip+0x2c63]        # 3fd8 <__fprintf_chk@plt+0x2e68>
    1375:       f4                      hlt
    1376:       66 2e 0f 1f 84 00 00    cs nop WORD PTR [rax+rax*1+0x0]
    137d:       00 00 00 
    1380:       48 8d 3d c9 2e 00 00    lea    rdi,[rip+0x2ec9]        # 4250 <__fprintf_chk@plt+0x30e0>
    1387:       48 8d 05 c2 2e 00 00    lea    rax,[rip+0x2ec2]        # 4250 <__fprintf_chk@plt+0x30e0>
    138e:       48 39 f8                cmp    rax,rdi
    1391:       74 15                   je     13a8 <__fprintf_chk@plt+0x238>
    1393:       48 8b 05 46 2c 00 00    mov    rax,QWORD PTR [rip+0x2c46]        # 3fe0 <__fprintf_chk@plt+0x2e70>
    139a:       48 85 c0                test   rax,rax
    139d:       74 09                   je     13a8 <__fprintf_chk@plt+0x238>
    139f:       ff e0                   jmp    rax
    13a1:       0f 1f 80 00 00 00 00    nop    DWORD PTR [rax+0x0]
    13a8:       c3                      ret
    13a9:       0f 1f 80 00 00 00 00    nop    DWORD PTR [rax+0x0]
    13b0:       48 8d 3d 99 2e 00 00    lea    rdi,[rip+0x2e99]        # 4250 <__fprintf_chk@plt+0x30e0>
    13b7:       48 8d 35 92 2e 00 00    lea    rsi,[rip+0x2e92]        # 4250 <__fprintf_chk@plt+0x30e0>
    13be:       48 29 fe                sub    rsi,rdi
    13c1:       48 89 f0                mov    rax,rsi
    13c4:       48 c1 ee 3f             shr    rsi,0x3f
    13c8:       48 c1 f8 03             sar    rax,0x3
    13cc:       48 01 c6                add    rsi,rax
    13cf:       48 d1 fe                sar    rsi,1
    13d2:       74 14                   je     13e8 <__fprintf_chk@plt+0x278>
    13d4:       48 8b 05 15 2c 00 00    mov    rax,QWORD PTR [rip+0x2c15]        # 3ff0 <__fprintf_chk@plt+0x2e80>
    13db:       48 85 c0                test   rax,rax
    13de:       74 08                   je     13e8 <__fprintf_chk@plt+0x278>
    13e0:       ff e0                   jmp    rax
    13e2:       66 0f 1f 44 00 00       nop    WORD PTR [rax+rax*1+0x0]
    13e8:       c3                      ret
    13e9:       0f 1f 80 00 00 00 00    nop    DWORD PTR [rax+0x0]
    13f0:       f3 0f 1e fa             endbr64
    13f4:       80 3d 6d 2e 00 00 00    cmp    BYTE PTR [rip+0x2e6d],0x0        # 4268 <stderr@GLIBC_2.2.5+0x8>
    13fb:       75 2b                   jne    1428 <__fprintf_chk@plt+0x2b8>
    13fd:       55                      push   rbp
    13fe:       48 83 3d f2 2b 00 00    cmp    QWORD PTR [rip+0x2bf2],0x0        # 3ff8 <__fprintf_chk@plt+0x2e88>
    1405:       00 
    1406:       48 89 e5                mov    rbp,rsp
    1409:       74 0c                   je     1417 <__fprintf_chk@plt+0x2a7>
    140b:       48 8b 3d f6 2b 00 00    mov    rdi,QWORD PTR [rip+0x2bf6]        # 4008 <__fprintf_chk@plt+0x2e98>
    1412:       e8 b9 fc ff ff          call   10d0 <__cxa_finalize@plt>
    1417:       e8 64 ff ff ff          call   1380 <__fprintf_chk@plt+0x210>
    141c:       c6 05 45 2e 00 00 01    mov    BYTE PTR [rip+0x2e45],0x1        # 4268 <stderr@GLIBC_2.2.5+0x8>
    1423:       5d                      pop    rbp
    1424:       c3                      ret
    1425:       0f 1f 00                nop    DWORD PTR [rax]
    1428:       c3                      ret
    1429:       0f 1f 80 00 00 00 00    nop    DWORD PTR [rax+0x0]
    1430:       f3 0f 1e fa             endbr64
    1434:       e9 77 ff ff ff          jmp    13b0 <__fprintf_chk@plt+0x240>
    1439:       0f 1f 80 00 00 00 00    nop    DWORD PTR [rax+0x0]
                                                                                                                         
```

On to the analysis:

We spot:

- `strlen(argv[1]) == 0x30` -> a 48-character flag is mandatory, at lines `11b3 - 11bf`:

```
11b3: mov rdi,rbx
11b6: call 1110 <strlen@plt>
11bb: cmp rax,0x30
11bf: jne 12d2 ...
```

- Anti-debug: reading `/proc/self/status`, parsing the `TracerPid`, XOR with `0xdeadc0de`, at lines `1206 - 1288`:

```
1206: call 1160 <fopen@plt>          (ouvre le fichier, ici /proc/self/status)
1249-1254: cmp/jne ...                (recherche la ligne "TracerPid:")
1267: call 1140 <strtol@plt>          (parse la valeur numérique)
1288: xor eax,0xdeadc0de              (XOR avec la constante)
```

- A `malloc(0x22c)`, then a copy of `0x45` qwords (`0x228` bytes) from `.data+0x20` (address `0x4020`), with a byte-by-byte LCG decryption loop at lines `11d5 - 12a9`:

```
11d5: mov edi,0x22c
11da: call 1150 <malloc@plt>
11df: lea rsi,[rip+0x2e3a]        # 4020
11e6: mov ecx,0x45
11f1: rep movs QWORD PTR [rdi],QWORD PTR [rsi]   (copie du blob chiffré)
1288-12a9: boucle LCG (imul/add/shr/xor) qui déchiffre octet par octet
```

- A call to a function at `0x1440` (the VM interpreter) on this decrypted buffer plus your input, at lines `12ab - 12b8`:

```
12ab: mov rsi,r12          (input original)
12ae: mov rdi,rbp          (buffer déchiffré)
12b1: call 1440 ...        (appel de la VM)
12b6: test eax,eax
12b8: je 132f              (si résultat == 0 -> "Correct!")
```

We have seen that the binary does **not directly** contain the validation algorithm in readable x86 code; it only contains a small generic interpreter (the VM at `0x1440`) that runs a **program** (the bytecode). This program is not stored in clear either: it is encrypted in `.data`, and is only decrypted at execution time (lines `1288`-`12a9`, the LCG loop that XORs each byte).

So to understand the real flag-checking logic, we first have to retrieve **exactly the same raw bytes** that the program itself copies and decrypts (the `rep movs QWORD` at `0x11f1`, which copies `0x22c` bytes from address `0x4020` of `.data`).

So we extract the encrypted blob with a Python script given by **Claude**:

```bash
python3 -c "
with open('crackme','rb') as f:
    data = f.read()
# .data commence à offset fichier 0x3000 (vaddr 0x4000)
blob = data[0x3020:0x3020+0x22c]
open('bytecode_enc.bin','wb').write(blob)
print(len(blob))
"
```

We get 556 as a result:

![The blob size, 556 bytes](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_65.png)
{: .shadow .rounded-10 }

That is the exact size of the encrypted blob to extract, and it comes straight from two clues in the disassembly of `main`:

- `1290`. `mov edi,0x22c` -> the `malloc` allocates **556 bytes** (`0x22c = 2*256 + 12 = 556`).
- `11e6`: `mov ecx,0x45` with `rep movs QWORD` -> it copies **0x45 = 69 qwords**, i.e. `69 x 8 = 552` bytes.

Now we decrypt this 556-byte blob we just extracted.

We reproduce in Python exactly the LCG loop seen in the disassembly (lines `1288`-`12a9`):

- Initial seed = `TracerPid XOR 0xdeadc0de`. Since we have no debugger attached, `TracerPid = 0`, so seed = `0xdeadc0de`.
- For each byte: `seed = seed * 0x41c64e6d + 0x3039` (mod 2^32), then we XOR the byte with `(seed >> 16) & 0xFF`.

To do this, we run 2 Python scripts, `extract.py` and `decrypt.py`, given by Claude:

### Script 1: extracting the encrypted blob (556 bytes)

```python
# extract.py
with open('crackme', 'rb') as f:
    data = f.read()

# .data commence à l'offset fichier 0x3000 (vaddr 0x4000)
# le blob chiffré est à vaddr 0x4020 -> offset fichier 0x3020
# taille = 0x22c (556 octets), comme vu dans malloc(0x22c) à l'adresse 11d5
start = 0x3020
size  = 0x22c  # 556 octets

blob = bytearray(data[start:start+size])

with open('bytecode_enc.bin', 'wb') as f:
    f.write(blob)

print("Taille extraite:", len(blob))
```

### Script 2: decryption (LCG, seed = TracerPid XOR 0xdeadc0de)

```python
# decrypt.py
with open('bytecode_enc.bin', 'rb') as f:
    blob = bytearray(f.read())

# TracerPid = 0 (pas de débogueur attaché)
seed = 0 ^ 0xdeadc0de

out = bytearray()
for b in blob:
    seed = (seed * 0x41c64e6d + 0x3039) & 0xffffffff
    k = (seed >> 16) & 0xff
    out.append(b ^ k)

with open('bytecode_dec.bin', 'wb') as f:
    f.write(out)

print("Déchiffré:", len(out), "octets")
print(out.hex())
```

Here is the output of the scripts:

![The scripts output](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_66.png)
{: .shadow .rounded-10 }

### Analysis

- **`extract.py`** did output **556 bytes** (`0x22c`) from `.data`, matching exactly the size of the `malloc(0x22c)` seen in `main`.
- **`decrypt.py`** produced a decrypted bytecode of **556 bytes**, starting with `10 00 02 b0 ad 1b 10 06 10 00 00 00 10 05 04 00...`.

### What we can already read in this bytecode

Just by looking at the first bytes, we recognize the structure we had guessed:

- `10 00 02b0ad1b` -> opcode `0x10` (immediate LOAD) on register `0`, with the value `0x1badb002`, which is exactly the **internal LCG seed** spotted earlier.
- `10 06 10000000` -> LOAD register `6` = `0x10` (16).
- `10 05 04000000` -> LOAD register `5` = `4`.

These consistent values confirm that **the decryption is correct**: if the `TracerPid` or the LCG had been reproduced wrong, we would have gotten unreadable noise instead of valid opcodes followed by "round" immediates like `0x1badb002` or `4`.

We also see, further in the stream, repetitive patterns (`31 06 03`, `10 06 c8000000`, `10 06 ca000000`...) that correspond to loops with counters, consistent with the XTEA algorithm we ended up identifying (a 32-round loop, then an outer loop over 6 blocks).

### Conclusion

The bytecode is correctly extracted and decrypted. We now have the raw material to properly disassemble this byte stream into readable instructions, relying on the VM's jump table (`0x1440`/`0x2004`) to know the exact meaning of each opcode (`0x10`, `0x11`, `0x20`...`0x50`, `0xFF`).

We now disassemble the VM interpreter with `objdump`.

We enter the following command:

```bash
objdump -d -M intel crackme --start-address=0x1440 --stop-address=0x1678 > vm.txt
cat vm.txt
```

Here is the output of that command:

```bash
0000000000001440 <.text+0x2c0>:
    1440:       48 81 ec 38 04 00 00    sub    rsp,0x438
    1447:       f3 0f 6f 0e             movdqu xmm1,XMMWORD PTR [rsi]
    144b:       66 0f ef c0             pxor   xmm0,xmm0
    144f:       49 89 f8                mov    r8,rdi
    1452:       64 48 8b 04 25 28 00    mov    rax,QWORD PTR fs:0x28
    1459:       00 00 
    145b:       48 89 84 24 28 04 00    mov    QWORD PTR [rsp+0x428],rax
    1462:       00 
    1463:       31 c0                   xor    eax,eax
    1465:       f3 0f 6f 56 10          movdqu xmm2,XMMWORD PTR [rsi+0x10]
    146a:       f3 0f 6f 5e 20          movdqu xmm3,XMMWORD PTR [rsi+0x20]
    146f:       48 8d 54 24 20          lea    rdx,[rsp+0x20]
    1474:       48 89 d7                mov    rdi,rdx
    1477:       b9 80 00 00 00          mov    ecx,0x80
    147c:       0f 29 04 24             movaps XMMWORD PTR [rsp],xmm0
    1480:       31 d2                   xor    edx,edx
    1482:       0f 29 44 24 10          movaps XMMWORD PTR [rsp+0x10],xmm0
    1487:       be 00 09 3d 00          mov    esi,0x3d0900
    148c:       4c 8d 0d 71 0b 00 00    lea    r9,[rip+0xb71]        # 2004 <__fprintf_chk@plt+0xe94>
    1493:       f3 48 ab                rep stos QWORD PTR [rdi],rax
    1496:       0f 29 4c 24 20          movaps XMMWORD PTR [rsp+0x20],xmm1
    149b:       0f 29 54 24 30          movaps XMMWORD PTR [rsp+0x30],xmm2
    14a0:       0f 29 5c 24 40          movaps XMMWORD PTR [rsp+0x40],xmm3
    14a5:       0f 1f 00                nop    DWORD PTR [rax]
    14a8:       41 0f b6 04 10          movzx  eax,BYTE PTR [r8+rdx*1]
    14ad:       48 8d 7a 01             lea    rdi,[rdx+0x1]
    14b1:       3c 50                   cmp    al,0x50
    14b3:       77 18                   ja     14cd <__fprintf_chk@plt+0x35d>
    14b5:       3c 0f                   cmp    al,0xf
    14b7:       76 46                   jbe    14ff <__fprintf_chk@plt+0x38f>
    14b9:       83 e8 10                sub    eax,0x10
    14bc:       3c 40                   cmp    al,0x40
    14be:       77 3f                   ja     14ff <__fprintf_chk@plt+0x38f>
    14c0:       0f b6 c0                movzx  eax,al
    14c3:       49 63 04 81             movsxd rax,DWORD PTR [r9+rax*4]
    14c7:       4c 01 c8                add    rax,r9
    14ca:       3e ff e0                notrack jmp rax
    14cd:       04 01                   add    al,0x1
    14cf:       75 2e                   jne    14ff <__fprintf_chk@plt+0x38f>
    14d1:       8b 44 24 1c             mov    eax,DWORD PTR [rsp+0x1c]
    14d5:       eb 2b                   jmp    1502 <__fprintf_chk@plt+0x392>
    14d7:       41 0f b6 4c 10 02       movzx  ecx,BYTE PTR [r8+rdx*1+0x2]
    14dd:       41 0f b6 3c 38          movzx  edi,BYTE PTR [r8+rdi*1]
    14e2:       48 83 c2 03             add    rdx,0x3
    14e6:       8b 04 bc                mov    eax,DWORD PTR [rsp+rdi*4]
    14e9:       0b 04 8c                or     eax,DWORD PTR [rsp+rcx*4]
    14ec:       89 04 bc                mov    DWORD PTR [rsp+rdi*4],eax
    14ef:       90                      nop
    14f0:       48 81 fa 2b 02 00 00    cmp    rdx,0x22b
    14f7:       77 06                   ja     14ff <__fprintf_chk@plt+0x38f>
    14f9:       48 83 ee 01             sub    rsi,0x1
    14fd:       75 a9                   jne    14a8 <__fprintf_chk@plt+0x338>
    14ff:       83 c8 ff                or     eax,0xffffffff
    1502:       48 8b 94 24 28 04 00    mov    rdx,QWORD PTR [rsp+0x428]
    1509:       00 
    150a:       64 48 2b 14 25 28 00    sub    rdx,QWORD PTR fs:0x28
    1511:       00 00 
    1513:       0f 85 57 01 00 00       jne    1670 <__fprintf_chk@plt+0x500>
    1519:       48 81 c4 38 04 00 00    add    rsp,0x438
    1520:       c3                      ret
    1521:       41 0f b6 04 38          movzx  eax,BYTE PTR [r8+rdi*1]
    1526:       83 3c 84 00             cmp    DWORD PTR [rsp+rax*4],0x0
    152a:       0f 84 37 01 00 00       je     1667 <__fprintf_chk@plt+0x4f7>
    1530:       41 0f b7 54 10 02       movzx  edx,WORD PTR [r8+rdx*1+0x2]
    1536:       eb b8                   jmp    14f0 <__fprintf_chk@plt+0x380>
    1538:       41 0f b7 14 38          movzx  edx,WORD PTR [r8+rdi*1]
    153d:       eb b1                   jmp    14f0 <__fprintf_chk@plt+0x380>
    153f:       41 0f b6 44 10 02       movzx  eax,BYTE PTR [r8+rdx*1+0x2]
    1545:       41 0f b6 0c 38          movzx  ecx,BYTE PTR [r8+rdi*1]
    154a:       48 83 c2 03             add    rdx,0x3
    154e:       0f b6 0c 8c             movzx  ecx,BYTE PTR [rsp+rcx*4]
    1552:       8b 04 84                mov    eax,DWORD PTR [rsp+rax*4]
    1555:       89 44 8c 20             mov    DWORD PTR [rsp+rcx*4+0x20],eax
    1559:       eb 95                   jmp    14f0 <__fprintf_chk@plt+0x380>
    155b:       41 0f b6 44 10 02       movzx  eax,BYTE PTR [r8+rdx*1+0x2]
    1561:       41 0f b6 0c 38          movzx  ecx,BYTE PTR [r8+rdi*1]
    1566:       48 83 c2 03             add    rdx,0x3
    156a:       0f b6 04 84             movzx  eax,BYTE PTR [rsp+rax*4]
    156e:       8b 44 84 20             mov    eax,DWORD PTR [rsp+rax*4+0x20]
    1572:       89 04 8c                mov    DWORD PTR [rsp+rcx*4],eax
    1575:       e9 76 ff ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    157a:       41 0f b6 4c 10 02       movzx  ecx,BYTE PTR [r8+rdx*1+0x2]
    1580:       41 0f b6 3c 38          movzx  edi,BYTE PTR [r8+rdi*1]
    1585:       48 83 c2 03             add    rdx,0x3
    1589:       8b 04 bc                mov    eax,DWORD PTR [rsp+rdi*4]
    158c:       0f af 04 8c             imul   eax,DWORD PTR [rsp+rcx*4]
    1590:       89 04 bc                mov    DWORD PTR [rsp+rdi*4],eax
    1593:       e9 58 ff ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    1598:       41 0f b6 04 38          movzx  eax,BYTE PTR [r8+rdi*1]
    159d:       41 0f b6 4c 10 02       movzx  ecx,BYTE PTR [r8+rdx*1+0x2]
    15a3:       48 83 c2 03             add    rdx,0x3
    15a7:       d3 2c 84                shr    DWORD PTR [rsp+rax*4],cl
    15aa:       e9 41 ff ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    15af:       41 0f b6 04 38          movzx  eax,BYTE PTR [r8+rdi*1]
    15b4:       41 0f b6 4c 10 02       movzx  ecx,BYTE PTR [r8+rdx*1+0x2]
    15ba:       48 83 c2 03             add    rdx,0x3
    15be:       d3 24 84                shl    DWORD PTR [rsp+rax*4],cl
    15c1:       e9 2a ff ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    15c6:       41 0f b6 4c 10 02       movzx  ecx,BYTE PTR [r8+rdx*1+0x2]
    15cc:       41 0f b6 3c 38          movzx  edi,BYTE PTR [r8+rdi*1]
    15d1:       48 83 c2 03             add    rdx,0x3
    15d5:       8b 04 bc                mov    eax,DWORD PTR [rsp+rdi*4]
    15d8:       23 04 8c                and    eax,DWORD PTR [rsp+rcx*4]
    15db:       89 04 bc                mov    DWORD PTR [rsp+rdi*4],eax
    15de:       e9 0d ff ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    15e3:       41 0f b6 4c 10 02       movzx  ecx,BYTE PTR [r8+rdx*1+0x2]
    15e9:       41 0f b6 3c 38          movzx  edi,BYTE PTR [r8+rdi*1]
    15ee:       48 83 c2 03             add    rdx,0x3
    15f2:       8b 04 bc                mov    eax,DWORD PTR [rsp+rdi*4]
    15f5:       33 04 8c                xor    eax,DWORD PTR [rsp+rcx*4]
    15f8:       89 04 bc                mov    DWORD PTR [rsp+rdi*4],eax
    15fb:       e9 f0 fe ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    1600:       41 0f b6 4c 10 02       movzx  ecx,BYTE PTR [r8+rdx*1+0x2]
    1606:       41 0f b6 3c 38          movzx  edi,BYTE PTR [r8+rdi*1]
    160b:       48 83 c2 03             add    rdx,0x3
    160f:       8b 04 bc                mov    eax,DWORD PTR [rsp+rdi*4]
    1612:       2b 04 8c                sub    eax,DWORD PTR [rsp+rcx*4]
    1615:       89 04 bc                mov    DWORD PTR [rsp+rdi*4],eax
    1618:       e9 d3 fe ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    161d:       41 0f b6 44 10 02       movzx  eax,BYTE PTR [r8+rdx*1+0x2]
    1623:       41 0f b6 0c 38          movzx  ecx,BYTE PTR [r8+rdi*1]
    1628:       48 83 c2 03             add    rdx,0x3
    162c:       8b 04 84                mov    eax,DWORD PTR [rsp+rax*4]
    162f:       01 04 8c                add    DWORD PTR [rsp+rcx*4],eax
    1632:       e9 b9 fe ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    1637:       41 0f b6 44 10 02       movzx  eax,BYTE PTR [r8+rdx*1+0x2]
    163d:       48 83 c2 03             add    rdx,0x3
    1641:       8b 0c 84                mov    ecx,DWORD PTR [rsp+rax*4]
    1644:       41 0f b6 04 38          movzx  eax,BYTE PTR [r8+rdi*1]
    1649:       89 0c 84                mov    DWORD PTR [rsp+rax*4],ecx
    164c:       e9 9f fe ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    1651:       41 8b 4c 10 02          mov    ecx,DWORD PTR [r8+rdx*1+0x2]
    1656:       41 0f b6 04 38          movzx  eax,BYTE PTR [r8+rdi*1]
    165b:       48 83 c2 06             add    rdx,0x6
    165f:       89 0c 84                mov    DWORD PTR [rsp+rax*4],ecx
    1662:       e9 89 fe ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    1667:       48 83 c2 04             add    rdx,0x4
    166b:       e9 80 fe ff ff          jmp    14f0 <__fprintf_chk@plt+0x380>
    1670:       e8 ab fa ff ff          call   1120 <__stack_chk_fail@plt>
```

## VM context

- `reg[0..127]`: 128 32-bit registers, stored on the stack (`rsp+0` to `rsp+0x1FF`).
- At startup, `reg[8]` to `reg[19]` (12 registers) directly contain the **12 dwords of the flag** (48 bytes of input copied there).
- `pc` = current position in the bytecode. At each instruction: `X = byte[pc+1]` and `Y = byte[pc+2]` (the two bytes following the opcode).

## Opcode table, with an explanation of each

| Opcode | Name | What it does | Explanation |
| --- | --- | --- | --- |
| `0x10` | LOAD | `reg[X] = imm32` | Loads a fixed 4-byte value (read at `pc+2..pc+6`) into register `X`. Used to initialize constants (key, counters...). |
| `0x11` | MOV | `reg[X] = reg[Y]` | A simple copy from one register to another. |
| `0x20` | ADD | `reg[X] += reg[Y]` | Classic addition between two registers. |
| `0x21` | SUB | `reg[X] -= reg[Y]` | Classic subtraction. |
| `0x22` | XOR | `reg[X] ^= reg[Y]` | Bitwise exclusive OR, typical of encryption algorithms. |
| `0x23` | AND | `reg[X] &= reg[Y]` | Bitwise AND. |
| `0x24` | SHL | `reg[X] <<= Y` | Left shift. **Trap:** here `Y` is used as-is as the number of bits to shift (an immediate value), not as an index to another register. |
| `0x25` | SHR | `reg[X] >>= Y` | Right shift, same remark: `Y` is an immediate constant. |
| `0x27` | MUL | `reg[X] *= reg[Y]` | Multiplication between two registers. |
| `0x30` | LDI (load indirect) | `reg[X] = reg[8 + (reg[Y] & 0xFF)]` | Here `Y` is not the direct index: we read **the value held in `reg[Y]`**, take its low byte, and use it as an index (offset by +8) to fetch another register. It is a "pointer" memory access. |
| `0x31` | STI (store indirect) | `reg[8 + (reg[X] & 0xFF)] = reg[Y]` | Symmetric to the previous one: we write `reg[Y]` at the address pointed to by `reg[X]` (another dereference). |
| `0x40` | JMP | `pc = word16(pc+1)` | Unconditional jump: the new `pc` is read directly on 2 bytes right after the opcode. |
| `0x41` | JZ | if `reg[X] == 0` -> `pc += 4` (we continue right after), otherwise -> `pc = word16(pc+2)` (we jump) | Conditional jump, used for loops (as long as the counter `reg[X]` is not 0, we loop). |
| `0x50` | OR | `reg[X] \|= reg[Y]` | Bitwise logical OR, used here as an error accumulator (if everything stays at 0 at the end, the flag is good). |
| `0xFF` | HALT | Stops execution and returns `reg[7]` | The value of `reg[7]` at that moment is the final result: `0` = correct flag, anything else = incorrect flag. |

## The two traps to remember

1. **SHL/SHR use an immediate value**, not a register, unlike all the other two-operand opcodes (ADD, SUB, XOR, AND, OR, MUL), which do `reg[X] op= reg[Y]`.
2. **LDI/STI do a double level of reading** (indirection): we do not read `reg[X]` or `reg[Y]` directly, but use their content as an index to a third register. It is this mechanism that lets the VM dynamically manipulate the array of 128 registers as a small addressable memory.

With these 15 rules, we have what we need to fully disassemble the decrypted bytecode and reconstruct the algorithm.

Now we disassemble `bytecode_dec.bin` with these precise rules. Claude will give us the Python script that lets us do it:

```python
import struct

with open('bytecode_dec.bin', 'rb') as f:
    d = f.read()

NAMES2 = {0x20:'ADD', 0x21:'SUB', 0x22:'XOR', 0x23:'AND', 0x27:'MUL', 0x50:'OR'}

def decode_one(pc):
    op = d[pc]

    if op == 0xff:
        return pc, "HALT", pc + 1

    if op == 0x10:
        X = d[pc+1]
        imm = struct.unpack_from('<I', d, pc+2)[0]
        return pc, f"LOAD  r{X} = {imm:#x}", pc + 6

    if op == 0x11:
        X, Y = d[pc+1], d[pc+2]
        return pc, f"MOV   r{X} = r{Y}", pc + 3

    if op in NAMES2:
        X, Y = d[pc+1], d[pc+2]
        return pc, f"{NAMES2[op]:5s} r{X} = r{X} op r{Y}", pc + 3

    if op == 0x24:
        X, Y = d[pc+1], d[pc+2]
        return pc, f"SHL   r{X} <<= {Y}", pc + 3

    if op == 0x25:
        X, Y = d[pc+1], d[pc+2]
        return pc, f"SHR   r{X} >>= {Y}", pc + 3

    if op == 0x30:
        X, Y = d[pc+1], d[pc+2]
        return pc, f"LDI   r{X} = mem[8+r{Y}]", pc + 3

    if op == 0x31:
        X, Y = d[pc+1], d[pc+2]
        return pc, f"STI   mem[8+r{X}] = r{Y}", pc + 3

    if op == 0x40:
        target = struct.unpack_from('<H', d, pc+1)[0]
        return pc, f"JMP   {target:#x}", pc + 3

    if op == 0x41:
        X = d[pc+1]
        target = struct.unpack_from('<H', d, pc+2)[0]
        return pc, f"JZ    r{X} == 0 ? pc+=4 : pc={target:#x}", pc + 4

    return pc, f"??? opcode {op:#x}", pc + 1

pc = 0
while pc < len(d):
    if pc + 4 > len(d):
        print(f"{pc:#05x}: TRAILING {d[pc:].hex()}")
        break
    p, s, npc = decode_one(pc)
    print(f"{p:#05x}: {s}")
    pc = npc
```

Here is the result of the disassembly:

```bash
0x000: LOAD  r0 = 0x1badb002
0x006: LOAD  r6 = 0x10
0x00c: LOAD  r5 = 0x4
0x012: LOAD  r3 = 0x19660d
0x018: MUL   r0 = r0 op r3
0x01b: LOAD  r3 = 0x3c6ef35f
0x021: ADD   r0 = r0 op r3
0x024: STI   mem[8+r6] = r0
0x027: LOAD  r3 = 0x1
0x02d: ADD   r6 = r6 op r3
0x030: LOAD  r3 = 0x1
0x036: SUB   r5 = r5 op r3
0x039: JZ    r5 == 0 ? pc+=4 : pc=0x12
0x03d: LOAD  r6 = 0x20
0x043: LOAD  r3 = 0xa3925570
0x049: STI   mem[8+r6] = r3
0x04c: LOAD  r6 = 0x21
0x052: LOAD  r3 = 0xfbe5e337
0x058: STI   mem[8+r6] = r3
0x05b: LOAD  r6 = 0x22
0x061: LOAD  r3 = 0x33f99a49
0x067: STI   mem[8+r6] = r3
0x06a: LOAD  r6 = 0x23
0x070: LOAD  r3 = 0x4bd49a16
0x076: STI   mem[8+r6] = r3
0x079: LOAD  r6 = 0x24
0x07f: LOAD  r3 = 0x5a27a74
0x085: STI   mem[8+r6] = r3
0x088: LOAD  r6 = 0x25
0x08e: LOAD  r3 = 0x42f18c72
0x094: STI   mem[8+r6] = r3
0x097: LOAD  r6 = 0x26
0x09d: LOAD  r3 = 0xcc44e996
0x0a3: STI   mem[8+r6] = r3
0x0a6: LOAD  r6 = 0x27
0x0ac: LOAD  r3 = 0x99f7a090
0x0b2: STI   mem[8+r6] = r3
0x0b5: LOAD  r6 = 0x28
0x0bb: LOAD  r3 = 0xe63532e3
0x0c1: STI   mem[8+r6] = r3
0x0c4: LOAD  r6 = 0x29
0x0ca: LOAD  r3 = 0xc634bc07
0x0d0: STI   mem[8+r6] = r3
0x0d3: LOAD  r6 = 0x2a
0x0d9: LOAD  r3 = 0xb2e1dfe6
0x0df: STI   mem[8+r6] = r3
0x0e2: LOAD  r6 = 0x2b
0x0e8: LOAD  r3 = 0xd18b3630
0x0ee: STI   mem[8+r6] = r3
0x0f1: LOAD  r7 = 0x0
0x0f7: LOAD  r6 = 0xc8
0x0fd: LOAD  r3 = 0x0
0x103: STI   mem[8+r6] = r3
0x106: LOAD  r6 = 0xca
0x10c: LOAD  r3 = 0x6
0x112: STI   mem[8+r6] = r3
0x115: LOAD  r6 = 0xc8
0x11b: LDI   r5 = mem[8+r6]
0x11e: MOV   r6 = r5
0x121: LDI   r0 = mem[8+r6]
0x124: LOAD  r3 = 0x1
0x12a: ADD   r6 = r6 op r3
0x12d: LDI   r1 = mem[8+r6]
0x130: LOAD  r2 = 0x0
0x136: LOAD  r6 = 0xc9
0x13c: LOAD  r3 = 0x20
0x142: STI   mem[8+r6] = r3
0x145: LOAD  r3 = 0x9e3779b9
0x14b: ADD   r2 = r2 op r3
0x14e: MOV   r3 = r1
0x151: SHL   r3 <<= 4
0x154: LOAD  r6 = 0x10
0x15a: LDI   r4 = mem[8+r6]
0x15d: ADD   r3 = r3 op r4
0x160: MOV   r4 = r1
0x163: ADD   r4 = r4 op r2
0x166: XOR   r3 = r3 op r4
0x169: MOV   r4 = r1
0x16c: SHR   r4 >>= 5
0x16f: LOAD  r6 = 0x11
0x175: LDI   r5 = mem[8+r6]
0x178: ADD   r4 = r4 op r5
0x17b: XOR   r3 = r3 op r4
0x17e: ADD   r0 = r0 op r3
0x181: MOV   r3 = r0
0x184: SHL   r3 <<= 4
0x187: LOAD  r6 = 0x12
0x18d: LDI   r4 = mem[8+r6]
0x190: ADD   r3 = r3 op r4
0x193: MOV   r4 = r0
0x196: ADD   r4 = r4 op r2
0x199: XOR   r3 = r3 op r4
0x19c: MOV   r4 = r0
0x19f: SHR   r4 >>= 5
0x1a2: LOAD  r6 = 0x13
0x1a8: LDI   r5 = mem[8+r6]
0x1ab: ADD   r4 = r4 op r5
0x1ae: XOR   r3 = r3 op r4
0x1b1: ADD   r1 = r1 op r3
0x1b4: LOAD  r6 = 0xc9
0x1ba: LDI   r3 = mem[8+r6]
0x1bd: LOAD  r4 = 0x1
0x1c3: SUB   r3 = r3 op r4
0x1c6: STI   mem[8+r6] = r3
0x1c9: JZ    r3 == 0 ? pc+=4 : pc=0x145
0x1cd: LOAD  r6 = 0xc8
0x1d3: LDI   r5 = mem[8+r6]
0x1d6: LOAD  r3 = 0x20
0x1dc: ADD   r5 = r5 op r3
0x1df: MOV   r6 = r5
0x1e2: LDI   r3 = mem[8+r6]
0x1e5: XOR   r3 = r3 op r0
0x1e8: OR    r7 = r7 op r3
0x1eb: LOAD  r4 = 0x1
0x1f1: ADD   r6 = r6 op r4
0x1f4: LDI   r3 = mem[8+r6]
0x1f7: XOR   r3 = r3 op r1
0x1fa: OR    r7 = r7 op r3
0x1fd: LOAD  r6 = 0xc8
0x203: LDI   r3 = mem[8+r6]
0x206: LOAD  r4 = 0x2
0x20c: ADD   r3 = r3 op r4
0x20f: STI   mem[8+r6] = r3
0x212: LOAD  r6 = 0xca
0x218: LDI   r3 = mem[8+r6]
0x21b: LOAD  r4 = 0x1
0x221: SUB   r3 = r3 op r4
0x224: STI   mem[8+r6] = r3
0x227: JZ    r3 == 0 ? pc+=4 : pc=0x115
0x22b: TRAILING ff                          
```

## Analysis of the disassembly

**1. Key generation (LCG, `0x000`-`0x03c`)**

```
r0 = 0x1badb002          <- seed initial
boucle 4 fois: r0 = r0*0x19660d + 0x3c6ef35f
             mem[8+16..19] = r0 à chaque tour
```

-> A classic LCG generates 4 values stored in `mem[16..19]`: it is **the XTEA key**.

**2. Table of target constants (`0x03d`-`0x0f1`)**

```
mem[8+32] = 0xa3925570
mem[8+33] = 0xfbe5e337
... (12 valeurs, indices 32 à 43)
```

-> **12 words of target "ciphertext"**, what the result of encrypting the input must match.

**3. Counter initialization (`0x0f1`-`0x115`)**

```
r7 = 0                  <- accumulateur d'erreur
mem[200] = 0            <- index de bloc (block_idx)
mem[202] = 6            <- compteur de blocs (6 blocs de 8 octets = 48 octets)
```

**4. Outer loop: processing one block (`0x115`-`0x136`)**

```
r0 = input[block_idx]       (via mem[8+block_idx])
r1 = input[block_idx+1]
r2 = 0                       <- accumulateur "sum"
mem[201] = 0x20 = 32         <- compteur de rounds
```

**5. Inner loop: 32 XTEA rounds (`0x145`-`0x1c9`)**

```
r2 += 0x9e3779b9                    <- delta XTEA, accumulé dans sum
r3 = (r1 << 4) + key[0]
r4 = r1 + r2
r3 ^= r4
r4 = (r1 >> 5) + key[1]
r3 ^= r4
r0 += r3                             <- 1ère moitié du round XTEA

r3 = (r0 << 4) + key[2]
r4 = r0 + r2
r3 ^= r4
r4 = (r0 >> 5) + key[3]
r3 ^= r4
r1 += r3                             <- 2ème moitié du round XTEA

round_counter -= 1 ; boucle si != 0
```

-> It is **exactly the standard XTEA algorithm**, 32 rounds, with the key `[mem16, mem17, mem18, mem19]`.

**6. Final block comparison (`0x1cd`-`0x20f`)**

```
r3 = mem[8 + 32 + block_idx]     <- constante cible
r3 ^= r0
r7 |= r3                          <- accumule les différences
(idem pour r1 avec block_idx+1)
block_idx += 2                    <- passe au bloc suivant
```

**7. Decrement and looping (`0x212`-end)**

```
mem[202] -= 1
JZ sur ce compteur -> si != 0, reboucle vers 0x115 (bloc suivant)
```

## Conclusion

The disassembly fully confirms it: **XTEA, 32 rounds, 6 blocks of 8 bytes, a key derived from an LCG with a fixed seed `0x1badb002`, compared against a table of 12 target constants**. We now have everything we need to extract the key and table precisely.

So we extract the key and table:

We read the two elements we need directly from the disassembly:

**The key** (generated by the LCG, seed = `0x1badb002`):

We use a small script generated by Claude:

```bash
python3 -c "
seed = 0x1badb002
key = []
for _ in range(4):
    seed = (seed * 0x19660d + 0x3c6ef35f) & 0xffffffff
    key.append(seed)
print([hex(k) for k in key])
"
```

Here is the output:

![The recovered XTEA key](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_67.png)
{: .shadow .rounded-10 }

**The target table** (read directly from the `LOAD`s in the disassembly at `0x03d`-`0x0f1`):

```
const_key = [0xa3925570, 0xfbe5e337, 0x33f99a49, 0x4bd49a16,
             0x05a27a74, 0x42f18c72, 0xcc44e996, 0x99f7a090,
             0xe63532e3, 0xc634bc07, 0xb2e1dfe6, 0xd18b3630]
```

Both match exactly what we had found earlier.

Now we invert XTEA to recover the flag.

The observed algorithm does: `ciphertext = XTEA_encrypt(plaintext_input, key)`. To recover the flag, we just **decrypt** the target table with the same key.

So in the end, to get the flag, we run this final script given by Claude:

```python
import struct

def u32(x):
    return x & 0xffffffff

def xtea_decrypt_block(v0, v1, key, rounds=32):
    delta = 0x9e3779b9
    total_sum = u32(delta * rounds)
    for _ in range(rounds):
        r3 = u32(v0 << 4)
        r3 = u32(r3 + key[2])
        r4 = u32(v0 + total_sum)
        r3 = u32(r3 ^ r4)
        r4 = u32(v0 >> 5)
        r4 = u32(r4 + key[3])
        r3 = u32(r3 ^ r4)
        v1 = u32(v1 - r3)

        r3 = u32(v1 << 4)
        r3 = u32(r3 + key[0])
        r4 = u32(v1 + total_sum)
        r3 = u32(r3 ^ r4)
        r4 = u32(v1 >> 5)
        r4 = u32(r4 + key[1])
        r3 = u32(r3 ^ r4)
        v0 = u32(v0 - r3)

        total_sum = u32(total_sum - delta)
    return v0, v1

# Clé XTEA dérivée du LCG (seed fixe 0x1badb002)
seed = 0x1badb002
key = []
for _ in range(4):
    seed = (seed * 0x19660d + 0x3c6ef35f) & 0xffffffff
    key.append(seed)

# Table cible (ciphertext) extraite du bytecode
const_key = [0xa3925570, 0xfbe5e337, 0x33f99a49, 0x4bd49a16,
             0x05a27a74, 0x42f18c72, 0xcc44e996, 0x99f7a090,
             0xe63532e3, 0xc634bc07, 0xb2e1dfe6, 0xd18b3630]

plain_words = []
for i in range(0, 12, 2):
    p0, p1 = xtea_decrypt_block(const_key[i], const_key[i + 1], key)
    plain_words += [p0, p1]

flag = b''.join(struct.pack('<I', w) for w in plain_words)
print(flag.decode())
```

Here is the output of the command:

![The recovered flag](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_68.png)
{: .shadow .rounded-10 }

### **`EthACTF{v1rtu4l_m4ch1n3s_4ll_th3_w4y_d0wn_t34vm}`**

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
