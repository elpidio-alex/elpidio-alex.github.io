---
title: "ESIG Tech Arena CTF 2026 : Nested Dolls"
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, reverse]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | ESIG Tech Arena CTF 2026 |
| **Catégorie** | Reverse |
| **Équipe** | Chibrax2000 |
| **Flag** | `EthACTF{v1rtu4l_m4ch1n3s_4ll_th3_w4y_d0wn_t34vm}` |
| **Résolu par** | **5KY11D01** |

---

Ce challenge nous donne une archive nommée **`Reverse_vi.zip`** avec la description suivante : 

Only "true blue teamers " can pass here, trust me 

Le binaire ne contient pas de comparaison
de chaîne. Il ne contient pas non plus l'algorithme qui valide votre flag.
Il contient le programme qui exécute l'algorithme qui valide votre flag.

`./crackme <flag>` -> `Correct!`

On y va 

Donc, pour commencer, on va extraire le contenue de l'archive avec la commande **`unzip`** ;  et voici la sortie :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_62.png)
{: .shadow .rounded-10 }

On remarque qu'il y a un fichier **`crackme`** à l'intérieur d'un dossier **`Reverse`** ; on se dirige dans ce dossier puis on fait un file sur le fichier **`crackme`** , et on le prépare avec **`chmod`** et **`readelf`**

Donc on aura à saisir 4 commande dans cet ordre :

```bash
cd Reverse
file crackme
chmod +x crackme 
readelf -S crackme
```

Voici la sortie des quatre(4) commandes : 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_63.png)
{: .shadow .rounded-10 }

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_64.png)
{: .shadow .rounded-10 }

`chmod +x` donne les droits d'exécution nécessaires pour pouvoir lancer le binaire plus tard, `file` identifie le type de fichier (ici un ELF 64 bits stripped, ce qui confirme qu'il faudra du reverse engineering sans symboles), et `readelf -S` liste les sections du binaire (`.text`, `.data`, `.rodata`, etc.) avec leurs adresses et tailles 

### <u>**Résultat**</u> : On voit un ELF x86-64 stripped, avec une petite section `.text` et une section `.data` à `0x4000` de taille `0x24c`.

Maintenant, nous allons désassembler la fonction main avec **`objdump`** , on va donc utiliser la commande suivante :

```bash
objdump -d -M intel crackme --start-address=0x1180 --stop-address=0x1440 > main.txt
cat main.txt
```

Voici la sortie de cette commande : 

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

On passe à l'analyse :

On y repère :

- `strlen(argv[1]) == 0x30` -> flag de 48 caractères obligatoire  aux lignes`11b3 - 11bf`

```
11b3: mov rdi,rbx
11b6: call 1110 <strlen@plt>
11bb: cmp rax,0x30
11bf: jne 12d2 ...
```

- Anti-debug : lecture de `/proc/self/status`, parsing du `TracerPid`, XOR avec `0xdeadc0de` aux lignes `1206 - 1288` :

```
1206: call 1160 <fopen@plt>          (ouvre le fichier, ici /proc/self/status)
1249-1254: cmp/jne ...                (recherche la ligne "TracerPid:")
1267: call 1140 <strtol@plt>          (parse la valeur numérique)
1288: xor eax,0xdeadc0de              (XOR avec la constante)
```

- Un `malloc(0x22c)`, puis copie de `0x45` qwords (`0x228` octets) depuis `.data+0x20` (adresse `0x4020`), avec une boucle de déchiffrement LCG octet par octet aux lignes `11d5 - 12a9` :

```
11d5: mov edi,0x22c
11da: call 1150 <malloc@plt>
11df: lea rsi,[rip+0x2e3a]        # 4020
11e6: mov ecx,0x45
11f1: rep movs QWORD PTR [rdi],QWORD PTR [rsi]   (copie du blob chiffré)
1288-12a9: boucle LCG (imul/add/shr/xor) qui déchiffre octet par octet
```

- Appel à une fonction à `0x1440` (l'interpréteur VM) sur ce buffer déchiffré + votre input aux lignes `12ab - 12b8` :

```
12ab: mov rsi,r12          (input original)
12ae: mov rdi,rbp          (buffer déchiffré)
12b1: call 1440 ...        (appel de la VM)
12b6: test eax,eax
12b8: je 132f              (si résultat == 0 -> "Correct!")
```

On a vu que le binaire ne contient **pas directement** l'algorithme de validation en code x86 lisible; il contient juste un petit interpréteur générique (la VM à `0x1440`) qui exécute un **programme** (le bytecode). Ce programme n'est pas non plus stocké en clair : il est chiffré dans `.data`, et n'est déchiffré qu'au moment de l'exécution (lignes `1288`-`12a9`, la boucle LCG qui XOR chaque octet).

Donc pour comprendre la vraie logique de vérification du flag, il faut d'abord récupérer **exactement les mêmes octets bruts** que ceux que le programme copie et déchiffre lui-même (le `rep movs QWORD` de `0x11f1`, qui copie `0x22c` octets depuis l'adresse `0x4020` de `.data`). 

On va donc extraire le blob chiffré avec un script python donné par **`claude` :**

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

On a comme résultat 556 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_65.png)
{: .shadow .rounded-10 }

C'est la taille exacte du blob chiffré à extraire, et elle vient directement de deux indices dans le désassemblage de `main` :

- `1290`. `mov edi,0x22c` -> le `malloc` alloue **556 octets** (`0x22c = 2*256 + 12 = 556`).
- `11e6`: `mov ecx,0x45` avec `rep movs QWORD` -> ça copie **0x45 = 69 qwords**, soit `69 × 8 = 552` octets.

Maintenant, on va déchiffrer ce blob de 556 octets qu'on vient d'extraire; 

On reproduit en Python exactement la boucle LCG vue dans le désassemblage (lignes `1288`-`12a9`) :

- Seed initial = `TracerPid XOR 0xdeadc0de`. Comme on n'a pas de débogueur attaché, `TracerPid = 0`, donc seed = `0xdeadc0de`.
- Pour chaque octet : `seed = seed * 0x41c64e6d + 0x3039` (mod 2³²), puis on XOR l'octet avec `(seed >> 16) & 0xFF`.

Pour ce faire, on va exécuter 2 scripts python, **`[extract.py](http://extract.py)`** et **`[decrypt.py](http://decrypt.py)`** donné par claude:

### Script 1 : extraction du blob chiffré (556 octets)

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

### Script 2 : déchiffrement (LCG, seed = TracerPid XOR 0xdeadc0de)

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

Voici la sortie des scripts : 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_66.png)
{: .shadow .rounded-10 }

### Analyse

- **`extract.py`** a bien sorti **556 octets** (`0x22c`) depuis `.data`, correspondant exactement à la taille du `malloc(0x22c)` vu dans `main`.
- **`decrypt.py`** a produit un bytecode déchiffré de **556 octets**, commençant par `10 00 02 b0 ad 1b 10 06 10 00 00 00 10 05 04 00...`.

### Ce qu'on peut déjà lire dans ce bytecode

Rien qu'en regardant les premiers octets, on reconnaît la structure qu'on avait devinée :

- `10 00 02b0ad1b` -> opcode `0x10` (LOAD immédiat) sur le registre `0`, avec la valeur `0x1badb002` c'est exactement le **seed du LCG interne** repéré précédemment.
- `10 06 10000000` -> LOAD registre `6` = `0x10` (16).
- `10 05 04000000` -> LOAD registre `5` = `4`.

Ces valeurs cohérentes confirment que **le déchiffrement est correct** : si le `TracerPid` ou le LCG avait été mal reproduit, on aurait obtenu du bruit illisible plutôt que des opcodes valides suivis d'immédiats "ronds" comme `0x1badb002` ou `4`.

On voit aussi apparaître plus loin dans le flux des motifs répétitifs (`31 06 03`, `10 06 c8000000`, `10 06 ca000000`...) qui correspondent à des boucles avec compteurs cohérent avec l'algorithme XTEA qu'on avait fini par identifier (boucle de 32 rounds, puis boucle externe sur 6 blocs).

### Conclusion

Le bytecode est correctement extrait et déchiffré. On a maintenant la matière première brute pour désassembler proprement ce flux d'octets en instructions lisibles, en s'appuyant sur la jump table de la VM (`0x1440`/`0x2004`) pour connaître la signification exacte de chaque opcode (`0x10`, `0x11`, `0x20`...`0x50`, `0xFF`).

On va maintenant désassembler l'interpréteur VM avec **`objdump`** 

on entre la commande suivante : 

```bash
objdump -d -M intel crackme --start-address=0x1440 --stop-address=0x1678 > vm.txt
cat vm.txt
```

Voici la sortie de cette commande : 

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

## Contexte de la VM

- `reg[0..127]` : 128 registres 32 bits, stockés sur la pile (`rsp+0` à `rsp+0x1FF`).
- Au démarrage, `reg[8]` à `reg[19]` (12 registres) contiennent directement les **12 dwords du flag** (48 octets d'input copiés là).
- `pc` = position courante dans le bytecode. À chaque instruction : `X = byte[pc+1]` et `Y = byte[pc+2]` (les deux octets qui suivent l'opcode).

## Table des opcodes, avec explication de chacun

| Opcode | Nom | Ce que ça fait | Explication |
| --- | --- | --- | --- |
| `0x10` | LOAD | `reg[X] = imm32` | Charge une valeur fixe sur 4 octets (lue à `pc+2..pc+6`) dans le registre `X`. Sert à initialiser des constantes (clé, compteurs...). |
| `0x11` | MOV | `reg[X] = reg[Y]` | Copie simple d'un registre vers un autre. |
| `0x20` | ADD | `reg[X] += reg[Y]` | Addition classique entre deux registres. |
| `0x21` | SUB | `reg[X] -= reg[Y]` | Soustraction classique. |
| `0x22` | XOR | `reg[X] ^= reg[Y]` | OU exclusif bit à bit typique des algos de chiffrement. |
| `0x23` | AND | `reg[X] &= reg[Y]` | ET bit à bit. |
| `0x24` | SHL | `reg[X] <<= Y` | Décalage à gauche. **Piège :** ici `Y` est utilisé tel quel comme nombre de bits à décaler (valeur immédiate), pas comme un index vers un autre registre. |
| `0x25` | SHR | `reg[X] >>= Y` | Décalage à droite, même remarque : `Y` est une constante immédiate. |
| `0x27` | MUL | `reg[X] *= reg[Y]` | Multiplication entre deux registres. |
| `0x30` | LDI (load indirect) | `reg[X] = reg[8 + (reg[Y] & 0xFF)]` | Ici `Y` n'est pas l'index direct : on va lire **la valeur contenue dans `reg[Y]`**, on prend son octet bas, et on s'en sert comme index (décalé de +8) pour aller chercher un autre registre. C'est un accès mémoire "par pointeur". |
| `0x31` | STI (store indirect) | `reg[8 + (reg[X] & 0xFF)] = reg[Y]` | Symétrique du précédent : on écrit `reg[Y]` à l'adresse pointée par `reg[X]` (encore un déréférencement). |
| `0x40` | JMP | `pc = word16(pc+1)` | Saut inconditionnel : le nouveau `pc` est lu directement sur 2 octets juste après l'opcode. |
| `0x41` | JZ | si `reg[X] == 0` -> `pc += 4` (on continue juste après), sinon -> `pc = word16(pc+2)` (on saute) | Saut conditionnel, utilisé pour les boucles (tant que le compteur `reg[X]` n'est pas à 0, on reboucle). |
| `0x50` | OR | `reg[X] |= reg[Y]` | OU logique bit à bit utilisé ici comme accumulateur d'erreur (si tout reste à 0 à la fin, le flag est bon). |
| `0xFF` | HALT | Arrête l'exécution et renvoie `reg[7]` | La valeur de `reg[7]` à ce moment-là est le résultat final : `0` = flag correct, autre chose = flag incorrect. |

## Les deux pièges à retenir

1. **SHL/SHR utilisent une valeur immédiate**, pas un registre contrairement à tous les autres opcodes à deux opérandes (ADD, SUB, XOR, AND, OR, MUL) qui eux font bien `reg[X] op= reg[Y]`.
2. **LDI/STI font un double niveau de lecture** (indirection) : on ne lit pas directement `reg[X]` ou `reg[Y]`, mais on utilise leur contenu comme un index vers un troisième registre. C'est ce mécanisme qui permet à la VM de manipuler dynamiquement le tableau de 128 registres comme une petite mémoire adressable.

Avec ces 15 règles, on a de quoi désassembler entièrement le bytecode déchiffré et reconstruire l'algorithme.

Maintenant on va désassembler `bytecode_dec.bin` avec ces règles précises
Claude va nous donner le script python qui va nous permettre de le faire 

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

Voici le résultat du désassemblage : 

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

## Analyse du désassemblage

**1. Génération de la clé (LCG, `0x000`-`0x03c`)**

```
r0 = 0x1badb002          <- seed initial
boucle 4 fois: r0 = r0*0x19660d + 0x3c6ef35f
             mem[8+16..19] = r0 à chaque tour
```

-> Un LCG classique génère 4 valeurs stockées dans `mem[16..19]` : c'est **la clé XTEA**.

**2. Table de constantes cibles (`0x03d`-`0x0f1`)**

```
mem[8+32] = 0xa3925570
mem[8+33] = 0xfbe5e337
... (12 valeurs, indices 32 à 43)
```

-> **12 mots de "ciphertext" cible**, ce à quoi le résultat du chiffrement de l'input doit correspondre.

**3. Initialisation des compteurs (`0x0f1`-`0x115`)**

```
r7 = 0                  <- accumulateur d'erreur
mem[200] = 0            <- index de bloc (block_idx)
mem[202] = 6            <- compteur de blocs (6 blocs de 8 octets = 48 octets)
```

**4. Boucle externe : traitement d'un bloc (`0x115`-`0x136`)**

```
r0 = input[block_idx]       (via mem[8+block_idx])
r1 = input[block_idx+1]
r2 = 0                       <- accumulateur "sum"
mem[201] = 0x20 = 32         <- compteur de rounds
```

**5. Boucle interne : 32 rounds XTEA (`0x145`-`0x1c9`)**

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

-> C'est **exactement l'algorithme XTEA standard**, 32 rounds, avec la clé `[mem16, mem17, mem18, mem19]`.

**6. Comparaison finale du bloc (`0x1cd`-`0x20f`)**

```
r3 = mem[8 + 32 + block_idx]     <- constante cible
r3 ^= r0
r7 |= r3                          <- accumule les différences
(idem pour r1 avec block_idx+1)
block_idx += 2                    <- passe au bloc suivant
```

**7. Décrément et bouclage (`0x212`-fin)**

```
mem[202] -= 1
JZ sur ce compteur -> si != 0, reboucle vers 0x115 (bloc suivant)
```

## Conclusion

Le désassemblage confirme intégralement : **XTEA, 32 rounds, 6 blocs de 8 octets, clé dérivée d'un LCG à seed fixe `0x1badb002`, comparé à une table de 12 constantes cibles**. On a maintenant tout ce qu'il faut pour extraire précisément clé + table.

On va donc extraire clé + table : 

On lit directement du désassemblage les deux éléments dont on a besoin :

**La clé** (générée par le LCG, seed = `0x1badb002`) :

On va utiliser un petit script généré par claude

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

Voici la sortie :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_67.png)
{: .shadow .rounded-10 }

**La table cible** (lue directement des `LOAD` du désassemblage à `0x03d`-`0x0f1`) :

```
const_key = [0xa3925570, 0xfbe5e337, 0x33f99a49, 0x4bd49a16,
             0x05a27a74, 0x42f18c72, 0xcc44e996, 0x99f7a090,
             0xe63532e3, 0xc634bc07, 0xb2e1dfe6, 0xd18b3630]
```

Les deux correspondent exactement à ce qu'on avait trouvé précédemment. 

Maintenant, on va inverser XTEA pour retrouver le flag

L'algorithme observé fait : `ciphertext = XTEA_encrypt(plaintext_input, key)`. Pour retrouver le flag, il suffit de **déchiffrer** la table cible avec la même clé.

Donc au final, pour avoir le flag, on va exécuter ce script final donné par claude 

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

Voici la sortie de la commande : 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-nested-dolls/image_68.png)
{: .shadow .rounded-10 }

### **`EthACTF{v1rtu4l_m4ch1n3s_4ll_th3_w4y_d0wn_t34vm}`**

> **Yonde itadaki arigatōgozaimasu.** 
>

---

*Challenge résolu par **5KY11D01***
