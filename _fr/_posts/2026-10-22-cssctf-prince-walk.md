---
title: "CSSCTF 2026 : prince_walk (Reverse)"
description: "Une VM à état dépendant réimplémentée pour déchiffrer le message caché."
date: 2026-10-22 11:00:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, reverse, vm, memory-editing]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Catégorie** | Reverse / Édition mémoire + VM |
| **Difficulté** | Moyen-Difficile |
| **Fichiers** | `prince_walk` (ELF x86-64 PIE, strippé) |
| **Flag** | non conservé (affiché dans le jeu) |
| **Résolu par** | **5KY11D01** |

---

![prince_walk : aperçu](/assets/img/posts/cssctf/cssctf-prince-walk-01-brief.svg){: .shadow .rounded-10 }


## Vue d'ensemble

`prince_walk` est un binaire ELF 64 bits (PIE, strippé) : un bac à sable terminal conçu pour s'entraîner à l'édition mémoire avec PINCE. Le joueur se déplace sur une carte infinie et déterministe ; la destination `(999999, 999999)` est bien trop loin pour être atteinte à pied (environ deux millions de pas).

Deux voies mènent au message caché : la voie dynamique, qui modifie en mémoire les deux entiers de position pour se téléporter à la destination, et la voie statique (utilisée ici), qui réimplémente hors du binaire la machine virtuelle de déchiffrement. Le message n'apparaît que lorsque la position vaut exactement la destination.

## Analyse technique

### 1. Reconnaissance

```bash
$ file prince_walk
prince_walk: ELF 64-bit LSB pie executable, x86-64, version 1 (SYSV), dynamically linked,
interpreter /lib64/ld-linux-x86-64.so.2, BuildID[sha1]=487a4b68f7e696ad704e6841ce64bfc8d325bfe9,
for GNU/Linux 3.2.0, stripped
```

- **PIE** : les adresses sont relatives. Ghidra charge l'image à `0x100000`, donc `0x00104a80` dans Ghidra correspond à l'adresse virtuelle `0x4a80`.
- **Stripped** : pas de symboles, d'où les `FUN_xxxxxxxx` et `DAT_xxxxxxxx`.
- **Dynamique** : on voit dans les imports `prctl`, `sigaction`, `tcsetattr`, `poll`, `ioctl`. C'est un programme **terminal interactif** (mode brut, lecture touche par touche).

Le `main` (`FUN_00101b4e`) affiche sans `--help` : *« A terminal sandbox for PINCE Int32 memory-editing practice »*. Le binaire est donc un **bac à sable conçu pour s'entraîner avec PINCE** (l'équivalent Linux de Cheat Engine). Ce n'est pas un crackme classique.

### 2. Analyse du jeu

| Fonction | Rôle |
|---|---|
| `FUN_00101b4e` | `main` : boucle de jeu |
| `FUN_001014c3` | rendu de l'écran (ANSI) |
| `FUN_001021a2` | génération procédurale du terrain |
| `FUN_00102144` | hash 64 bits (style splitmix) |
| `FUN_001022d0` | case franchissable ? (faux si `T`) |
| `FUN_001022ff` | addition avec saturation Int32 |
| `FUN_0010234e` | WASD vers un delta (dx, dy) |
| `FUN_001029ca` | événements selon les coordonnées |
| `FUN_00102a86` | messages humoristiques selon le nombre de pas |
| `FUN_00102c52` | **VM de déchiffrement du message caché** |
| `FUN_001025b1` | init du terminal et des signaux |

**Le terrain** : pour une case hors de la zone de départ, `FUN_001021a2` calcule

```
h = hash(x + 0x9e3779b97f4a7c15) ^ hash(y + 0xd1b54a32d192ed03)
caractère = "......,,TT~#"[h % 12]
```

Le monde est donc **déterministe et infini** : pas de carte stockée, tout est recalculé. La case `(999999, 999999)` est forcée à `*` (destination).

**Les données clés** : la position du joueur est dans deux **Int32 globaux** :

```
DAT_00117010 = X
DAT_00117014 = Y
```

C'est la cible idéale pour PINCE : on scanne la valeur, on la modifie, on se téléporte.

### 3. Anti-triche (ou plutôt « détection de triche »)

Dans la boucle principale, le programme mémorise la dernière position connue (`local_7c`, `local_78`). Si `DAT_00117010/14` diffère de ces valeurs **sans qu'on ait appuyé sur une touche de déplacement**, alors :

```c
local_89 = 1;                                   // « le joueur a triché »
local_48 = "Reality appears to have shifted.";  // message affiché 4 s
```

Conséquence à la destination (`FUN_001029ca`, case 999999,999999) :

```c
if (triché == 1 || pas < 0x1e847c)   // 0x1e847c = 1 999 996
    return "THE END OF THE WORLD";
else
    return "YOU... ACTUALLY... WALKED HERE?";
```

Le deuxième message n'est obtenu qu'à **pied sans triche** (≈ 2 millions de touches). Pour un humain, c'est infaisable.

Autres détails :

- `prctl(0x59616d61, -1, ...)` = `PR_SET_PTRACER` avec `PTRACER_ANY`. Le programme **autorise volontairement** n'importe quel processus à s'y attacher, malgré Yama. Si l'appel échoue : *« Attach opt-in unavailable; OS debugger rules apply. »*
- Les déplacements sont saturés en Int32 (`FUN_001022ff`).
- Le compteur de pas déclenche des messages à 10, 50, 100, 500 et 1000 (*« Please stop. »*). À 100 pas, un succès est débloqué (*« Reject Debugger, Embrace Walking »*).

### 4. La partie cachée : `FUN_00102c52`

C'est le cœur du challenge. Cette fonction n'agit que si la position vaut exactement `(999999, 999999)`. Elle reconstruit un texte **octet par octet** grâce à une petite machine virtuelle.

#### 4.1 Initialisation

```c
for i in 0..15:
    reg[i] = mix( ((i+1) * 0x9E3779B9) ^ rotl(999999, i+1) ^ 999999 )
s = mix( (rotl(999999, 0x13) + 999999) ^ 0xA4093822 )
```

Avec `mix` = hash 32 bits (`lowbias32`) :

```c
x = (x ^ x>>16) * 0x7feb352d
x = (x ^ x>>15) * 0x846ca68b     // -0x7b935975 en signé
x =  x ^ x>>16
```

Ici, **999999 est le seul état de départ qui marche**. Changer la graine casse tout ce qui suit.

#### 4.2 Boucle : 8320 instructions (`0x2080`)

À chaque itération `a` :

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

La table en `.rodata` est **chiffrée** : on déchiffre chaque entrée avec un hash qui dépend de l'état `s`, lequel évolue à chaque tour. C'est une **VM à état dépendant** : on ne peut pas décoder la table d'un bloc, il faut l'exécuter dans l'ordre.

#### 4.3 Jeu d'instructions

| Opcode | Effet |
|---|---|
| `0x12` | `reg[d] = mix(u4 + A + B)` |
| `0x31` | `reg[d] = (u4 \| 1) * ((u4 + B) ^ A)` |
| `0x48` | `reg[d] = rotl(B + u4, u7) ^ A` |
| `0x71` | `reg[d] = A - rotl(B ^ u4, u7)` |
| `0x83` | **écrit un octet** dans la sortie (voir ci-dessous) |
| `0x8b` | `reg[d] = A + rotl(B, u7) + u4` |
| `0xb3` | `reg[d] = (A & u4) \| (~u4 & B)` |
| `0xff` | `reg[d] = rotl(A ^ u4, (B ^ u7) & 31)` |
| autre | **échec immédiat** (la fonction renvoie faux) |

Le dernier cas est important : avec une mauvaise graine, les opcodes déchiffrés sont quasiment tous invalides et la VM plante dès les premières itérations.

L'opcode **`0x83`** est le seul qui produit de la sortie :

```c
pos = u4 >> 25;                         // 0..127
if (pos > 127 || deja_ecrit[pos]) FAIL
b   = (u4 & 0xFF) ^ (A & 0xFF) ^ (rotl(B, u7) & 0xFF)
out[pos] = b;  deja_ecrit[pos] = 1;  compteur++
reg[d] ^= (pos + b) * 0x45d9f3b
```

Chaque case de `out[0..127]` doit être écrite **une seule fois** : à la fin, le compteur doit valoir exactement **128**.

#### 4.4 Fin de la boucle : on vérifie que le texte est valide

Après chaque instruction, l'état est mis à jour :

```c
s = a * 0x3C6EF372 + u4 + rotl(reg[d] ^ reg[r6] ^ s ^ u3, 9)
```

À la fin, le format attendu de `out` est :

```
out[0]            = n          (longueur, 1..123)
out[1 .. n]       = texte ASCII imprimable (ou \n)
out[n+1 .. n+4]   = FNV-1a 32 bits du texte, little-endian
```

Le checksum FNV-1a (`0x811c9dc5`, multiplicateur `0x01000193`) garantit que le texte est **exactement** celui voulu. Si tout est bon, le texte est copié et affiché dans le cadre de message du jeu.

### 5. Deux manières de résoudre

#### Voie A : dynamique (l'esprit du challenge)

1. Lancer `./prince_walk` dans un vrai terminal.
2. Attacher **PINCE** au processus (le `prctl` facilite l'attache).
3. Scanner la valeur Int32 de `X` affichée à l'écran (puis `Y`), bouger d'un pas, rescanner jusqu'à isoler `DAT_00117010/14`.
4. Écrire `999999` dans les deux.
5. Le jeu affiche *« Reality appears to have shifted. »*, on est à la destination, et on déclenche l'événement (réponses `1`/`2` si l'événement en propose). Le message est déchiffré par `FUN_00102c52`.

#### Voie B : statique (celle utilisée ici)

Pas besoin de lancer le jeu : on reproduit la VM hors du programme.

1. Dans Ghidra, repérer la table `DAT_00104a80` (0x2080 entrées de 8 octets, soit 66 560 octets).
2. Convertir l'adresse virtuelle `0x4a80` en offset fichier (via les `PT_LOAD`).
3. Lire les 16 640 `uint32` et exécuter la VM avec l'état initial `999999`.
4. Vérifier le format et le checksum : si c'est bon, le message est le bon.

### 6. Script de résolution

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

### 7. Résultat

```
$ python3 decode.py prince_walk
[i] table à l'offset fichier 0x...
[+] Message déchiffré :

le message final (non conservé)
```

Le checksum FNV-1a valide prouve que le déchiffrement est exact : un seul bit faux dans la VM aurait fait échouer la vérification.

---

## La logique du challenge

Le cœur du challenge est une machine virtuelle à état dépendant, cachée dans une table chiffrée de la section `.rodata`. Chaque instruction est déchiffrée avec un hash qui dépend de l'état courant, lequel évolue à chaque tour : impossible de décoder la table d'un bloc, il faut l'exécuter dans l'ordre, à partir de la bonne graine (999999).

Le chemin jusqu'au message : reconnaître le bac à sable et sa détection de triche, localiser la table dans `.rodata` (en convertissant l'adresse Ghidra en offset fichier via les `PT_LOAD`), réimplémenter l'interpréteur et ses opcodes, l'exécuter avec l'état initial 999999, puis valider le résultat par son format et son checksum FNV-1a.

## Comment corriger la faille

Ce binaire est volontairement conçu pour être contourné (il autorise même l'attache d'un débogueur via `PR_SET_PTRACER`), donc il n'y a pas de faille à corriger au sens strict. S'il s'agissait de protéger un vrai secret, les leçons sont claires : ne jamais faire confiance à une position ou à un état stockés côté client, ne pas se reposer sur une simple détection de triche qui se contente de changer un message, et savoir qu'une table en `.rodata` et une VM maison peuvent toujours être réimplémentées statiquement.

## Résumé par phases

1. **Recon** : identifier l'ELF PIE strippé et le bac à sable PINCE.
2. **Reverse** : analyser la boucle de jeu, la détection de triche et la fonction cachée `FUN_00102c52`.
3. **Localisation** : trouver la table chiffrée en `.rodata`, convertir l'adresse via les `PT_LOAD`.
4. **Modélisation** : réimplémenter la VM à état dépendant et ses opcodes.
5. **Exécution** : lancer avec l'état 999999, valider par le format et le checksum FNV-1a.


![prince_walk : exécution](/assets/img/posts/cssctf/cssctf-prince-walk-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
