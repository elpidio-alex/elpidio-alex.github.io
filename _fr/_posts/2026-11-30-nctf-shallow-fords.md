---
title: "NCTF 2026 : Shallow Fords (Diffie-Hellman à ordre lisse, Pohlig-Hellman)"
description: "Un Diffie-Hellman dont l'ordre se factorise trop bien : Pohlig-Hellman retrouve le secret."
date: 2026-11-30 13:00:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Crypto (medium, 200 pts) |
| **Flag** | `NCTF{the_deep_river_was_forded_by_shallow_crossings}` |
| **Résolu par** | **5KY11D01** |

---

![Shallow Fords : aperçu](/assets/img/posts/nctf/nctf-shallow-fords-01-brief.svg){: .shadow .rounded-10 }


### Write-up de Shallow Fords

Le thème est une rivière et un griot dont le secret « voyage dans le courant profond » et « ne peut pas être traversé ». Derrière l'histoire se cache du **Diffie-Hellman**. On reçoit `pubkey.txt` (les nombres `p`, `g`, `A`, `g_q`) et `river.enc` (données chiffrées en AES), plus un oracle TLS. Objectif : retrouver le secret privé `x`, dériver la clé AES, et déchiffrer `river.enc`. Le concepteur a choisi des paramètres non sûrs, donc le secret tombe en quelques millisecondes.

#### La faiblesse : l'ordre lisse

La sécurité de Diffie-Hellman repose sur le logarithme discret, dont la difficulté dépend de la factorisation de `p - 1`. Ici `p - 1 = M * q` avec `M = 2*3*5*7*11*13*17*19*23*29*31*37*41*43` (que des tout petits premiers, la partie **lisse**, environ 54 bits) et `q` un premier de 160 bits. Le griot pensait que le secret vivait dans la partie solide `q`, mais `x` est en réalité assez petit pour tenir entièrement dans `M`, donc **Pohlig-Hellman** le retrouve : on découpe le grand logarithme discret en un petit log par petit premier, on résout chacun, et on recolle avec le Théorème des Restes Chinois (CRT).

L'oracle TLS (`ncat --ssl ... 1337`) et le `g_q` changeant à chaque connexion étaient une fausse piste : la vraie solution n'a besoin que de `pubkey.txt` et `river.enc`.

#### Détails AES

`river.enc` est en AES-256-CBC : la clé est `SHA-256(x en octets)`, et l'IV est constitué des 16 premiers octets du fichier (le chiffré commence après).

#### Script de résolution

```python
#!/usr/bin/env python3
import hashlib, math
from functools import reduce
from Crypto.Cipher import AES
from Crypto.Util.number import long_to_bytes

p = 18736736941112975355948146170840899734557629462200018283315496531
g = 16326998516218999779682044863524121912387380625157210997950312047
A = 9834203014839060825352429660836264532717980906418421253742877219
primes = [2,3,5,7,11,13,17,19,23,29,31,37,41,43]      # partie lisse de p-1

def bsgs(h, t, order):          # baby-step giant-step : resout h^e = t (petit ordre)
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
    h  = pow(g, (p-1)//pr, p)    # element d'ordre exactement pr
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

Sortie :

```
g^x == A ? True
FLAG: b'NCTF{the_deep_river_was_forded_by_shallow_crossings}\x0c...'
```

Les octets `\x0c` sont le padding PKCS#7. **Flag :** `NCTF{the_deep_river_was_forded_by_shallow_crossings}`

#### La logique et les failles

Le challenge est un Diffie-Hellman maison. Le concepteur a choisi un `p` tel que `p - 1 = M * q` avec `M` entièrement composé de petits premiers (groupe à ordre lisse), et un **secret `x` petit** qui tient dans `M`. Ces deux erreurs rendent le logarithme discret trivial via Pohlig-Hellman. L'histoire du « courant profond `g_q` » et l'oracle réseau sont des diversions : le secret se cache dans la partie faible, pas dans la solide.

#### Comment corriger toutes les failles

- **Ordre lisse :** choisir `p` tel que `p - 1` contienne un grand facteur premier. La bonne pratique est un premier sûr `p = 2q + 1` et travailler dans le sous-groupe d'ordre premier `q`.
- **Secret trop petit :** tirer `x` aléatoirement sur toute la taille de l'ordre (plusieurs centaines de bits).
- **Générateur :** utiliser un générateur du sous-groupe d'ordre premier, et non du groupe entier à ordre lisse.
- **Mieux :** ne pas réimplémenter du Diffie-Hellman maison. Utiliser des paramètres standards (RFC 3526/7919) ou de la cryptographie sur courbes elliptiques (X25519) via des bibliothèques éprouvées.
- **Dérivation de clé :** utiliser une vraie KDF (HKDF) avec un sel, pas un simple `SHA-256(secret)`, et préférer un mode authentifié (AES-GCM) à CBC.


![Shallow Fords : exécution](/assets/img/posts/nctf/nctf-shallow-fords-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
