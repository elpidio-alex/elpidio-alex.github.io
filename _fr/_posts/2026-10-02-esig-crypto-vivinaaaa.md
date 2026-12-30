---
title: "ESIG Tech Arena CTF 2026 : Crypto vivinaaaa (Franklin-Reiter)"
description: "Une attaque Franklin-Reiter sur messages liés en RSA avec e=3."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, crypto]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | ESIG Tech Arena CTF 2026 |
| **Catégorie** | Cryptographie |
| **Équipe** | Chibrax2000 |
| **Flag** | `EthACTF{fr4nkl1n_r31t3r_turns_l1n34r_p4dd1ng_1nt0_a_free_lunch}` |
| **Résolu par** | **5KY11D01** |

---

Ce challenge nous donne un fichier `chall.py` (le script qui a généré le chall) et un `output.txt` (les valeurs qu'on doit exploiter). On commence par lire les deux avec `cat` :

```bash
cat chall.py
cat output.txt
```

Voilà la sortie ,:

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_55.png)
{: .shadow .rounded-10 }

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_56.png)
{: .shadow .rounded-10 }

Avant de foncer dans le code, petit rappel sur c'est quoi RSA, parce que sinon la suite va paraître magique.

### C'est quoi RSA, en gros

RSA c'est un système de chiffrement asymétrique : t'as une clé **publique** (`N`, `e`) que tout le monde peut voir, et une clé **privée** (`d`) que seul le destinataire connaît. `N` c'est le produit de deux grands nombres premiers secrets `p` et `q` (`N = p * q`).

- **Chiffrer** un message `m` : `c = m^e mod N` (tout le monde peut le faire, `e` et `N` sont publics).
- **Déchiffrer** : `m = c^d mod N`, mais pour calculer `d` il faut connaître `p` et `q` ; donc en théorie, si tu ne connais que `N` (sans le factoriser), t'es censé être bloqué.

Ici `e = 3`. C'est un exposant public **très petit**, ce qui est un classique red flag en CTF crypto ; quand tu vois `e=3` (ou `e=5`), ton radar doit s'allumer, ya généralement un piège dessus.

### C'est quoi `mod N`

`mod N` ça veut juste dire "le reste de la division par N". Exemple bête : `17 mod 5 = 2` (parce que `17 = 3*5 + 2`). En crypto, on travaille presque tout le temps "modulo quelque chose" pour que les nombres restent bornés (sinon `m^e` avec `m` et `e` grands, ça exploserait en taille littéralement à l'infini).

## Le fichier `chall.py`

Le script `chall.py` est carrément gentil avec nous, il balance direct le nom de la faille dans le docstring  :

```python
"""
EthACTF 2026 - Crypto / Hard - "Double Shot"

Un service de notarisation chiffre un secret avec RSA (e=3).
Par "sécurité", il renvoie aussi une version "rafraîchie" du même
secret : m' = a*m + b (mod N), rechiffrée avec la MÊME clé publique.

Ceci est un challenge pédagogique. Ne réutilisez jamais un tel schéma.
"""
```

Et derrière, la logique :

```python
p = gen_prime(512)
q = gen_prime(512)
N = p * q
e = 3

m1 = bytes_to_long(FLAG)
a = 2
b = random.getrandbits(64) | 1

m2 = (a * m1 + b) % N
c1 = pow(m1, 3, N)
c2 = pow(m2, 3, N)
```

Traduction : le flag (`m1`, converti en grand nombre via `bytes_to_long`) est chiffré normalement en `c1`. Puis on fabrique un DEUXIÈME message `m2`, qui est une variante linéaire de `m1` (`m2 = 2*m1 + b`), et on le chiffre AUSSI avec la même clé publique, ce qui donne `c2`. Et les paramètres `a` et `b` sont donnés en clair dans `output.txt`.

C'est exactement le schéma vulnérable à la **Franklin-Reiter related message attack (je ne la connaissais pas avant)**

## Petits réflexes avant de coder

Sur TOUT challenge RSA, avant de se prendre la tête, on va sur [FactorDB](https://factordb.com/) et on colle le `N`, des fois quelqu'un a déjà factorisé ce nombre avant nous (ça arrive plus souvent qu'on croit sur des CTF mal générés parfois le prof réutilise le même `N` entre plusieurs éditions). Ici ça n'a rien donné, normal, `p` et `q` sont générés random à chaque run du script.

Là où beaucoup penseraient à balancer ça sur CyberChef ou dCode... ça marche pas . CyberChef c'est de la bombe pour du XOR/Base64/hash mais y'a pas de brique "RSA related message attack" dedans, et dCode c'est nul dès que le `N` dépasse 20-30 chiffres (ici on est sur ~308 chiffres, largement au-delà de ce qu'un site web peut factoriser en direct). Faut coder ça soi-même.

## La théorie : Franklin-Reiter

### Un polynôme, c'est quoi déjà

Un polynôme c'est une expression du genre `a·x² + b·x + c`. Ici on va manipuler des polynômes **en `x`**, où `x` représente l'inconnue qu'on cherche (le flag `m1`). On les représente juste comme des listes de coefficients : `[c, b, a]` pour `a·x² + b·x + c` (coefficient du degré 0 en premier).

### Pourquoi ça marche

On a deux polynômes qui ont TOUS LES DEUX `m1` (le flag) comme racine (c'est-à-dire que si on remplace `x` par `m1` dedans, ça tombe à zéro) :

```
f1(x) = x³ - c1
f2(x) = (a·x + b)³ - c2
```

Pourquoi `m1` est racine de `f1` ? Parce que `f1(m1) = m1³ - c1`, et on sait que `c1 = m1³ mod N` par construction donc `f1(m1) = 0 mod N`.

Pourquoi `m1` est racine de `f2` ? Même logique : `f2(m1) = (a·m1+b)³ - c2 = m2³ - c2 = 0 mod N`, puisque `m2 = a·m1+b` et `c2 = m2³ mod N`.

Donc `m1` est une racine **commune** aux deux polynômes.

### Le PGCD, c'est quoi

Le PGCD (Plus Grand Commun Diviseur) de deux polynômes, c'est le même principe que le PGCD de deux nombres que tu connais depuis le collège (genre PGCD(12, 18) = 6), sauf qu'au lieu de diviser des nombres entiers, on divise des polynômes entre eux.

**Propriété clé** : le PGCD de deux polynômes contient TOUTES leurs racines communes. Si `f1` et `f2` n'ont qu'**une seule** racine commune (ici `m1`), alors leur PGCD est forcément de la forme `(x - m1)` un polynôme tout simple de degré 1.

C'est le théorème que Franklin & Reiter ont démontré en 1996 : **on n'a même pas besoin de factoriser `N`**, juste de calculer ce PGCD, et la racine (le flag) tombe toute seule.

### Comment on calcule un PGCD de polynômes

Exactement comme l'algorithme d'Euclide que tu connais pour les nombres entiers :

- PGCD(a, b) : tu divises `a` par `b`, tu gardes le reste `r`, puis tu recommences avec PGCD(b, r), jusqu'à tomber sur un reste nul. Le dernier reste non-nul, c'est le PGCD.

Pour les polynômes, c'est pareil : on fait une **division euclidienne polynomiale** (le fameux "poser la division" qu'on apprenait en maths), on prend le reste, et on recommence.

La seule différence ici : comme on travaille **modulo N**, chaque division a besoin d'un **inverse modulaire** au lieu d'une division classique. Un inverse modulaire de `x` (noté `x⁻¹ mod N`), c'est le nombre tel que `x * x⁻¹ ≡ 1 (mod N)` c'est l'équivalent de "diviser par x", mais dans l'arithmétique modulaire où la division normale n'existe pas. En Python ça se calcule simplement avec `pow(x, -1, N)`.

## Bon, ... je sais que jusqu'ici on parle à 90% de Maths mais Ahhhhh, il le faut bien pour comprendre le challenge, ...
Et puis quoi encore, c'est de la crypto; donc des Maths, De toute façon, moi j'aime les maths; donc, on y va 

## Implémentation

Il faut coder le PGCD polynomial à la main, parce que sympy plante direct dès que le module `N` n'est pas premier (il veut absolument un corps fini `GF(N)` et gueule que `N` n'est pas premier logique, c'est un produit `p*q`, donc pas premier par définition).

```python
N  = 59130005592762171187520846049241390153288347975127060027981623728490121953152119868446064043724150988452389223193232473410101052364074641254937642576344162349673250280286277167493494624913638821916863138575842705418258825663440993381262855746158151005516188862433540374184511422941798821091523501443289177849
e  = 3
a  = 2
b  = 6514830032800523751
c1 = 54842515117736075215887841095757510261238508607780599025364715464299070443824186529395266129537907566445507802624921892278040713211315763636987709256058851841847128870874386537915979589394904108404286673839874857832735770479688388337581935069659476758017365269257736625641947177668571066025366698483567226082
c2 = 8560692999789879742098434615245884827858997329086124440326921169463652572064924636092425902296384867141902672965098518148859989189384736380074552748415704966405039618815552774206739609645246444277366599397176442873762925065342302363184789649183299217051611428288261355758363641305245510581189655143256255898
```

On construit les deux polynômes. `f1` c'est direct :

```python
f1 = [(-c1) % N, 0, 0, 1]  # représente x^3 - c1
```

Pour `f2 = (a·x+b)³ - c2`, il faut d'abord développer le cube algébriquement (identité remarquable classique : `(u+v)³ = u³ + 3u²v + 3uv² + v³`) :

```
(a·x+b)³ = a³·x³ + 3a²b·x² + 3ab²·x + b³
```

Ce qui donne en code :

```python
coef_x3 = pow(a, 3, N)
coef_x2 = (3 * pow(a, 2, N) * b) % N
coef_x1 = (3 * a * pow(b, 2, N)) % N
coef_x0 = (pow(b, 3, N) - c2) % N
f2 = [coef_x0, coef_x1, coef_x2, coef_x3]  # (a*x+b)^3 - c2
```

Ensuite l'Euclide, avec l'inverse modulaire du coefficient dominant à chaque division :

On va donc utiliser nano pour créer un fichier `solve.py` dans lequel on va mettre ce script complet 

```python
N  = 59130005592762171187520846049241390153288347975127060027981623728490121953152119868446064043724150988452389223193232473410101052364074641254937642576344162349673250280286277167493494624913638821916863138575842705418258825663440993381262855746158151005516188862433540374184511422941798821091523501443289177849
e  = 3
a  = 2
b  = 6514830032800523751
c1 = 54842515117736075215887841095757510261238508607780599025364715464299070443824186529395266129537907566445507802624921892278040713211315763636987709256058851841847128870874386537915979589394904108404286673839874857832735770479688388337581935069659476758017365269257736625641947177668571066025366698483567226082
c2 = 8560692999789879742098434615245884827858997329086124440326921169463652572064924636092425902296384867141902672965098518148859989189384736380074552748415704966405039618815552774206739609645246444277366599397176442873762925065342302363184789649183299217051611428288261355758363641305245510581189655143256255898

def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p

def degree(p):
    p = trim(p)
    if p == [0]:
        return -1
    return len(p) - 1

def poly_sub(p, q):
    n = max(len(p), len(q))
    p = p + [0] * (n - len(p))
    q = q + [0] * (n - len(q))
    return trim([(a - b) % N for a, b in zip(p, q)])

def poly_scale(p, k):
    return [(c * k) % N for c in p]

f1 = [(-c1) % N, 0, 0, 1]

coef_x3 = pow(a, 3, N)
coef_x2 = (3 * pow(a, 2, N) * b) % N
coef_x1 = (3 * a * pow(b, 2, N)) % N
coef_x0 = (pow(b, 3, N) - c2) % N
f2 = [coef_x0, coef_x1, coef_x2, coef_x3]

def poly_divmod(p, q):
    p, q = trim(p), trim(q)
    inv_lead_q = pow(q[-1], -1, N)
    remainder = list(p)
    quotient = [0] * max(1, len(p) - len(q) + 1)
    while degree(remainder) >= degree(q) and remainder != [0]:
        dr = degree(remainder)
        coeff = (remainder[dr] * inv_lead_q) % N
        shift = dr - degree(q)
        quotient[shift] = (quotient[shift] + coeff) % N
        remainder = poly_sub(remainder, [0]*shift + poly_scale(q, coeff))
    return quotient, remainder

def poly_gcd(p, q):
    p, q = trim(p), trim(q)
    while q != [0]:
        _, r = poly_divmod(p, q)
        p, q = q, r
    return trim(p)

g = poly_gcd(f1, f2)
print("Degré du PGCD :", degree(g))
print("Coefficients  :", g)
```

Puis on le lance 

```bash
python3 solve.py
```

Voici la sortie : 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_57.png)
{: .shadow .rounded-10 }

Le revoici en clair :

```
Degré du PGCD : 1
Coefficients  : [20013051533542551934676548213498731148312810849485750533847870352531057192394002929573446908227836628322733352042623593321368479084919101835708126792049754386270967643924899099677833652884836323974618945459436372831535319291566459445236647058265162914402025020358717698220173256699409494187011393041291035375, 1615285010238047919584107928282461948958964284417139708637936249785580317588727160363389423603248795660312395960434786936047693293679754268832751643931479205012986495350195487813456591150888699068780723483980387848608819215721379831311528939717504306478742173692539743777849342034398610593243201359641686]
```

Le PGCD est bien de degré 1, exactement comme prévu par la théorie . On a `g(x) = c1_coef * x + c0`. Comme `m1` est LA racine de `g` : `g(m1) = 0`, donc `c1_coef * m1 + c0 = 0`, donc `m1 = -c0 / c1_coef mod N` encore une fois, "diviser" ici veut dire "multiplier par l'inverse modulaire" :

```python
c0, c1_coef = g[0], g[1]
m1 = (-c0 * pow(c1_coef, -1, N)) % N
```

Reste plus qu'à reconvertir l'entier en bytes puis en texte (l'inverse de `bytes_to_long` dans `chall.py` un entier n'est jamais qu'une suite d'octets vue comme un gros nombre) :

```python
flag_bytes = m1.to_bytes((m1.bit_length() + 7) // 8, 'big')
print(flag_bytes.decode())
```

Et on check que ça matche bien `c1` pour être sûr qu'on s'est pas planté (si `m1` est correct, le rechiffrer doit redonner exactement `c1`) :

```python
assert pow(m1, 3, N) == c1
```

Pour faire court, pour solve le challenge, on utilise ce script final :

```python
N  = 59130005592762171187520846049241390153288347975127060027981623728490121953152119868446064043724150988452389223193232473410101052364074641254937642576344162349673250280286277167493494624913638821916863138575842705418258825663440993381262855746158151005516188862433540374184511422941798821091523501443289177849
e  = 3
a  = 2
b  = 6514830032800523751
c1 = 54842515117736075215887841095757510261238508607780599025364715464299070443824186529395266129537907566445507802624921892278040713211315763636987709256058851841847128870874386537915979589394904108404286673839874857832735770479688388337581935069659476758017365269257736625641947177668571066025366698483567226082
c2 = 8560692999789879742098434615245884827858997329086124440326921169463652572064924636092425902296384867141902672965098518148859989189384736380074552748415704966405039618815552774206739609645246444277366599397176442873762925065342302363184789649183299217051611428288261355758363641305245510581189655143256255898

def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p

def degree(p):
    p = trim(p)
    if p == [0]:
        return -1
    return len(p) - 1

def poly_sub(p, q):
    n = max(len(p), len(q))
    p = p + [0] * (n - len(p))
    q = q + [0] * (n - len(q))
    return trim([(a - b) % N for a, b in zip(p, q)])

def poly_scale(p, k):
    return [(c * k) % N for c in p]

def poly_divmod(p, q):
    p, q = trim(p), trim(q)
    inv_lead_q = pow(q[-1], -1, N)
    remainder = list(p)
    quotient = [0] * max(1, len(p) - len(q) + 1)
    while degree(remainder) >= degree(q) and remainder != [0]:
        dr = degree(remainder)
        coeff = (remainder[dr] * inv_lead_q) % N
        shift = dr - degree(q)
        quotient[shift] = (quotient[shift] + coeff) % N
        remainder = poly_sub(remainder, [0]*shift + poly_scale(q, coeff))
    return quotient, remainder

def poly_gcd(p, q):
    p, q = trim(p), trim(q)
    while q != [0]:
        _, r = poly_divmod(p, q)
        p, q = q, r
    return trim(p)

f1 = [(-c1) % N, 0, 0, 1]

coef_x3 = pow(a, 3, N)
coef_x2 = (3 * pow(a, 2, N) * b) % N
coef_x1 = (3 * a * pow(b, 2, N)) % N
coef_x0 = (pow(b, 3, N) - c2) % N
f2 = [coef_x0, coef_x1, coef_x2, coef_x3]

g = poly_gcd(f1, f2)
print("Degré du PGCD :", degree(g))
print("Coefficients  :", g)

c0, c1_coef = g[0], g[1]
m1 = (-c0 * pow(c1_coef, -1, N)) % N

flag_bytes = m1.to_bytes((m1.bit_length() + 7) // 8, 'big')
print(flag_bytes.decode())

assert pow(m1, 3, N) == c1
print("Vérification OK")
```

Voici la sortie :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_58.png)
{: .shadow .rounded-10 }

Et Bingo, Le flag ce fait voir :

### **`EthACTF{fr4nkl1n_r31t3r_turns_l1n34r_p4dd1ng_1nt0_a_free_lunch}`**

> **Yonde itadaki arigatōgozaimasu.** 
>

---

*Challenge résolu par **5KY11D01***
