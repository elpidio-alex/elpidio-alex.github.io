---
title: "ESIG Tech Arena CTF 2026 : All&filles"
description: "Un vérificateur de licence en quatre étapes, résolu en inversant une équation XOR et addition."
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
| **Flag** | `EthACTF{byt3_by_byt3_r3v3rs1ng_2026}` |
| **Résolu par** | **5KY11D01** |

---

On me donne un fichier `files_2.zip` avec un `CHALLENGE.md` et un binaire `license_checker`. Je commence toujours pareil, par identifier ce que j'ai entre les mains :

```bash
file license_checker
```

Voici la sortie de cette commande :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_69.png)
{: .shadow .rounded-10 }

Résultat : `ELF 64-bit LSB pie executable, x86-64 ... stripped`. "Stripped" ça veut dire que les symboles ont été retirés du binaire; pas de noms de fonctions, pas de noms de variables. Ça va compliquer un peu la lecture du désassemblage, mais rien d'insurmontable.

Je rends le binaire exécutable et je regarde toutes les chaînes de caractères lisibles qu'il contient, sans filtre, juste pour voir ce qu'il y a dedans parfois on tombe directement sur le flag en clair, ou sur des indices utiles :

```bash
chmod +x license_checker
strings -n 4 license_checker
```

On obtient ceci :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_70.png)
{: .shadow .rounded-10 }

Ça sort une bonne centaine de lignes : plein de noms de fonctions de la libc (`fgets`, `strncmp`, `__libc_start_main`, etc.), des trucs liés au linker... Rien d'exploitable directement. Mais en parcourant la liste, je remarque que plusieurs lignes reviennent avec le mot "Stage" : `Stage 1 OK: length accepted`, `Stage 2 OK: format accepted`, et ainsi de suite, jusqu'à `LICENSE VALID`. Pas de flag en clair cette fois, mais une info précieuse : la validation se fait en **4 étapes successives**.

Je refais passer `strings` avec un `grep` pour isoler proprement ces lignes-là et virer le bruit :

```bash
strings -n 4 license_checker | grep -iE "stage|fail|valid|licen|length|enter"
```

Voici le résultat :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_71.png)
{: .shadow .rounded-10 }

Ça confirme : 4 stages, plus un message final `LICENSE VALID`. Je sais maintenant qu'il va falloir comprendre et satisfaire ces 4 étapes une par une dans le désassemblage.

## Plongée dans le désassemblage

On va utiliser **`objdump`** **pour le désassemblage**:

```bash
objdump -d -M intel license_checker > disasm.txt
objdump -s -j .rodata license_checker
```

La première commande balance tout le désassemblage dans un fichier que je vais éplucher tranquillement. La deuxième me montre le contenu brut de la section `.rodata` c'est souvent là que se cachent les constantes utilisées dans les comparaisons (tables, clés, checksums attendus), donc autant vérifier tout de suite ce qu'il y a dedans.

Comme le binaire est stripped, je n'ai pas de symbole `main` clairement identifié. Il faut que je repère moi-même, dans le fichier `disasm.txt`, la fonction qui appelle `strlen`, `strncmp`, et compagnie, pour suivre le fil logique du programme.

Voici la sortie des 2 commandes :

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

### Décortiquer stage par stage

Je retourne dans `disasm.txt` et je repère 4 fonctions distinctes (le binaire garde en fait les symboles PLT, donc je vois clairement les appels). Je les prends une par une.

**Stage 1** : à l'adresse `0x4011f6` :

```nasm
4011f6: endbr64401202: mov    QWORD PTR [rbp-0x8],rdi40120d: call   4010d0 <strlen@plt>401212: cmp    eax,0x24401215: sete   al
```

`strlen(input)` puis comparaison à `0x24` (36 en décimal). La licence doit faire exactement **36 caractères**.

**Stage 2** : à l'adresse `0x40121d` :

```nasm
401231: mov    edx,0x8401236: lea    rcx,[rip+0xe28]        # 402065401243: call   4010b0 <strncmp@plt>401248: test   eax,eax40124a: je     401253
```

`strncmp(input, [0x402065], 8)`. En allant voir `0x402065` dans le dump `.rodata`, je tombe pile sur `EthACTF{`. Ensuite, un peu plus bas :

```nasm
401253: mov    rax,QWORD PTR [rbp-0x8]401257: add    rax,0x2340125b: movzx  eax,BYTE PTR [rax]40125e: cmp    al,0x7d
```

`input[0x23]` (indice 35, le 36e caractère) comparé à `0x7d` c'est le code ASCII de `}`. Donc le format attendu est bien un préfixe `EthACTF{` et un suffixe `}` en dernière position, cohérent avec la longueur de 36 trouvée au stage 1.

**Stage 3** à l'adresse `0x401270` :

```nasm
40128c: mov    eax,DWORD PTR [rbp-0x8]401296: add    rax,rdx401299: movzx  eax,BYTE PTR [rax]40129f: add    DWORD PTR [rbp-0x4],eax     ; accumulateur += input[i]4012a2: add    DWORD PTR [rbp-0x8],0x1     ; i++4012a6: cmp    DWORD PTR [rbp-0x8],0x234012aa: jle    40128c                      ; boucle tant que i <= 0x23
```

C'est une boucle simple qui somme tous les octets de l'input (de l'indice 0 à 35 inclus). Juste après :

```nasm
4012ac: mov    eax,DWORD PTR [rbp-0x4]4012af: movzx  edx,al4012b2: mov    eax,0xffffff954012b7: movzx  eax,al4012ba: cmp    edx,eax
```

Le compilateur charge `0xffffff95` mais ne garde que le octet bas (`movzx eax,al`), donc en réalité la comparaison se fait contre `0x95`. La somme de tous les octets, modulo 256, doit valoir **0x95** (149).

**Stage 4** : à l'adresse `0x4012c4`, la partie la plus intéressante :

```nasm
4012ef: movsxd rax,ecx4012f2: imul   rax,rax,0x2aaaaaab4012f9: shr    rax,0x204012fd: mov    rdx,rax401300: mov    eax,ecx401302: sar    eax,0x1f401305: sub    edx,eax401307: mov    eax,edx401309: add    eax,eax          ; edx*240130b: add    eax,edx          ; edx*2 + edx = edx*340130d: add    eax,eax          ; (edx*3)*2 = edx*6  <- deuxième "add eax,eax" !40130f: sub    ecx,eax          ; k = i - edx*6
```

Je manque de le rater au premier passage : je compte machinalement les instructions `add eax,eax` en pensant qu'il n'y en a qu'une, ce qui donnerait `edx*3` et un modulo 3. Mais en relisant ligne par ligne, il y en a bien **deux** consécutives (`40130d` en plus de `401309`), donc le résultat final est `edx*6`, pas `edx*3`. C'est `0x2aaaaaab` combiné à ce double doublement qui trahit une division magique par 6, un classique remplacement compilateur d'une division par une constante. Donc `k = i % 6`, pas `i % 3` comme je l'avais cru en premier lieu.

La suite du stage 4 confirme, avec la clé et la table :

```nasm
401316: lea    rdx,[rip+0xd03]        # 402020   <- table clé40131d: movzx  eax,BYTE PTR [rax+rdx*1]   ; eax = clé[k]401321: xor    al,BYTE PTR [rbp-0x5]      ; clé[k] ^ input[i]401324: mov    BYTE PTR [rbp-0x6],al40132a: add    BYTE PTR [rbp-0x6],al      ; (en fait += i, cf plus haut mov eax,[rbp-0x4])401332: lea    rdx,[rip+0xd07]        # 402040   <- table cible401339: movzx  eax,BYTE PTR [rax+rdx*1]40133d: cmp    BYTE PTR [rbp-0x6],al
```

Donc pour chaque `i` de 0 à 35 : `(clé[i%6] XOR input[i]) + i (mod 256)` doit égaler `target[i]`, où `clé` est en `0x402020` et `target` en `0x402040`.

### Extraire les bonnes constantes

Je retourne chercher précisément les octets aux deux adresses identifiées :

```bash
objdump -s -j .rodata license_checker
```

```
402020: 4b1a7e33 995c0000 ...
402040: 0e6f1875 de0d1368 2453f77a 2085157b
402050: 0b36513c 3556c041 9081271d 13583247
402060: 6e22d144
```

- **Clé** (6 premiers octets utilisables, cohérent avec le modulo 6) : `4b 1a 7e 33 99 5c`
- **Table cible** (36 octets) : `0e6f1875de0d13682453f77a2085157b0b36513c3556c0419081271d135832476e22d144`

### Résoudre l'équation à l'envers

XOR et addition étant des opérations réversibles, pas besoin de bruteforcer quoi que ce soit je résous directement l'équation à l'envers en Python :

```python
key6 = bytes.fromhex("4b1a7e33995c")
target = bytes.fromhex("0e6f1875de0d13682453f77a2085157b0b36513c3556c0419081271d135832476e22d144")

recovered = bytearray(36)
for i in range(36):
    val = (target[i] - i) % 256
    recovered[i] = key6[i % 6] ^ val

print(recovered.decode())
```

Le résultat s'affiche, et C'est le flag.
C'était dur 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-all-filles/image_72.png)
{: .shadow .rounded-10 }

### **`EthACTF{byt3_by_byt3_r3v3rs1ng_2026}`**

> **Yonde itadaki arigatōgozaimasu.** 
>

---

*Challenge résolu par **5KY11D01***
