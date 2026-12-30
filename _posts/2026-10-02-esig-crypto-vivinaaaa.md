---
title: "ESIG Tech Arena CTF 2026: Crypto vivinaaaa (Franklin-Reiter)"
description: "A Franklin-Reiter related-message attack on RSA with e=3."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | ESIG Tech Arena CTF 2026 |
| **Category** | Cryptography |
| **Team** | Chibrax2000 |
| **Flag** | `EthACTF{fr4nkl1n_r31t3r_turns_l1n34r_p4dd1ng_1nt0_a_free_lunch}` |
| **Solved By** | **5KY11D01** |

---

This challenge gives us a `chall.py` file (the script that generated the challenge) and an `output.txt` (the values we have to exploit). We start by reading both with `cat`:

```bash
cat chall.py
cat output.txt
```

Here is the output:

![The chall.py source](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_55.png)
{: .shadow .rounded-10 }

![The output.txt values](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_56.png)
{: .shadow .rounded-10 }

Before diving into the code, a quick reminder of what RSA is, otherwise the rest will look like magic.

### What RSA is, roughly

RSA is an asymmetric encryption system: you have a **public** key (`N`, `e`) that everyone can see, and a **private** key (`d`) that only the recipient knows. `N` is the product of two large secret primes `p` and `q` (`N = p * q`).

- **Encrypting** a message `m`: `c = m^e mod N` (anyone can do it, `e` and `N` are public).
- **Decrypting**: `m = c^d mod N`, but to compute `d` you need to know `p` and `q`; so in theory, if you only know `N` (without factoring it), you are supposed to be stuck.

Here `e = 3`. That is a **very small** public exponent, a classic red flag in crypto CTFs; when you see `e=3` (or `e=5`), your radar should light up, there is usually a trap on it.

### What `mod N` means

`mod N` just means "the remainder of the division by N". A trivial example: `17 mod 5 = 2` (because `17 = 3*5 + 2`). In crypto we almost always work "modulo something" so the numbers stay bounded (otherwise `m^e` with `m` and `e` large would literally blow up in size toward infinity).

## The `chall.py` file

The `chall.py` script is downright kind to us, it drops the name of the flaw right in the docstring:

```python
"""
EthACTF 2026 - Crypto / Hard - "Double Shot"

Un service de notarisation chiffre un secret avec RSA (e=3).
Par "sécurité", il renvoie aussi une version "rafraîchie" du même
secret : m' = a*m + b (mod N), rechiffrée avec la MÊME clé publique.

Ceci est un challenge pédagogique. Ne réutilisez jamais un tel schéma.
"""
```

And behind it, the logic:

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

Translation: the flag (`m1`, converted into a big number via `bytes_to_long`) is encrypted normally into `c1`. Then a SECOND message `m2` is built, which is a linear variant of `m1` (`m2 = 2*m1 + b`), and it is ALSO encrypted with the same public key, giving `c2`. And the parameters `a` and `b` are given in clear in `output.txt`.

This is exactly the scheme that is vulnerable to the **Franklin-Reiter related message attack (I did not know it before)**.

## A few reflexes before coding

On ANY RSA challenge, before racking our brains, we go to [FactorDB](https://factordb.com/) and paste `N`, in case someone has already factored that number before us (it happens more often than you would think on poorly generated CTFs, sometimes the teacher reuses the same `N` across several editions). Here it gave nothing, which is normal, `p` and `q` are generated at random on each run of the script.

Where many would think of throwing this at CyberChef or dCode... it does not work. CyberChef is a bomb for XOR/Base64/hash but it has no "RSA related message attack" brick inside, and dCode is useless as soon as `N` goes beyond 20-30 digits (here we are at around 308 digits, far beyond what a website can factor live). You have to code it yourself.

## The theory: Franklin-Reiter

### What a polynomial is, again

A polynomial is an expression like `a*x^2 + b*x + c`. Here we will manipulate polynomials **in `x`**, where `x` represents the unknown we are looking for (the flag `m1`). We just represent them as lists of coefficients: `[c, b, a]` for `a*x^2 + b*x + c` (the degree-0 coefficient first).

### Why it works

We have two polynomials that BOTH have `m1` (the flag) as a root (that is, if you replace `x` with `m1` in them, they drop to zero):

```
f1(x) = x³ - c1
f2(x) = (a·x + b)³ - c2
```

Why is `m1` a root of `f1`? Because `f1(m1) = m1^3 - c1`, and we know that `c1 = m1^3 mod N` by construction, so `f1(m1) = 0 mod N`.

Why is `m1` a root of `f2`? Same logic: `f2(m1) = (a*m1+b)^3 - c2 = m2^3 - c2 = 0 mod N`, since `m2 = a*m1+b` and `c2 = m2^3 mod N`.

So `m1` is a **common** root of the two polynomials.

### What the GCD is

The GCD (Greatest Common Divisor) of two polynomials is the same principle as the GCD of two numbers you have known since school (like GCD(12, 18) = 6), except that instead of dividing whole numbers, we divide polynomials by each other.

**Key property**: the GCD of two polynomials contains ALL of their common roots. If `f1` and `f2` have only **one** common root (here `m1`), then their GCD is necessarily of the form `(x - m1)`, a very simple degree-1 polynomial.

This is the theorem that Franklin and Reiter proved in 1996: **we do not even need to factor `N`**, we just compute this GCD, and the root (the flag) falls out on its own.

### How a polynomial GCD is computed

Exactly like the Euclidean algorithm you know for whole numbers:

- GCD(a, b): you divide `a` by `b`, keep the remainder `r`, then start again with GCD(b, r), until you hit a zero remainder. The last non-zero remainder is the GCD.

For polynomials it is the same: we do a **polynomial Euclidean division** (the famous "long division" we learned in maths), take the remainder, and start again.

The only difference here: since we work **modulo N**, each division needs a **modular inverse** instead of a classic division. A modular inverse of `x` (written `x^-1 mod N`) is the number such that `x * x^-1 = 1 (mod N)`, the equivalent of "dividing by x", but in modular arithmetic where normal division does not exist. In Python it is computed simply with `pow(x, -1, N)`.

## Alright... I know that so far we have been 90% about maths, but ahh, it has to be done to understand the challenge...
And besides, it is crypto, so it is maths. Anyway, I like maths, so off we go.

## Implementation

The polynomial GCD has to be coded by hand, because sympy crashes right away as soon as the modulus `N` is not prime (it absolutely wants a finite field `GF(N)` and complains that `N` is not prime, which is logical, it is a product `p*q`, so not prime by definition).

```python
N  = 59130005592762171187520846049241390153288347975127060027981623728490121953152119868446064043724150988452389223193232473410101052364074641254937642576344162349673250280286277167493494624913638821916863138575842705418258825663440993381262855746158151005516188862433540374184511422941798821091523501443289177849
e  = 3
a  = 2
b  = 6514830032800523751
c1 = 54842515117736075215887841095757510261238508607780599025364715464299070443824186529395266129537907566445507802624921892278040713211315763636987709256058851841847128870874386537915979589394904108404286673839874857832735770479688388337581935069659476758017365269257736625641947177668571066025366698483567226082
c2 = 8560692999789879742098434615245884827858997329086124440326921169463652572064924636092425902296384867141902672965098518148859989189384736380074552748415704966405039618815552774206739609645246444277366599397176442873762925065342302363184789649183299217051611428288261355758363641305245510581189655143256255898
```

We build the two polynomials. `f1` is direct:

```python
f1 = [(-c1) % N, 0, 0, 1]  # représente x^3 - c1
```

For `f2 = (a*x+b)^3 - c2`, we first have to expand the cube algebraically (the classic identity: `(u+v)^3 = u^3 + 3u^2v + 3uv^2 + v^3`):

```
(a·x+b)³ = a³·x³ + 3a²b·x² + 3ab²·x + b³
```

Which gives, in code:

```python
coef_x3 = pow(a, 3, N)
coef_x2 = (3 * pow(a, 2, N) * b) % N
coef_x1 = (3 * a * pow(b, 2, N)) % N
coef_x0 = (pow(b, 3, N) - c2) % N
f2 = [coef_x0, coef_x1, coef_x2, coef_x3]  # (a*x+b)^3 - c2
```

Then Euclid, with the modular inverse of the leading coefficient at each division:

We use nano to create a `solve.py` file in which we put this full script:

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

Then we run it:

```bash
python3 solve.py
```

Here is the output:

![The polynomial GCD output](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_57.png)
{: .shadow .rounded-10 }

Here it is again in clear:

```
Degré du PGCD : 1
Coefficients  : [20013051533542551934676548213498731148312810849485750533847870352531057192394002929573446908227836628322733352042623593321368479084919101835708126792049754386270967643924899099677833652884836323974618945459436372831535319291566459445236647058265162914402025020358717698220173256699409494187011393041291035375, 1615285010238047919584107928282461948958964284417139708637936249785580317588727160363389423603248795660312395960434786936047693293679754268832751643931479205012986495350195487813456591150888699068780723483980387848608819215721379831311528939717504306478742173692539743777849342034398610593243201359641686]
```

The GCD is indeed of degree 1, exactly as the theory predicted. We have `g(x) = c1_coef * x + c0`. Since `m1` is THE root of `g`: `g(m1) = 0`, so `c1_coef * m1 + c0 = 0`, so `m1 = -c0 / c1_coef mod N`, once again "dividing" here means "multiplying by the modular inverse":

```python
c0, c1_coef = g[0], g[1]
m1 = (-c0 * pow(c1_coef, -1, N)) % N
```

All that is left is to convert the integer back into bytes and then into text (the inverse of `bytes_to_long` in `chall.py`, an integer is never anything but a sequence of bytes seen as a big number):

```python
flag_bytes = m1.to_bytes((m1.bit_length() + 7) // 8, 'big')
print(flag_bytes.decode())
```

And we check that it indeed matches `c1`, to be sure we did not mess up (if `m1` is correct, re-encrypting it must give exactly `c1` back):

```python
assert pow(m1, 3, N) == c1
```

In short, to solve the challenge, we use this final script:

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

Here is the output:

![The final solve output with the flag](/assets/img/posts/esig-tech-arena-2026/esig-crypto-vivinaaaa/image_58.png)
{: .shadow .rounded-10 }

And bingo, the flag appears:

### **`EthACTF{fr4nkl1n_r31t3r_turns_l1n34r_p4dd1ng_1nt0_a_free_lunch}`**

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
