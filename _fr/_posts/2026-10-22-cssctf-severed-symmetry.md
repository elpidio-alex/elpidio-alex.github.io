---
title: "CSSCTF 2026 : Severed Symmetry (Cryptographie)"
description: "Un schéma huile et vinaigre cassé à partir de sa clé publique."
date: 2026-10-22 12:15:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
math: true
tags: [ctf, cssctf, crypto, multivariate, oil-and-vinegar, linear-algebra]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Catégorie** | Cryptographie / Multivarié (huile et vinaigre) |
| **Difficulté** | Difficile |
| **Fichiers** | `out.txt`, `source.py` |
| **Flag** | `CSSCTF{P35T0_5CH3M3_4TT4CK2026}` |
| **Résolu par** | **5KY11D01** |

---

![Severed Symmetry : aperçu](/assets/img/posts/cssctf/cssctf-severed-symmetry-01-brief.svg){: .shadow .rounded-10 }


## Réponse

**Flag : CSSCTF{P35T0_5CH3M3_4TT4CK2026}**

J’ai retrouvé puis vérifié les trois blocs du message chiffré. La suite détaille l'attaque, puis donne le script complet.

## Vue d'ensemble

Le chiffrement prend un bloc de 32 nombres modulo 17 et le transforme en 34 nombres publics, via un schéma de type huile et vinaigre (Oil and Vinegar). La clé privée a disparu : il ne reste que `source.py` et le fichier public `out.txt`.

Une recherche exhaustive sur les 32 entrées coûterait 17^32 essais, ce qui est hors de portée. Mais la construction laisse une structure exploitable : parmi les variables internes, 4 jouent le rôle de variables vinaigre et 12 celui de variables huile. Dès que les 4 vinaigres sont fixés, les équations du second étage deviennent linéaires en les 12 huiles. On passe donc de 17^32 à seulement 17^4 = 83 521 essais, chacun résolu par un simple système linéaire modulo 17.

## Les fichiers et les paramètres

Le fichier source.py explique la fabrication. Le fichier out.txt contient les règles publiques et le ciphertext. La valeur par défaut du flag dans source.py est remplacée par CSSCTF{REDACTED}, donc le flag n’est pas simplement écrit dans ce fichier.

| Paramètre | Valeur | Rôle |
|---|---:|---|
| \(p\) | 17 | Les calculs se font modulo 17 |
| \(n\) | 32 | Chaque bloc contient 32 nombres d’entrée |
| \(m\) | 34 | Chaque bloc produit 34 nombres chiffrés |
| \(t\) | 16 | Taille du premier étage |
| \(s\) | 4 | Nombre de variables vinaigre |

Tous les calculs sont dans \(\mathbb{F}_{17}\) : après chaque calcul, on garde le reste de la division par 17.

## Comment le texte devient des nombres

Le programme ajoute d’abord la longueur du texte sur 4 octets, puis les octets du flag en UTF-8. Il transforme ensuite chaque octet en deux chiffres base 17, complète par des zéros jusqu’à obtenir un multiple de 32, puis chiffre les blocs de 32 chiffres.

Deux chiffres base 17 suffisent pour représenter un octet, car \(17^2=289\), ce qui couvre les valeurs de 0 à 255.

Le texte récupéré fait **31 octets**. Avec l’en-tête de 4 octets, cela fait 35 octets, donc 70 chiffres base 17. Le remplissage complète la suite à 96 chiffres, c’est-à-dire trois blocs de 32.

## La structure cachée dans le programme

On peut résumer le chiffrement ainsi :

\[
x \longrightarrow z \longrightarrow (w,U) \longrightarrow c
\]

- \(x\) est le bloc de 32 nombres.
- \(z=A_2x+b_2\) est un changement de coordonnées secret.
- Les 16 premières coordonnées donnent \(w_i=z_i-q_i(z_{16},\ldots,z_{31})\).
- Ensuite, 18 polynômes \(U_j\) utilisent \(w\) et les 16 dernières coordonnées de \(z\).
- Un autre changement affine mélange les 34 résultats et donne le ciphertext \(c\).

Le détail important se trouve dans la fonction random_quadratic : elle interdit les termes quadratiques entre deux variables huile. Alors, si on fixe les 4 variables vinaigre, les équations du second étage deviennent **linéaires en les 12 huiles**.

La clé privée utilise exactement cette propriété. L’attaque ci-dessous la retrouve à partir de la clé publique.

## Attaque détaillée

### 1. Annuler les termes de degré 4

Les 18 polynômes \(U_j\) peuvent créer des termes de degré 4. Les 16 polynômes \(w_i\), eux, restent de degré 2.

La clé publique mélange les 34 polynômes avec une matrice inversible. Le script regarde les coefficients de degré 4 dans les 34 sorties :

- leur rang vaut 18 ;
- les combinaisons qui annulent tous ces termes forment un espace de dimension \(34-18=16\).

Ces 16 combinaisons sont appelées \(K\). Quand on combine les sorties publiques avec \(K\), on obtient 16 équations quadratiques, c’est-à-dire des équations dont le plus haut degré est 2.

### 2. Retrouver les directions du premier étage

Pour chaque équation quadratique, on construit sa matrice hessienne, qui encode ses termes quadratiques.

Les 16 hessiennes ont un noyau commun de dimension 16. Ce noyau donne les directions liées aux 16 premières coordonnées cachées. On appelle une base de ces directions \(N\).

On choisit ensuite un complément \(V\), et on écrit toute entrée comme :

\[
x=Na+Vy
\]

\(a\) contient 16 nombres et \(y\) en contient 16 autres. Pour un bloc chiffré fixé, les 16 premières sorties sont linéaires en \(a\). Le script résout donc \(a\) dès qu’il choisit \(y\).

### 3. Faire réapparaître les polynômes quadratiques

Une fois les 16 premières sorties fixées à leurs valeurs dans le ciphertext, \(w\) est fixé. Les 18 autres sorties, vues comme des fonctions de \(y\), sont alors quadratiques.

Le script retrouve ces polynômes en les évaluant en 153 points : le point zéro, les points \(e_i\) et \(2e_i\) pour chacune des 16 coordonnées, puis \(e_i+e_j\) pour chaque paire.

Pour un polynôme quadratique \(f\), cela donne ses coefficients :

\[
f(0)=c
\]

\[
\text{coefficient de }y_i^2 =
\frac{f(2e_i)-2f(e_i)+f(0)}{2}
\pmod {17}
\]

\[
\text{coefficient de }y_i y_j =
f(e_i+e_j)-f(e_i)-f(e_j)+f(0)
\pmod {17}.
\]

Le nombre 2 est inversible modulo 17, donc on peut diviser par 2 dans ces calculs.

### 4. Retrouver les directions huile

Dans les 18 polynômes du second étage, il n’y a pas de termes huile-huile. Les matrices hessiennes de ces polynômes ont donc une forme spéciale : une combinaison aléatoire a normalement un noyau de dimension 8, inclus dans l’espace huile.

En prenant le noyau de plusieurs combinaisons aléatoires, le script récupère l’espace engendré par les directions huile. Cet espace a dimension 12. Les quatre autres directions jouent le rôle des variables vinaigre.

### 5. Essayer les vinaigres et résoudre les huiles

Le script énumère les \(17^4=83\,521\) choix de vinaigre. Pour chacun, il construit un système linéaire de 18 équations avec 12 inconnues huile, le résout modulo 17 et garde les choix cohérents.

Le bon choix donne le bloc de 32 nombres. Le script recalcule ensuite les 34 sorties publiques et confirme qu’elles égalent le ciphertext.

### 6. Reformer les octets

Les chiffres retrouvés sont regroupés deux par deux. Chaque paire est reconvertie en octet base 17. Les quatre premiers octets donnent la longueur du message, puis les octets suivants donnent le texte UTF-8 :

**CSSCTF{P35T0_5CH3M3_4TT4CK2026}**

## Script complet

Il faut Python et NumPy. Enregistre le code ci-dessous dans solve.py. Place out.txt à côté du script, ou laisse-le à son chemin d’origine (out.txt). Lance ensuite :

~~~~powershell
python solve.py
~~~~

source.py sert à comprendre l’attaque, mais le calcul du flag utilise uniquement out.txt.

~~~~python
import itertools
import json
import random
import time
from pathlib import Path

import numpy as np

P = 17
ORIGINAL_OUT = Path(r"out.txt")
LOCAL_OUT = Path(__file__).resolve().with_name("out.txt")
OUT_FILE = LOCAL_OUT if LOCAL_OUT.exists() else ORIGINAL_OUT

def rref(matrix, cols):
    """Réduction de Gauss-Jordan modulo 17."""
    a = [[int(x) % P for x in row] for row in matrix]
    pivots = []
    for col in range(cols):
        pivot = next(
            (i for i in range(len(pivots), len(a)) if a[i][col]),
            None,
        )
        if pivot is None:
            continue

        k = len(pivots)
        a[k], a[pivot] = a[pivot], a[k]
        inv = pow(a[k][col], -1, P)
        a[k] = [(x * inv) % P for x in a[k]]

        for i in range(len(a)):
            if i != k and a[i][col]:
                factor = a[i][col]
                a[i] = [
                    (x - factor * y) % P
                    for x, y in zip(a[i], a[k])
                ]

        pivots.append(col)

    return a, pivots

def nullspace(matrix, cols):
    """Base du noyau d'une matrice modulo 17."""
    reduced, pivots = rref(matrix, cols)
    free = [j for j in range(cols) if j not in pivots]
    vectors = []

    for free_col in free:
        v = [0] * cols
        v[free_col] = 1
        for row, pivot_col in enumerate(pivots):
            v[pivot_col] = (-reduced[row][free_col]) % P
        vectors.append(v)

    return vectors

def rank(matrix, cols):
    return len(rref(matrix, cols)[1])

def rowspace_add(basis, vector):
    """Ajoute un vecteur à une base échelonnée."""
    v = [int(x) % P for x in vector]

    for pivot in sorted(basis):
        if v[pivot]:
            factor = v[pivot]
            row = basis[pivot]
            v = [(x - factor * y) % P for x, y in zip(v, row)]

    pivot = next((i for i, x in enumerate(v) if x), None)
    if pivot is None:
        return False

    inv = pow(v[pivot], -1, P)
    basis[pivot] = [(x * inv) % P for x in v]
    return True

def inverse_matrix(matrix):
    """Inverse d'une matrice carrée modulo 17."""
    n = len(matrix)
    augmented = [
        list(map(int, row))
        + [int(i == j) for j in range(n)]
        for i, row in enumerate(matrix)
    ]
    reduced, pivots = rref(augmented, n)

    if len(pivots) != n:
        raise ValueError("Matrice singulière")

    return [row[n:] for row in reduced]

def eval_small(poly, x):
    """Évalue un polynôme stocké sous forme monôme -> coefficient."""
    total = 0
    for monomial, coefficient in poly.items():
        term = coefficient
        for variable in monomial:
            term *= int(x[variable])
        total += term
    return total % P

def main():
    start = time.time()

    if not OUT_FILE.exists():
        raise FileNotFoundError(
            "out.txt introuvable. Place-le à côté de solve.py "
            "ou modifie ORIGINAL_OUT."
        )

    data = json.loads(OUT_FILE.read_text(encoding="utf-8"))
    public = data["public_key"]
    ciphertext_blocks = data["ciphertext"]["blocks"]
    raw_polynomials = public["polynomials"]

    m = len(raw_polynomials)
    n = public["parameters"]["n"]

    # Lire les polynômes et construire la liste commune des monômes.
    polynomials = []
    monomials_set = set()

    for raw in raw_polynomials:
        poly = {tuple(monomial): int(c) for c, monomial in raw}
        polynomials.append(poly)
        monomials_set.update(poly)

    monomials = sorted(monomials_set, key=lambda mon: (len(mon), mon))
    monomial_index = {monomial: i for i, monomial in enumerate(monomials)}
    monomial_count = len(monomials)

    coefficients = np.zeros((m, monomial_count), dtype=np.int64)
    for i, poly in enumerate(polynomials):
        for monomial, coefficient in poly.items():
            coefficients[i, monomial_index[monomial]] = coefficient

    print(
        f"Lu : {m} polynômes, {monomial_count} monômes, "
        f"{len(ciphertext_blocks)} blocs."
    )

    # 1. Rang des coefficients de degré 4 et combinaisons qui les annulent.
    quartic_basis = {}
    for monomial in monomials:
        if len(monomial) == 4:
            rowspace_add(
                quartic_basis,
                coefficients[:, monomial_index[monomial]],
            )

    quartic_rows = [
        quartic_basis[pivot] for pivot in sorted(quartic_basis)
    ]
    K = nullspace(quartic_rows, m)

    print(
        f"Rang quartique : {len(quartic_rows)} ; "
        f"combinaisons quadratiques extraites : {len(K)}."
    )

    if len(K) != 16:
        raise ValueError("La dimension attendue des combinaisons est 16.")

    # 2. Compléter K en une base de toutes les sorties.
    output_basis = {}
    for row in K:
        if not rowspace_add(output_basis, row):
            raise ValueError("Combinaisons extraites dépendantes.")

    L = []
    for j in range(m):
        unit = [int(i == j) for i in range(m)]
        if rowspace_add(output_basis, unit):
            L.append(unit)
        if len(L) == m - len(K):
            break

    T = np.array(K + L, dtype=np.int64)
    if T.shape != (m, m) or rank(T.tolist(), m) != m:
        raise ValueError("Impossible de compléter la base des sorties.")

    transformed_coefficients = (T @ coefficients) % P
    q_coefficients = transformed_coefficients[:16]

    for i in range(16):
        for monomial in monomials:
            if len(monomial) > 2:
                if q_coefficients[i, monomial_index[monomial]]:
                    raise ValueError("L'annulation des termes quartiques a échoué.")

    # 3. Hessiennes des 16 polynômes quadratiques.
    hessians = []
    for i in range(16):
        hessian = np.zeros((n, n), dtype=np.int64)

        for a in range(n):
            hessian[a, a] = (
                2 * q_coefficients[i, monomial_index[(a, a)]]
            ) % P
            for b in range(a + 1, n):
                coefficient = q_coefficients[i, monomial_index[(a, b)]]
                hessian[a, b] = hessian[b, a] = coefficient

        hessians.append(hessian)

    common_radical = nullspace(np.vstack(hessians).tolist(), n)
    if len(common_radical) != 16:
        raise ValueError(
            f"Dimension inattendue du noyau commun : {len(common_radical)}"
        )

    N = np.array(common_radical, dtype=np.int64).T % P

    # Choisir un complément V pour écrire x = N*a + V*y.
    chosen_columns = [N[:, j].tolist() for j in range(16)]
    V_columns = []

    for j in range(n):
        unit = [int(i == j) for i in range(n)]
        if rank(chosen_columns + [unit], n) > len(chosen_columns):
            chosen_columns.append(unit)
            V_columns.append(unit)
        if len(V_columns) == 16:
            break

    V = np.array(V_columns, dtype=np.int64).T % P
    if V.shape != (n, 16):
        raise ValueError("Impossible de choisir le complément V.")

    # Les 16 premières équations sont linéaires dans a.
    q_polynomials = []
    linear_coefficients = np.zeros((16, n), dtype=np.int64)

    for i in range(16):
        poly = {}
        for monomial in monomials:
            if len(monomial) <= 2:
                coefficient = int(q_coefficients[i, monomial_index[monomial]])
                if coefficient:
                    poly[monomial] = coefficient
        q_polynomials.append(poly)

        for j in range(n):
            linear_coefficients[i, j] = q_coefficients[
                i, monomial_index[(j,)]
            ]

    C = (linear_coefficients @ N) % P
    C_inverse = np.array(inverse_matrix(C.tolist()), dtype=np.int64)
    inverse_two = pow(2, -1, P)

    # Représentation vectorisée des monômes publics.
    monomial_indices = np.zeros((monomial_count, 4), dtype=np.int64)
    degrees = np.zeros(monomial_count, dtype=np.int8)

    for k, monomial in enumerate(monomials):
        degrees[k] = len(monomial)
        for j, variable in enumerate(monomial):
            monomial_indices[k, j] = variable

    coefficients_float = coefficients.astype(np.float64)
    T_matrix = np.array(T, dtype=np.int64)

    def evaluate_outputs(x):
        values = np.ones(monomial_count, dtype=np.int64)

        for j in range(4):
            mask = degrees > j
            values[mask] = (
                values[mask] * x[monomial_indices[mask, j]]
            ) % P

        # Ces sommes sont petites et exactes en float64.
        raw_values = (
            coefficients_float @ values.astype(np.float64)
        ).round().astype(np.int64) % P

        return (T_matrix @ raw_values) % P

    def make_preimage(y, target_q):
        """Construit x pour satisfaire les 16 premières sorties."""
        y = np.asarray(y, dtype=np.int64) % P
        Vy = (V @ y) % P
        q_values = np.array(
            [eval_small(poly, Vy) for poly in q_polynomials],
            dtype=np.int64,
        )
        a = (C_inverse @ ((target_q - q_values) % P)) % P
        return (N @ a + Vy) % P

    def interpolate_reduced_quadratics(block, full_quadratic):
        """Évalue les sorties réduites pour retrouver leurs coefficients."""
        block = np.asarray(block, dtype=np.int64)
        target_q = (np.array(K, dtype=np.int64) @ block) % P
        target_r = (np.array(L, dtype=np.int64) @ block) % P

        points = [(0, None, None)]

        if full_quadratic:
            for i in range(16):
                points.append((1, i, None))
                points.append((2, i, None))
            for i in range(16):
                for j in range(i + 1, 16):
                    points.append((3, i, j))
        else:
            for i in range(16):
                points.append((1, i, None))

        values = {}

        for kind, i, j in points:
            y = [0] * 16
            if kind == 1:
                y[i] = 1
            elif kind == 2:
                y[i] = 2
            elif kind == 3:
                y[i] = y[j] = 1

            x = make_preimage(y, target_q)
            values[(kind, i, j)] = evaluate_outputs(x)[16:]

        constant = values[(0, None, None)]
        linear = np.zeros((18, 16), dtype=np.int64)
        diagonal = np.zeros((18, 16), dtype=np.int64)
        cross = np.zeros((18, 16, 16), dtype=np.int64)

        for i in range(16):
            f1 = values[(1, i, None)]

            if full_quadratic:
                f2 = values[(2, i, None)]
                diagonal[:, i] = (
                    (f2 - 2 * f1 + constant) * inverse_two
                ) % P

            linear[:, i] = (f1 - constant - diagonal[:, i]) % P

        if full_quadratic:
            for i in range(16):
                for j in range(i + 1, 16):
                    fij = values[(3, i, j)]
                    coefficient = (
                        fij
                        - values[(1, i, None)]
                        - values[(1, j, None)]
                        + constant
                    ) % P
                    cross[:, i, j] = cross[:, j, i] = coefficient

        return constant, linear, diagonal, cross, target_q, target_r

    # Première interpolation : elle fournit les hessiennes du second étage.
    c0, l0, d0, cross0, tq0, tr0 = interpolate_reduced_quadratics(
        ciphertext_blocks[0],
        full_quadratic=True,
    )

    reduced_hessians = np.zeros((18, 16, 16), dtype=np.int64)
    for j in range(18):
        for a in range(16):
            reduced_hessians[j, a, a] = 2 * d0[j, a] % P
            for b in range(a + 1, 16):
                reduced_hessians[j, a, b] = reduced_hessians[
                    j, b, a
                ] = cross0[j, a, b]

    # Les noyaux de hessiennes aléatoires révèlent les 12 directions huile.
    oil_rows = {}
    rng = random.Random(0xC55C7F)

    for attempt in range(1, 101):
        weights = [rng.randrange(P) for _ in range(18)]
        hessian = sum(
            (
                weights[j] * reduced_hessians[j]
                for j in range(18)
            ),
            np.zeros((16, 16), dtype=np.int64),
        ) % P

        kernel = nullspace(hessian.tolist(), 16)
        if len(kernel) == 8:
            for vector in kernel:
                rowspace_add(oil_rows, vector)

        if len(oil_rows) == 12:
            break

    if len(oil_rows) != 12:
        raise ValueError("Impossible de retrouver les 12 directions huile.")

    S = np.array(
        [oil_rows[pivot] for pivot in sorted(oil_rows)],
        dtype=np.int64,
    ).T % P

    for j in range(18):
        if np.any((S.T @ reduced_hessians[j] @ S) % P):
            raise ValueError("La vérification de l'espace huile a échoué.")

    # Choisir les quatre directions complémentaires, les vinaigres.
    chosen_columns = [S[:, j].tolist() for j in range(12)]
    W_columns = []

    for j in range(16):
        unit = [int(i == j) for i in range(16)]
        if rank(chosen_columns + [unit], 16) > len(chosen_columns):
            chosen_columns.append(unit)
            W_columns.append(unit)
        if len(W_columns) == 4:
            break

    W = np.array(W_columns, dtype=np.int64).T % P
    B = np.column_stack((W, S)) % P

    if B.shape != (16, 16) or rank(B.T.tolist(), 16) != 16:
        raise ValueError("Impossible de compléter l'espace huile.")

    # Changer de coordonnées vers (vinaigres, huiles).
    H_prime = np.empty_like(reduced_hessians)
    L_prime = np.empty((18, 16), dtype=np.int64)

    for j in range(18):
        H_prime[j] = (B.T @ reduced_hessians[j] @ B) % P
        L_prime[j] = (B.T @ l0[j]) % P

    if np.any(H_prime[:, 4:, 4:] % P):
        raise ValueError("Des termes huile-huile subsistent.")

    print(f"Espace huile retrouvé après {attempt} essais de hessiennes.")

    # Préparer les 17^4 choix de vinaigre.
    vinegar_guesses = np.array(
        list(itertools.product(range(P), repeat=4)),
        dtype=np.int16,
    )
    inverse_table = np.zeros(P, dtype=np.int16)

    for value in range(1, P):
        inverse_table[value] = pow(value, -1, P)

    def decrypt_block(block, prepared=None):
        if prepared is None:
            # Entre les blocs, les constantes et les termes linéaires changent.
            # Les termes quadratiques restent les mêmes.
            constant, linear, _, _, target_q, target_r = (
                interpolate_reduced_quadratics(block, full_quadratic=True)
            )
        else:
            constant, linear, target_q, target_r = prepared

        linear_prime = (B.T @ linear.T).T % P
        linear_vinegar = linear_prime[:, :4]
        linear_oil = linear_prime[:, 4:]

        H_vinegar = H_prime[:, :4, :4]
        H_vinegar_oil = H_prime[:, :4, 4:]
        u = vinegar_guesses.astype(np.int64)

        # Construire en parallèle les systèmes linéaires des 12 huiles.
        oil_matrix = (
            linear_oil[None, :, :]
            + np.einsum("na,jak->njk", u, H_vinegar_oil)
        ) % P

        vinegar_quadratic = np.einsum(
            "na,jab,nb->nj",
            u,
            H_vinegar,
            u,
        ) % P

        rhs = (
            target_r[None, :]
            - constant[None, :]
            - u @ linear_vinegar.T
            - inverse_two * vinegar_quadratic
        ) % P

        augmented = np.concatenate(
            (oil_matrix, rhs[:, :, None]),
            axis=2,
        ).astype(np.int16)

        count = len(vinegar_guesses)
        indices = np.arange(count)
        full_rank = np.ones(count, dtype=bool)

        # Élimination de Gauss vectorisée modulo 17.
        for col in range(12):
            nonzero = augmented[:, col:, col] != 0
            has_pivot = nonzero.any(axis=1)
            full_rank &= has_pivot
            pivot_rows = col + nonzero.argmax(axis=1)

            old_row = augmented[indices, col, :].copy()
            augmented[indices, col, :] = augmented[indices, pivot_rows, :]
            augmented[indices, pivot_rows, :] = old_row

            pivot_value = augmented[:, col, col]
            scale = inverse_table[pivot_value]
            augmented[:, col, col:] = (
                augmented[:, col, col:].astype(np.int32)
                * scale[:, None]
            ) % P

            for row in range(col + 1, 18):
                factor = augmented[:, row, col].copy()
                augmented[:, row, col:] = (
                    augmented[:, row, col:].astype(np.int32)
                    - factor[:, None].astype(np.int32)
                    * augmented[:, col, col:].astype(np.int32)
                ) % P

        consistent = full_rank & np.all(augmented[:, 12:, 12] == 0, axis=1)

        # Remonter le système triangulaire et calculer les huiles.
        oils = np.zeros((count, 12), dtype=np.int16)
        for col in range(11, -1, -1):
            if col < 11:
                tail = np.sum(
                    augmented[:, col, col + 1:12].astype(np.int32)
                    * oils[:, col + 1:12].astype(np.int32),
                    axis=1,
                )
            else:
                tail = 0

            oils[:, col] = (
                augmented[:, col, 12].astype(np.int32) - tail
            ) % P

        good = np.flatnonzero(consistent)
        if len(good) != 1:
            raise ValueError(
                f"Une solution vinaigre était attendue ; trouvé {len(good)}."
            )

        candidate = int(good[0])
        y = (
            B
            @ np.concatenate(
                (
                    vinegar_guesses[candidate].astype(np.int64),
                    oils[candidate].astype(np.int64),
                )
            )
        ) % P

        x = make_preimage(
            y,
            (np.array(K, dtype=np.int64) @ np.asarray(block, dtype=np.int64)) % P,
        )

        # Vérifier les 34 sorties publiques.
        got = evaluate_outputs(x)
        expected = (T_matrix @ np.asarray(block, dtype=np.int64)) % P
        if not np.array_equal(got, expected):
            raise ValueError("Le bloc retrouvé ne correspond pas au ciphertext.")

        return x.tolist()

    recovered_digits = []

    for block_number, block in enumerate(ciphertext_blocks):
        prepared = (c0, l0, tq0, tr0) if block_number == 0 else None
        digits = decrypt_block(block, prepared)
        recovered_digits.extend(digits)
        print(f"Bloc {block_number + 1} retrouvé et vérifié.")

    # Réassembler les octets avec les paires de chiffres base 17.
    decoded_bytes = bytearray()

    for i in range(0, len(recovered_digits), 2):
        value = 17 * int(recovered_digits[i]) + int(recovered_digits[i + 1])
        if value > 255:
            raise ValueError("Un octet décodé dépasse 255.")
        decoded_bytes.append(value)

    length = int.from_bytes(decoded_bytes[:4], "big")
    plaintext = bytes(decoded_bytes[4:4 + length])

    print(f"Longueur de l'en-tête : {length} octets.")
    print("Texte retrouvé :", plaintext.decode("utf-8"))
    print(f"Temps total : {time.time() - start:.1f} secondes.")

if __name__ == "__main__":
    main()
~~~~

## La logique du challenge

Le challenge repose sur une mauvaise utilisation d'un schéma multivarié : l'absence de termes huile-huile dans le second étage rend le système linéaire une fois les vinaigres fixés. La clé publique, censée masquer cette structure, en garde l'empreinte dans ses coefficients de degré 4 et dans les noyaux de ses matrices hessiennes.

Le chemin jusqu'au flag suit cette empreinte : on isole les 16 combinaisons qui annulent les termes de degré 4, on retrouve l'espace huile via les noyaux, on énumère les 17^4 vinaigres en résolvant les huiles par algèbre linéaire, puis on reconstruit les octets du message bloc par bloc jusqu'au flag.

## Comment corriger la faille

Pour corriger la faille, il faut casser la séparation huile/vinaigre qui rend le système linéaire : employer un schéma multivarié moderne et audité (par exemple UOV avec des paramètres sûrs et un mélange affine qui empêche de récupérer les directions huile), ou préférer une primitive éprouvée. Augmenter simplement le corps ou le nombre de variables ne suffit pas : c'est la structure, et non la taille, qui est attaquée ici.

## Résumé par phases

1. **Recon** : lire `source.py` et `out.txt`, identifier les paramètres (p=17, n=32, m=34) et le schéma huile et vinaigre.
2. **Analyse** : repérer l'absence de termes huile-huile et la linéarité conditionnelle du second étage.
3. **Algèbre** : annuler les termes de degré 4, retrouver les directions huile via les hessiennes.
4. **Recherche** : énumérer les 17^4 vinaigres, résoudre les huiles par système linéaire modulo 17.
5. **Reconstruction** : réassembler les octets des trois blocs jusqu'au flag.


![Severed Symmetry : exécution](/assets/img/posts/cssctf/cssctf-severed-symmetry-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
