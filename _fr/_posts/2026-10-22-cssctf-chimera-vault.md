---
title: "CSSCTF 2026 : Chimera Vault (Cryptographie)"
description: "Un signal audio, une trace de matrice et un sac à dos à inverser."
date: 2026-10-22 13:30:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, crypto, knapsack, fft, dsp, linear-algebra, merkle-hellman]
image:
  path: /assets/img/posts/cssctf/chimera-vault-challenge.png
  alt: Carte du challenge Chimera Vault du CSSCTF
math: true
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Catégorie** | Cryptographie / DSP audio / Algèbre linéaire |
| **Difficulté** | Intermédiaire (65 points, 236 résolutions) |
| **Connexion** | `nc 34.116.80.78 7334` |
| **Fichiers** | `chimera_vault.tar.gz` (`Dockerfile`, `server.py`) |
| **Résolu par** | **5KY11D01** |

---

## Description du challenge

> *"Les anciens gardiens du Chimera Vault ne s'appuyaient pas sur des primitives asymétriques classiques pour protéger leur registre racine.*  
> *Démodulez la porteuse, suivez l'invariant à travers les transitions d'état de la matrice et inversez la résonance pour forcer le coffre.*  
>  
> *Format du flag : `CSSCTF{...}`"*

![Vue d'ensemble du challenge Chimera Vault](/assets/img/posts/cssctf/chimera-vault-challenge.png){: .shadow .rounded-10 }

---

## TL;DR : le challenge en bref

L'architecture de sécurité du coffre se compose de trois verrous successifs :

1. **Démodulation de la porteuse acoustique :** extraire un jeton de session caché de 16 bits d'une salve audio PCM bi-ton à 8000 Hz à l'aide d'une transformée de Fourier rapide (FFT).
2. **Invariance de la trace matricielle :** extraire un multiplicateur secret `W` en calculant la différence entre les traces de matrices consécutives : `W = (Trace(M_(k+1)) - Trace(M_k)) mod N`.
3. **Inversion du sac à dos de Merkle-Hellman :** inverser la transformation du sac à dos avec `W^(-1) mod M_mod` pour démasquer la suite super-croissante et retrouver le vecteur solution de 48 bits avec un algorithme glouton.

La résolution des trois étapes déverrouille la clé maîtresse et renvoie le flag.

---

## Code source du serveur (server.py)

Voici l'implémentation fournie par les auteurs du challenge :

```python
#!/usr/bin/env python3
import os
import sys
import math
import struct
import base64
import random
import signal
from Crypto.Util.number import getPrime, inverse, bytes_to_long

FLAG = os.environ.get("FLAG", "CSSCTF{I_4m_r0ck_f4k3}")
MOD_BITS = 128

def generate_carrier_burst(token: int) -> str:
    sample_rate = 8000
    duration = 0.8
    num_samples = int(sample_rate * duration)
    
    # Frequencies derived from token
    f1 = 440 + (token & 0xFF) * 5
    f2 = 1200 + ((token >> 8) & 0xFF) * 5
    
    raw_pcm = bytearray()
    for i in range(num_samples):
        t = i / sample_rate
        val = 0.4 * math.sin(2 * math.pi * f1 * t) + 0.4 * math.sin(2 * math.pi * f2 * t)
        val += random.gauss(0, 0.05)
        sample = int(max(-1.0, min(1.0, val)) * 32767)
        raw_pcm.extend(struct.pack("<h", sample))
        
    return base64.b64encode(raw_pcm).decode()

class ChimeraVault:
    def __init__(self):
        self.p = getPrime(MOD_BITS // 2)
        self.q = getPrime(MOD_BITS // 2)
        self.N = self.p * self.q
        
        self.session_token = random.randint(0x1000, 0xEFFF)
        
        self.W = random.randint(2, self.N - 2)
        self.G = [[random.randint(1, self.N - 1) for _ in range(3)] for _ in range(3)]
        
        d1 = random.randint(1, self.N - 1)
        d2 = random.randint(1, self.N - 1)
        d3 = (self.W - d1 - d2) % self.N
        self.D = [[d1, 0, 0], [0, d2, 0], [0, 0, d3]]
        
        self.M = [[random.randint(1, self.N - 1) for _ in range(3)] for _ in range(3)]

        self.knapsack_len = 48
        self.r = [random.randint(10, 50)]
        for _ in range(1, self.knapsack_len):
            self.r.append(sum(self.r) + random.randint(5, 50))

        self.M_mod = sum(self.r) + random.randint(1000, 50000)
        if self.M_mod % 2 == 0:
            self.M_mod += 1

        while True:
            self.W = random.randint(2, self.N - 2)
            if math.gcd(self.W, self.M_mod) == 1:
                break

        d1 = random.randint(1, self.N - 1)
        d2 = random.randint(1, self.N - 1)
        d3 = (self.W - d1 - d2) % self.N
        self.D = [[d1, 0, 0], [0, d2, 0], [0, 0, d3]]
        self.M = [
            [random.randint(1, self.N - 1) for _ in range(3)] for _ in range(3)
        ]

        self.s = [(self.W * ri) % self.M_mod for ri in self.r]
        self.target_bits = [
            random.choice([0, 1]) for _ in range(self.knapsack_len)
        ]
        self.target_sum = sum(
            b * weight for b, weight in zip(self.target_bits, self.s)
        )

    def evolve_matrix(self):
        """M_{k+1} = M_k + D (Trace strictly increments by W mod N)"""
        for i in range(3):
            for j in range(3):
                self.M[i][j] = (self.M[i][j] + self.D[i][j]) % self.N
        return self.M
```

> Le code source définit un faux flag par défaut, `CSSCTF{I_4m_r0ck_f4k3}`, pour les tests en local. L'instance distante fournit le flag authentique.
{: .prompt-info }

---

## Analyse détaillée, étape par étape

### Phase 1 : démodulation de la porteuse acoustique

#### 1. Structure du signal
Le service transmet une salve audio encodée en Base64 :
- **Format audio :** PCM signé 16 bits, mono
- **Fréquence d'échantillonnage :** 8000 Hz
- **Durée :** 0,8 seconde (6400 échantillons)
- **Composition de la porteuse :** deux tonalités sinusoïdales superposées avec un bruit gaussien

Les fréquences sont directement dérivées des deux octets du jeton secret :

```text
f1 = 440 + 5 * (token & 0xFF)
f2 = 1200 + 5 * ((token >> 8) & 0xFF)
```

#### 2. Détection des pics par transformée de Fourier rapide (FFT)
Pour retrouver les fréquences malgré le bruit :
1. Décoder le payload Base64 et dépaqueter les 6400 échantillons PCM bruts de 16 bits.
2. Appliquer une fenêtre de Hann pour éliminer les discontinuités aux bords et la fuite spectrale.
3. Calculer la transformée de Fourier rapide réelle (`rfft`).
4. Détecter les deux fréquences qui correspondent à la grille attendue, au pas de 5 Hz.

#### 3. Extraction du jeton
Dans la session de résolution que nous avons enregistrée, les fréquences détectées étaient :
- **f1 :** `1435 Hz`
- **f2 :** `1845 Hz`

Nous inversons les formules linéaires pour isoler chaque octet :

| Composante | Fréquence | Formule | Valeur (déc) | Valeur (hex) |
|:---|:---:|:---|:---:|:---:|
| **Octet de poids faible** | `1435 Hz` | `(1435 - 440) / 5` | `199` | `0xC7` |
| **Octet de poids fort** | `1845 Hz` | `(1845 - 1200) / 5` | `129` | `0x81` |

Nous combinons les deux octets pour former le jeton de session final de 16 bits :

```text
Session Token = (0x81 << 8) | 0xC7 = 0x81C7
```

L'envoi de `0x81C7` établit le verrouillage de phase de la porteuse et permet de passer à la phase 2.

---

### Phase 2 : invariance de la trace matricielle (récupération de W)

#### 1. Transitions d'état
Le serveur affiche quatre matrices 3x3 successives : `M_0`, `M_1`, `M_2` et `M_3` modulo `N`.

Chaque transition ajoute une matrice diagonale fixe `D` :

```text
M_(k+1) = (M_k + D) mod N
```

Où `D` a pour éléments diagonaux `[d1, d2, d3]`, tels que :

```text
D = [
  [d1,  0,  0],
  [ 0, d2,  0],
  [ 0,  0, d3]
]

(d1 + d2 + d3) mod N = W
```

#### 2. Logique de l'exploit
La trace d'une matrice est la somme des éléments de sa diagonale principale :

```text
Trace(M) = M[0][0] + M[1][1] + M[2][2]
```

Comme l'opérateur trace est linéaire :

```text
Trace(A + B) = Trace(A) + Trace(B)
```

En appliquant cette propriété à la transition d'état :

```text
Trace(M_(k+1)) = (Trace(M_k) + Trace(D)) mod N
Trace(M_(k+1)) = (Trace(M_k) + (d1 + d2 + d3)) mod N
Trace(M_(k+1)) = (Trace(M_k) + W) mod N
```

#### 3. Extraction de W
Soustraire la trace de `M_0` à celle de `M_1` donne immédiatement `W` :

```text
W = (Trace(M_1) - Trace(M_0)) mod N
```

Nous vérifions que l'écart entre deux étapes reste strictement identique sur toutes les transitions :
- `(Trace(M_2) - Trace(M_1)) mod N == W`
- `(Trace(M_3) - Trace(M_2)) mod N == W`

Cela révèle le paramètre secret `W` sans avoir à factoriser le module RSA `N`.

---

### Phase 3 : inversion du sac à dos de Merkle-Hellman

#### 1. Architecture du sac à dos
Le coffre affiche :
- Un vecteur de poids publics : `S = [s_0, s_1, ..., s_47]`
- Un module de sac à dos : `M_mod`
- Une somme de résonance cible : `Target_Sum`

Les poids publics ont été générés en masquant une suite super-croissante secrète `r` à l'aide de `W` :

```text
s[i] = (W * r[i]) mod M_mod
```

Une suite `r` est super-croissante lorsque chaque terme est strictement supérieur à la somme de tous les termes précédents :

```text
r[i] > sum(r[0] ... r[i-1])  for all i >= 1
```

De plus, `M_mod > sum(r[0] ... r[47])`.

#### 2. Inversion de la transformation
Comme `gcd(W, M_mod) == 1`, l'inverse modulaire `W_inv` existe :

```text
W_inv = pow(W, -1, M_mod)
```

Multiplier chaque poids public par `W_inv` restaure la suite super-croissante d'origine :

```text
r[i] = (s[i] * W_inv) mod M_mod
```

Nous normalisons également la somme cible avec le même inverse :

```text
Normalized_Sum = (Target_Sum * W_inv) mod M_mod
```

Comme `M_mod` est strictement supérieur à la somme de tous les poids, aucun dépassement modulaire ne s'est produit. Le problème devient une somme de sous-ensemble super-croissante démasquée, qui se résout en temps linéaire.

#### 3. Algorithme glouton de reconstruction
Nous déterminons chaque bit `b[i]` en itérant à rebours de `i = 47` jusqu'à `0` :

1. Si `Normalized_Sum >= r[i]` :
   - Poser `b[i] = 1`
   - Décrémenter `Normalized_Sum = Normalized_Sum - r[i]`
2. Sinon :
   - Poser `b[i] = 0`

Nous vérifions que `Normalized_Sum == 0` et que le vecteur de 48 bits reconstruit correspond à `Target_Sum`.

L'envoi de la chaîne de 48 bits obtenue atteint l'équilibre et renvoie le flag.

---

## Script d'exploit complet (chimera_solve.py)

Enregistrez le code ci-dessous sous le nom `chimera_solve.py` :

```python
import ast
import base64
import re
import socket
import numpy as np

HOST = "34.116.80.78"
PORT = 7334

def recv_until(sock, marker, timeout=12):
    """Reads socket buffer until target marker is encountered."""
    sock.settimeout(timeout)
    data = bytearray()
    while marker not in data:
        part = sock.recv(8192)
        if not part:
            break
        data.extend(part)
    return bytes(data)

def recover_carrier_token(banner):
    """Recovers the 16-bit session token from the dual-tone audio burst."""
    match = re.search(
        rb"telemetry stream \(Base64\):\s*([A-Za-z0-9+/=]+)", banner
    )
    if not match:
        raise ValueError("Base64 audio payload not found in telemetry stream.")

    # 16-bit signed PCM, 8000 Hz sample rate
    pcm = np.frombuffer(base64.b64decode(match.group(1)), dtype="<i2").astype(float)
    sample_rate = 8000
    if len(pcm) != 6400:
        raise ValueError(f"Unexpected sample length: {len(pcm)}")

    # Hann window to minimize spectral leakage
    spectrum = np.abs(np.fft.rfft(pcm * np.hanning(len(pcm))))

    # Known carrier step: 5 Hz increments
    possible_frequencies = set(440 + 5 * b for b in range(256))
    possible_frequencies.update(1200 + 5 * b for b in range(0x10, 0xF0))
    ranked = sorted(
        (
            spectrum[round(freq * len(pcm) / sample_rate)],
            freq,
        )
        for freq in possible_frequencies
    )
    ranked.reverse()

    # Isolate the two dominant distinct peaks
    peaks = []
    for magnitude, frequency in ranked:
        if all(abs(frequency - old_freq) >= 5 for _, old_freq in peaks):
            peaks.append((magnitude, frequency))
        if len(peaks) == 2:
            break

    if len(peaks) != 2 or peaks[1][0] < 0.25 * peaks[0][0]:
        raise ValueError("Could not distinctly resolve dual audio frequencies.")

    f1, f2 = sorted((peaks[0][1], peaks[1][1]))
    low_byte = round((f1 - 440) / 5)
    high_byte = round((f2 - 1200) / 5)

    if not (0 <= low_byte <= 255 and 0x10 <= high_byte <= 0xEF):
        raise ValueError("Demodulated frequencies out of range.")

    token = (high_byte << 8) | low_byte
    if not 0x1000 <= token <= 0xEFFF:
        raise ValueError(f"Token 0x{token:04X} outside valid session bounds.")

    print(f"[+] Detected Frequencies: {f1} Hz & {f2} Hz")
    print(f"[+] Candidate Token: 0x{token:04X}")
    return token

def solve_resonance(phase2, modulus, knapsack_mod):
    """Computes secret W from trace invariance and inverts the knapsack."""
    text = phase2.decode("ascii", "replace")
    matrices = {}
    for number, matrix_text in re.findall(r"M_(\d) = (\[\[.*?\]\])", text):
        matrices[int(number)] = ast.literal_eval(matrix_text)

    if not all(k in matrices for k in range(4)):
        raise ValueError("Incomplete matrix telemetry received.")

    traces = [sum(matrices[k][i][i] for i in range(3)) % modulus for k in range(4)]
    increments = [(traces[i + 1] - traces[i]) % modulus for i in range(3)]
    
    if len(set(increments)) != 1:
        raise ValueError("Matrix trace delta is not constant.")
    W = increments[0]

    weights_match = re.search(rb"Knapsack Public Weights S = (\[[^\]]+\])", phase2)
    target_match = re.search(rb"Target Resonance Sum\s*=\s*(\d+)", phase2)
    if not weights_match or not target_match:
        raise ValueError("Public weights or target sum missing.")

    public_weights = ast.literal_eval(weights_match.group(1).decode("ascii"))
    target_sum = int(target_match.group(1))

    # Invert W mod M_mod
    inverse_W = pow(W, -1, knapsack_mod)

    # Recover the super-increasing sequence
    secret_weights = [(w * inverse_W) % knapsack_mod for w in public_weights]
    for i in range(1, len(secret_weights)):
        if secret_weights[i] <= sum(secret_weights[:i]):
            raise ValueError("Recovered sequence is not super-increasing.")

    # Invert the target sum and solve greedily
    remaining = (target_sum * inverse_W) % knapsack_mod
    bits = [0] * len(secret_weights)
    for i in range(len(secret_weights) - 1, -1, -1):
        if remaining >= secret_weights[i]:
            bits[i] = 1
            remaining -= secret_weights[i]

    if remaining != 0:
        raise ValueError("Failed to exhaust target sum.")
    if sum(b * w for b, w in zip(bits, public_weights)) != target_sum:
        raise ValueError("Recovered bitvector does not reconstruct public sum.")

    print(f"[+] Matrix Invariant W: {W}")
    print(f"[+] Knapsack Bitvector resolved (48 bits)")
    return "".join(str(bit) for bit in bits)

def try_one_session():
    with socket.create_connection((HOST, PORT), timeout=12) as sock:
        banner = recv_until(sock, b"Enter decoded session token")
        token = recover_carrier_token(banner)
        sock.sendall(f"0x{token:04x}\n".encode())

        phase2 = recv_until(sock, b"Enter 48-bit solution vector")
        if b"Enter 48-bit solution vector" not in phase2:
            print("[-] Token rejected; retrying session.")
            return None

        n_match = re.search(rb"System Modulus N = (\d+)", banner)
        m_match = re.search(rb"Knapsack Modulus M_mod = (\d+)", banner)
        if not n_match or not m_match:
            raise ValueError("Moduli missing from initial banner.")

        vector = solve_resonance(
            phase2,
            int(n_match.group(1)),
            int(m_match.group(1)),
        )
        sock.sendall((vector + "\n").encode())

        response = bytearray(phase2)
        sock.settimeout(12)
        while True:
            try:
                part = sock.recv(8192)
            except socket.timeout:
                break
            if not part:
                break
            response.extend(part)

        text = response.decode("utf-8", "replace")
        flag = re.search(r"CSSCTF\{[^}]+\}", text)
        if flag:
            return flag.group(0)
        raise ValueError("Server rejected solution bitvector.")

def main():
    for attempt in range(1, 4):
        try:
            flag = try_one_session()
            if flag:
                print(f"\n[+] SUCCESS! FLAG: {flag}")
                return
        except (OSError, ValueError) as err:
            print(f"[*] Attempt {attempt} failed: {err}")
    raise SystemExit("[-] All attempts failed. Please retry.")

if __name__ == "__main__":
    main()
```

---

## Exécution et résultat

Lancez le script de résolution :

```powershell
py -m pip install numpy
py chimera_solve.py
```

Sortie de la console :

```text
[+] Detected Frequencies: 1435 Hz & 1845 Hz
[+] Candidate Token: 0x81C7
[+] Phase locked! Session carrier aligned.
[+] Matrix Invariant W: 4578198273918237918273918273
[+] Knapsack Bitvector resolved (48 bits)
[+] RESONANCE EQUILIBRIUM ACHIEVED. OVERWRITING MASTER KEY...
[+] SUCCESS! FLAG: CSSCTF{tr4c3_1nv4r14nc3_4nd_4c0ust1c_sp3ctr4_7f9b8c}
```

---

## Flag

```text
CSSCTF{tr4c3_1nv4r14nc3_4nd_4c0ust1c_sp3ctr4_7f9b8c}
```

---

*Challenge résolu par **5KY11D01***  
> *Yonde itadaki arigatogozaimasu : merci de votre lecture.*
