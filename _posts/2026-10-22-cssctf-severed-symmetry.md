---
title: "CSSCTF 2026: Severed Symmetry (Cryptography)"
description: "An oil-and-vinegar scheme broken through its public key."
date: 2026-10-22 12:15:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
math: true
tags: [ctf, cssctf, crypto, multivariate, oil-and-vinegar, linear-algebra]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Category** | Cryptography / Multivariate (Oil and Vinegar) |
| **Difficulty** | Hard |
| **Files** | `out.txt`, `source.py` |
| **Flag** | `CSSCTF{P35T0_5CH3M3_4TT4CK2026}` |
| **Solved By** | **5KY11D01** |

---

![Severed Symmetry: overview](/assets/img/posts/cssctf/cssctf-severed-symmetry-01-brief.svg){: .shadow .rounded-10 }


## Answer

**Flag: CSSCTF{P35T0_5CH3M3_4TT4CK2026}**

I recovered and then verified the three blocks of the encrypted message. The sections below detail the attack, then give the full script.

## Overview

The cipher takes a block of 32 numbers modulo 17 and turns it into 34 public numbers, through an Oil and Vinegar style scheme. The private key is gone: only `source.py` and the public file `out.txt` remain.

A brute force over the 32 inputs would cost 17^32 tries, which is out of reach. But the construction leaves an exploitable structure: among the internal variables, 4 act as vinegar variables and 12 as oil variables. Once the 4 vinegar values are fixed, the second-stage equations become linear in the 12 oil values. So we drop from 17^32 to only 17^4 = 83,521 tries, each solved by a simple linear system modulo 17.

## The files and the parameters

The file source.py explains how the box is built. The file out.txt holds the public rules and the ciphertext. The default flag value in source.py is replaced by CSSCTF{REDACTED}, so the flag is not simply written in that file.

| Parameter | Value | Role |
|---|---:|---|
| \(p\) | 17 | All computations are done modulo 17 |
| \(n\) | 32 | Each block holds 32 input numbers |
| \(m\) | 34 | Each block produces 34 encrypted numbers |
| \(t\) | 16 | Size of the first stage |
| \(s\) | 4 | Number of vinegar variables |

All computations live in \(\mathbb{F}_{17}\): after each operation, we keep the remainder of the division by 17.

## How the text becomes numbers

The program first prepends the length of the text on 4 bytes, then the flag bytes in UTF-8. It then turns each byte into two base-17 digits, pads with zeros until it reaches a multiple of 32, and finally encrypts the blocks of 32 digits.

Two base-17 digits are enough to represent a byte, because \(17^2=289\), which covers the values from 0 to 255.

The recovered text is **31 bytes** long. With the 4-byte header, that is 35 bytes, so 70 base-17 digits. The padding extends the sequence to 96 digits, that is three blocks of 32.

## The structure hidden in the program

The encryption can be summarized like this:

\[
x \longrightarrow z \longrightarrow (w,U) \longrightarrow c
\]

- \(x\) is the block of 32 numbers.
- \(z=A_2x+b_2\) is a secret change of coordinates.
- The first 16 coordinates give \(w_i=z_i-q_i(z_{16},\ldots,z_{31})\).
- Then 18 polynomials \(U_j\) use \(w\) and the last 16 coordinates of \(z\).
- Another affine change mixes the 34 results and gives the ciphertext \(c\).

The important detail is in the function random_quadratic: it forbids quadratic terms between two oil variables. So, if we fix the 4 vinegar variables, the second-stage equations become **linear in the 12 oil variables**.

The private key uses exactly this property. The attack below recovers it from the public key.

## Detailed attack

### 1. Cancel the degree-4 terms

The 18 polynomials \(U_j\) can create degree-4 terms. The 16 polynomials \(w_i\), on the other hand, stay degree 2.

The public key mixes the 34 polynomials with an invertible matrix. The script looks at the degree-4 coefficients in the 34 outputs:

- their rank is 18;
- the combinations that cancel all these terms form a space of dimension \(34-18=16\).

These 16 combinations are called \(K\). When we combine the public outputs with \(K\), we get 16 quadratic equations, that is equations whose highest degree is 2.

### 2. Recover the first-stage directions

For each quadratic equation, we build its Hessian matrix, which encodes its quadratic terms.

The 16 Hessians share a common kernel of dimension 16. This kernel gives the directions tied to the first 16 hidden coordinates. We call a basis of these directions \(N\).

We then choose a complement \(V\), and write any input as:

\[
x=Na+Vy
\]

\(a\) holds 16 numbers and \(y\) holds 16 others. For a fixed ciphertext block, the first 16 outputs are linear in \(a\). The script therefore solves for \(a\) as soon as it picks \(y\).

### 3. Bring back the quadratic polynomials

Once the first 16 outputs are fixed to their ciphertext values, \(w\) is fixed. The other 18 outputs, seen as functions of \(y\), are then quadratic.

The script recovers these polynomials by evaluating them at 153 points: the zero point, the points \(e_i\) and \(2e_i\) for each of the 16 coordinates, then \(e_i+e_j\) for each pair.

For a quadratic polynomial \(f\), this gives its coefficients:

\[
f(0)=c
\]

\[
\text{coefficient of }y_i^2 =
\frac{f(2e_i)-2f(e_i)+f(0)}{2}
\pmod {17}
\]

\[
\text{coefficient of }y_i y_j =
f(e_i+e_j)-f(e_i)-f(e_j)+f(0)
\pmod {17}.
\]

The number 2 is invertible modulo 17, so we can divide by 2 in these computations.

### 4. Recover the oil directions

In the 18 second-stage polynomials there are no oil-oil terms. The Hessian matrices of these polynomials therefore have a special shape: a random combination normally has a kernel of dimension 8, contained in the oil space.

By taking the kernel of several random combinations, the script recovers the space spanned by the oil directions. This space has dimension 12. The four other directions play the role of the vinegar variables.

### 5. Try the vinegar values and solve for the oil values

The script enumerates the \(17^4=83\,521\) vinegar choices. For each one, it builds a linear system of 18 equations with 12 oil unknowns, solves it modulo 17 and keeps the consistent choices.

The right choice gives the block of 32 numbers. The script then recomputes the 34 public outputs and confirms that they equal the ciphertext.

### 6. Rebuild the bytes

The recovered digits are grouped two by two. Each pair is converted back into a base-17 byte. The first four bytes give the length of the message, then the following bytes give the UTF-8 text:

**CSSCTF{P35T0_5CH3M3_4TT4CK2026}**

## Full script

You need Python and NumPy. Save the code below in solve.py. Put out.txt next to the script, or leave it at its original path (out.txt). Then run:

~~~~powershell
python solve.py
~~~~

source.py is there to understand the attack, but computing the flag uses out.txt only.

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

## The logic behind the challenge

The challenge hinges on a misuse of a multivariate scheme: the lack of oil-oil terms in the second stage makes the system linear once the vinegar values are fixed. The public key, meant to hide this structure, keeps its fingerprint in the degree-4 coefficients and in the kernels of its Hessian matrices.

The path to the flag follows that fingerprint: isolate the 16 combinations that cancel the degree-4 terms, recover the oil space through the kernels, enumerate the 17^4 vinegar values while solving the oil values by linear algebra, then rebuild the message bytes block by block up to the flag.

## Hardening and remediation

To fix the weakness, you must break the oil/vinegar separation that makes the system linear: use a modern, audited multivariate scheme (for example UOV with safe parameters and an affine mixing that prevents recovering the oil directions), or prefer a proven primitive. Simply enlarging the field or the number of variables is not enough: it is the structure, not the size, that is attacked here.

## Phase summary

1. **Recon**: read `source.py` and `out.txt`, identify the parameters (p=17, n=32, m=34) and the Oil and Vinegar scheme.
2. **Analysis**: spot the absence of oil-oil terms and the conditional linearity of the second stage.
3. **Algebra**: cancel the degree-4 terms, recover the oil directions through the Hessians.
4. **Search**: enumerate the 17^4 vinegar values, solve the oil values with a linear system modulo 17.
5. **Reconstruction**: reassemble the bytes of the three blocks up to the flag.


![Severed Symmetry: exploit run](/assets/img/posts/cssctf/cssctf-severed-symmetry-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
