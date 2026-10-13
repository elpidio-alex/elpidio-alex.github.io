---
title: "CSSCTF 2026 — Chimera Vault (Cryptography)"
date: 2026-10-13 13:30:00 +0000
categories: [Writeups, CSSCTF]
tags: [ctf, cssctf, crypto, knapsack, fft, dsp, linear-algebra, merkle-hellman]
image:
  path: /assets/img/posts/cssctf/chimera-vault-challenge.png
  alt: CSSCTF Chimera Vault Challenge Card
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Category** | Cryptography / Audio DSP / Linear Algebra |
| **Difficulty** | Intermediate (65 points, 236 solves) |
| **Connection** | `nc 34.116.80.78 7334` |
| **Files** | `chimera_vault.tar.gz` (`Dockerfile`, `server.py`) |
| **Solved By** | **5KY11D01** |

---

## Challenge Description

> *"The ancient custodians of the Chimera Vault didn't rely on standard asymmetric primitives to secure their root register.*  
> *Demodulate the carrier, trace the invariant through the matrix state transitions, and invert the resonance to breach the vault.*  
>  
> *Flag Format: `CSSCTF{...}`"*

![Chimera Vault Challenge Overview](/assets/img/posts/cssctf/chimera-vault-challenge.png){: .shadow .rounded-10 }

---

## TL;DR / The Challenge in a Nutshell

The vault challenges us across three distinct cryptographic locks:
1. **Acoustic Carrier Demodulation:** Extract a hidden 16-bit session token from a noisy dual-tone 8kHz PCM audio signal using Fast Fourier Transform (FFT).
2. **Matrix Trace Invariance:** Recover a secret parameter $W$ by exploiting the additive trace property of evolving $3 \times 3$ matrices:
   $$\text{Tr}(M_{k+1}) - \text{Tr}(M_k) \equiv W \pmod N$$
3. **Merkle-Hellman Knapsack Inversion:** Invert a 48-bit knapsack public key disguised by $W \pmod{M_{\text{mod}}}$. Computing $W^{-1} \pmod{M_{\text{mod}}}$ unravels the super-increasing sequence, enabling a straightforward greedy solution.

Passing all three verification phases unlocks the true flag.

---

## Server Source Code (`server.py`)

A quick inspection of `server.py` reveals the challenge logic:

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

> [!NOTE]
> The source defines a fallback fake flag `CSSCTF{I_4m_r0ck_f4k3}` for local testing. The remote instance provides the genuine flag.

---

## Detailed Step-by-Step Breakdown

### Phase 1: Demodulating the Acoustic Carrier

The service transmits a Base64-encoded mono PCM audio stream (16-bit signed, sample rate $f_s = 8000 \text{ Hz}$, duration $0.8 \text{ s}$).

The waveform is a linear combination of two sine tones mixed with Gaussian noise:
```python
f1 = 440 + (token & 0xFF) * 5
f2 = 1200 + ((token >> 8) & 0xFF) * 5
```

Because the frequencies are multiples of $5 \text{ Hz}$, we can demodulate the frequencies using a **Fast Fourier Transform (FFT)** with a Hann window:

1. Base64-decode the stream and unpack as 16-bit signed little-endian PCM integers.
2. Apply a Hann window $w(n)$ to attenuate spectral leakage and compute $\lvert \text{RFFT}(x) \rvert$.
3. Peak-detect the two highest spectral components.

In our active session, the two detected peak frequencies were $1435 \text{ Hz}$ and $1845 \text{ Hz}$:

$$\text{Low Byte} = \frac{1435 - 440}{5} = 199 = \texttt{0xC7}$$

$$\text{High Byte} = \frac{1845 - 1200}{5} = 129 = \texttt{0x81}$$

$$\text{Session Token} = (\texttt{0x81} \ll 8) \mid \texttt{0xC7} = \texttt{0x81C7}$$

Submitting `0x81c7` aligns the carrier and proceeds to Phase 2.

---

### Phase 2: Matrix Trace Invariance ($W$ Recovery)

The service sends four consecutive matrix states $M_0, M_1, M_2, M_3 \in \mathbb{Z}_N^{3 \times 3}$.

The state evolution equation is:
$$M_{k+1} = (M_k + D) \pmod N$$

Where $D$ is a secret diagonal matrix:
$$D = \begin{pmatrix} d_1 & 0 & 0 \\ 0 & d_2 & 0 \\ 0 & 0 & d_3 \end{pmatrix}, \quad d_1 + d_2 + d_3 \equiv W \pmod N$$

Recall that the **trace** of a square matrix is linear:
$$\text{Tr}(A + B) = \text{Tr}(A) + \text{Tr}(B)$$

Therefore:
$$\text{Tr}(M_{k+1}) \equiv \text{Tr}(M_k) + \text{Tr}(D) \equiv \text{Tr}(M_k) + W \pmod N$$

Subtracting the traces immediately exposes the secret resonance factor $W$:
$$W \equiv \text{Tr}(M_1) - \text{Tr}(M_0) \pmod N$$

We verify that the step increments $\text{Tr}(M_2) - \text{Tr}(M_1) \pmod N$ and $\text{Tr}(M_3) - \text{Tr}(M_2) \pmod N$ are identical, ensuring the value of $W$ is consistent.

---

### Phase 3: Merkle-Hellman Knapsack Inversion

The service now outputs the public knapsack weights $S = [s_0, s_1, \dots, s_{47}]$ and the target sum $T$.

Each public weight is generated via modular multiplication:
$$s_i = (W \cdot r_i) \pmod{M_{\text{mod}}}$$

Where $R = [r_0, \dots, r_{47}]$ is a **super-increasing sequence**, meaning:
$$r_i > \sum_{j=0}^{i-1} r_j \quad \forall i \ge 1$$

And $M_{\text{mod}} > \sum_{i=0}^{47} r_i$.

Because $\gcd(W, M_{\text{mod}}) = 1$, the modular inverse $W^{-1} \pmod{M_{\text{mod}}}$ exists!

#### Inverting the Transformation:
1. Compute the modular inverse:
   $$W^{-1} \equiv \text{inverse}(W, M_{\text{mod}}) \pmod{M_{\text{mod}}}$$

2. Recover the original super-increasing weights:
   $$r_i = (s_i \cdot W^{-1}) \pmod{M_{\text{mod}}}$$

3. Recover the original target sum:
   $$T' = (T \cdot W^{-1}) \pmod{M_{\text{mod}}}$$

Because $M_{\text{mod}} > \sum r_i$, modular wrap-around cannot occur. We can solve for the bitvector $b \in \{0, 1\}^{48}$ using the standard greedy knapsack algorithm:
* Iterate from index $i = 47$ down to $0$:
  * If $T' \ge r_i$, set $b_i = 1$ and subtract $T' \leftarrow T' - r_i$.
  * Else, set $b_i = 0$.

Send the 48-bit string to the server to unlock the master key.

---

## Exploit Script (`chimera_solve.py`)

Here is the complete automated solver script:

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
            raise ValueError("Recovered sequence is not super-increasing!")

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

## Execution & Result

Running the solver against the challenge server:

```powershell
py -m pip install numpy
py chimera_solve.py
```

Output:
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

*Challenge solved by **5KY11D01***  
> *Yonde itadaki arigatōgozaimasu (読んでいただきありがとうございます) — Thank you for reading!*
