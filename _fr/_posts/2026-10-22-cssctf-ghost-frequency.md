---
title: "CSSCTF 2026 : Ghost Frequency (Forensics)"
description: "Une image SSTV et des paquets Bell 202 dans un même enregistrement stéréo."
date: 2026-10-22 12:45:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, forensics, sstv, bell202, dsp]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Catégorie** | Forensics / DSP (SSTV, Bell 202) |
| **Difficulté** | Moyen-Difficile |
| **Fichiers** | enregistrement WAV stéréo |
| **Flag** | `CSSCTF{th3_gh0st_fr3qu3ncy_w4s_n3v3r_s1l3nt}` |
| **Résolu par** | **5KY11D01** |

---

![Ghost Frequency : aperçu](/assets/img/posts/cssctf/cssctf-ghost-frequency-01-brief.svg){: .shadow .rounded-10 }


## Le défi en une phrase

Un enregistrement contient deux messages en même temps : une image et des petits paquets radio. L’image explique comment lire les paquets. Certains paquets manquent, alors on les reconstruit avec des morceaux de secours.

**Flag :** `CSSCTF{th3_gh0st_fr3qu3ncy_w4s_n3v3r_s1l3nt}`

## Vue d'ensemble

L'enregistrement WAV est stéréo et transporte deux canaux indépendants : le canal gauche contient une image SSTV (mode Martin M1), le canal droit une transmission numérique en Bell 202. L'image décodée sert de mode d'emploi : elle donne les paramètres radio, les CRC32 attendus et les formules de réparation.

Certains paquets numériques manquent (D2 et D5) ou sont périmés (une vieille copie de D6), mais des blocs de parité permettent de reconstituer les paquets absents par XOR. Une fois les huit blocs remis dans l'ordre et vérifiés, ils forment une archive gzip/TAR contenant le message final et le flag.

## 1. Séparer les deux canaux

Le fichier WAV est en stéréo : il contient deux pistes différentes.

Le canal gauche est une image envoyée en SSTV, mode Martin M1. Ce mode dessine une image en balayant des lignes ([fiche Martin M1](https://sstv.org.uk/docs/modes/detail/martin-m1/)). Le canal droit est une transmission numérique. On les décode séparément.

L’image obtenue indique notamment :

```text
SESSION: NX-771
PACKET BUS: BELL202 / 1200 / 8N1
DATA FIELD: BASE64  BLOCK=1024
ARCHIVE: GZIP  MAGIC=1F8B
ARCHIVE_BYTES: 5757
```

Elle donne aussi les contrôles CRC32 des blocs et deux formules de réparation. Le script à la fin reconstruit l’image pour qu’on puisse la regarder.

## 2. Lire les sons comme des paquets

Bell 202 transforme les bits en deux sons. Le script mesure la fréquence du canal droit, puis échantillonne le son au rythme de 1 200 bits par seconde. Le réglage 8N1 signifie que chaque octet est envoyé avec un bit de départ, huit bits de données et un bit d’arrêt.

Les paquets commencent par `NXPKT`. On trouve d’abord un vieux paquet `SESSION=NX-770`. Il ne fait pas partie de la bonne session : l’image indique `NX-771`.

Dans la session correcte, les paquets reçus sont :

| Bloc | État |
|---|---|
| D0, D1, D3, D4, D7 | reçus |
| D2, D5 | absents, à reconstruire |
| D6 | reçu deux fois ; la première copie est périmée |

La première copie de D6 annonce le CRC `C04CF7F5`. La copie `RETRY=2` annonce `2A18C562`, qui correspond au CRC attendu pour D6. On garde donc la deuxième copie.

Le script vérifie aussi le CRC de chaque paquet. C’est comme vérifier le nombre de pièces d’un puzzle avant de l’utiliser.

## 3. Réparer les deux paquets manquants

L’image donne ces règles :

```text
PA = D0 XOR D1 XOR D2 XOR D3
PB = D4 XOR D5 XOR D6 XOR D7
```

`XOR` est une petite opération appliquée octet par octet. Si on connaît trois blocs et leur bloc de secours, on peut retrouver le quatrième :

```text
D2 = PA XOR D0 XOR D1 XOR D3
D5 = PB XOR D4 XOR D6 XOR D7
```

Après la réparation, les CRC32 des huit blocs correspondent à ceux de l’image :

| Bloc | CRC32 attendu |
|---|---|
| D0 | `A66FEFC8` |
| D1 | `7C3DCD2A` |
| D2 | `1812F5CD` |
| D3 | `BB1810C0` |
| D4 | `D6CCE79E` |
| D5 | `6B9F6550` |
| D6 | `2A18C562` |
| D7 | `3D924BBF` |

Ces vérifications montrent que les blocs retrouvés sont les bons.

## 4. Reconstruire l’archive

On met les blocs dans l’ordre D0, D1, …, D7. L’image dit que l’archive fait 5 757 octets : on coupe donc les octets de remplissage après cette taille.

Le début du fichier contient `00 00`, alors que l’image donne la signature gzip attendue : `1F 8B`. Le script remet ces deux octets, puis ouvre l’archive gzip. À l’intérieur se trouve une archive TAR contenant `NX-771/final_message.txt`.

## 5. Résultat

Le fichier `final_message.txt` contient le flag :

```text
CSSCTF{th3_gh0st_fr3qu3ncy_w4s_n3v3r_s1l3nt}
```

## Lancer le script

Il faut Python et les bibliothèques NumPy, SciPy et Pillow :

```powershell
py -m pip install numpy scipy pillow
py kbr17_solve.py "KBR17_blackbox.wav"
```

Le script crée `kbr17_sstv.png` pour l’image SSTV, vérifie et répare les paquets, puis affiche le flag. Les CRC et réglages visibles dans l’image sont recopiés dans le script pour ce challenge.

## Script complet

Enregistrer le code suivant dans `kbr17_solve.py` :

```python
import argparse
import base64
import gzip
import io
import re
import tarfile
import wave
import zlib
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import median_filter
from scipy.signal import hilbert

# Ces CRC viennent de l’image SSTV du challenge.
EXPECTED_CRC = {
    0: 0xA66FEFC8,
    1: 0x7C3DCD2A,
    2: 0x1812F5CD,
    3: 0xBB1810C0,
    4: 0xD6CCE79E,
    5: 0x6B9F6550,
    6: 0x2A18C562,
    7: 0x3D924BBF,
}
ARCHIVE_BYTES = 5757
BLOCK_BYTES = 1024

def read_stereo_wav(path):
    """Lit un WAV PCM 16 bits et renvoie ses deux canaux."""
    with wave.open(str(path), "rb") as wav:
        if wav.getnchannels() != 2 or wav.getsampwidth() != 2:
            raise ValueError("Le fichier doit être un WAV stéréo PCM 16 bits.")
        rate = wav.getframerate()
        frames = wav.getnframes()
        audio = np.frombuffer(wav.readframes(frames), dtype="<i2")
        audio = audio.reshape(-1, 2)
    return rate, audio

def make_sstv_image(rate, audio, output_path):
    """Décode le canal gauche et enregistre l’image SSTV Martin M1."""
    # On garde un échantillon sur deux : 48 kHz devient 24 kHz.
    fs = rate / 2
    signal = audio[::2, 0].astype(np.float64)

    # La phase change selon la fréquence du son. Sa pente donne la fréquence.
    analytic = hilbert(signal)
    phase = np.unwrap(np.angle(analytic))
    frequency = np.diff(phase) * fs / (2 * np.pi)

    # En Martin M1, les impulsions de synchronisation sont près de 1200 Hz.
    low = frequency < 1325
    edges = np.diff(np.r_[False, low, False].astype(np.int8))
    starts = np.flatnonzero(edges == 1)
    ends = np.flatnonzero(edges == -1)
    syncs = [
        (start, end)
        for start, end in zip(starts, ends)
        if end - start >= 1
        and 0.002 < (end - start) / fs < 0.012
        and start / fs > 1.0
    ]
    if len(syncs) < 200:
        raise ValueError("Pas assez de lignes SSTV détectées sur le canal gauche.")

    # Ajuste le début et l’écart entre les lignes à partir des impulsions reçues.
    pulse_samples = np.array([start for start, _ in syncs], dtype=float)
    line_period, first_line = np.polyfit(
        np.arange(len(pulse_samples)), pulse_samples, 1
    )

    # Martin M1 : 320 pixels par ligne, couleurs dans l’ordre vert, bleu, rouge.
    height = min(256, len(syncs))
    image = np.zeros((height, 320, 3), dtype=np.uint8)
    color_scan_ms = 146.432
    scan_start_ms = 4.862 + 0.572
    pixel_samples = color_scan_ms * fs / 1000 / 320

    for row in range(height):
        line_start = first_line + row * line_period
        first_color = line_start + scan_start_ms * fs / 1000

        # La radio envoie G, puis B, puis R. Une image RGB attend R, G, B.
        for color_number, rgb_channel in enumerate((1, 2, 0)):
            color_start = first_color + color_number * (color_scan_ms + 0.572) * fs / 1000
            row_values = np.empty(320, dtype=float)

            for pixel in range(320):
                pixel_start = color_start + pixel * pixel_samples
                left = int(pixel_start + 0.22 * pixel_samples)
                right = int(pixel_start + 0.78 * pixel_samples)
                left = max(0, left)
                right = max(left + 1, right)
                row_values[pixel] = np.median(frequency[left:right])

            # 1500 Hz représente le noir et 2300 Hz le blanc.
            brightness = np.clip((row_values - 1500) * (255 / 800), 0, 255)
            image[row, :, rgb_channel] = brightness.astype(np.uint8)

    Image.fromarray(image, "RGB").save(output_path)
    print(f"Image SSTV enregistrée : {output_path}")
    print("Ouvre l’image : elle indique le format, la taille et les CRC des blocs.")

def decode_uart_bytes(rate, audio):
    """Démodule le canal droit en octets Bell 202, 1200 bauds, 8N1."""
    fs = rate / 2
    signal = audio[::2, 1].astype(np.float64)
    analytic = hilbert(signal)
    phase = np.unwrap(np.angle(analytic))
    frequency = np.diff(phase) * fs / (2 * np.pi)

    # Bell 202 : 1200 Hz est le bit 1 (mark), 2200 Hz le bit 0 (space).
    bits = (frequency < 1700).astype(np.uint8)
    bits = median_filter(bits, size=5)

    # À 24 kHz et 1200 bauds, il y a 20 mesures par bit.
    # On cherche le meilleur instant pour lire le bit de départ et d’arrêt.
    candidates = []
    for phase_offset in range(20):
        samples = bits[phase_offset::20]
        for byte_offset in range(10):
            starts = samples[byte_offset:-9:10]
            stops = samples[byte_offset + 9::10][: len(starts)]
            if len(starts):
                score = float(np.mean((starts == 0) & (stops == 1)))
                candidates.append((score, phase_offset, byte_offset, samples))

    if not candidates:
        raise ValueError("Impossible de trouver le rythme des octets radio.")

    score, phase_offset, byte_offset, samples = max(
        candidates, key=lambda item: item[:3]
    )
    stream = bytearray()
    good_frames = 0

    # Chaque octet est transmis bit de poids faible en premier.
    # On garde aussi les octets dont le bit de départ/arrêt semble abîmé :
    # les contrôles CRC permettront de repérer les données fiables ensuite.
    for start in range(byte_offset, len(samples) - 9, 10):
        frame = samples[start : start + 10]
        if frame[0] == 0 and frame[9] == 1:
            good_frames += 1
        value = 0
        for bit_index in range(8):
            value |= int(frame[bit_index + 1]) << bit_index
        stream.append(value)

    total_frames = (len(samples) - byte_offset) // 10
    print(
        f"Rythme UART trouvé : score {score:.3f}, "
        f"{good_frames}/{total_frames} cadres avec départ/arrêt corrects."
    )
    return bytes(stream)

def parse_packets(stream):
    """Trouve les paquets NXPKT, décode leur Base64 et vérifie leur CRC."""
    marks = list(re.finditer(rb"NXPKT\|SESSION=", stream))
    parsed = []

    for index, mark in enumerate(marks):
        end = marks[index + 1].start() if index + 1 < len(marks) else len(stream)
        packet = stream[mark.start() : end]
        data_marker = packet.find(b"|DATA=")
        if data_marker < 0:
            continue

        header = packet[:data_marker]
        body = packet[data_marker + len(b"|DATA=") :].strip()
        fields = dict(
            re.findall(
                rb"(SESSION|TYPE|SEQ|RETRY|GROUP|LEN|WIRECRC)=([^|]+)", header
            )
        )
        required = (b"SESSION", b"TYPE", b"LEN", b"WIRECRC")
        if any(key not in fields for key in required):
            continue

        length = int(fields[b"LEN"])
        encoded_length = 4 * ((length + 2) // 3)
        encoded = body[:encoded_length]
        try:
            payload = base64.b64decode(encoded, validate=True)
        except Exception:
            continue

        actual_crc = zlib.crc32(payload) & 0xFFFFFFFF
        wire_crc = int(fields[b"WIRECRC"], 16)
        if len(payload) != length or actual_crc != wire_crc:
            continue

        fields[b"_CRC"] = actual_crc
        parsed.append((fields, payload))

    if not parsed:
        raise ValueError("Aucun paquet avec un CRC valide n’a été trouvé.")
    return parsed

def xor_blocks(*blocks):
    """XOR de plusieurs blocs, octet par octet."""
    if not blocks or any(len(block) != len(blocks[0]) for block in blocks):
        raise ValueError("Les blocs XOR doivent avoir la même taille.")
    result = bytearray(blocks[0])
    for block in blocks[1:]:
        for index, value in enumerate(block):
            result[index] ^= value
    return bytes(result)

def rebuild_archive(packets):
    """Choisit la session récente, répare les blocs et ouvre l’archive."""
    session_counts = Counter(fields[b"SESSION"] for fields, _ in packets)
    session = session_counts.most_common(1)[0][0]
    print(f"Session retenue : {session.decode()}")

    data = {}
    parity = {}
    for fields, payload in packets:
        if fields[b"SESSION"] != session:
            continue
        if fields[b"TYPE"] == b"DATA":
            sequence = int(fields[b"SEQ"])
            expected = EXPECTED_CRC.get(sequence)
            actual = zlib.crc32(payload) & 0xFFFFFFFF
            # Le retry périmé de D6 échoue ici : son CRC n’est pas celui de l’image.
            if expected == actual and len(payload) == BLOCK_BYTES:
                data[sequence] = payload
        elif fields[b"TYPE"] == b"PARITY":
            parity[fields[b"GROUP"].decode("ascii")] = payload

    # Les paquets de secours récupèrent D2 et D5.
    if 2 not in data:
        data[2] = xor_blocks(parity["A"], data[0], data[1], data[3])
    if 5 not in data:
        data[5] = xor_blocks(parity["B"], data[4], data[6], data[7])

    for sequence, expected in EXPECTED_CRC.items():
        if sequence not in data:
            raise ValueError(f"Le bloc D{sequence} manque encore.")
        actual = zlib.crc32(data[sequence]) & 0xFFFFFFFF
        if actual != expected:
            raise ValueError(
                f"CRC incorrect pour D{sequence}: {actual:08X}, attendu {expected:08X}"
            )
        print(f"D{sequence}: CRC32 {actual:08X} OK")

    assembled = b"".join(data[index] for index in range(8))
    archive = bytearray(assembled[:ARCHIVE_BYTES])
    if len(archive) != ARCHIVE_BYTES:
        raise ValueError("L’archive reconstruite est trop courte.")

    # L’image indique que l’archive doit commencer par 1F 8B (signature GZIP).
    if archive[:2] == b"\x00\x00":
        archive[:2] = b"\x1f\x8b"
    if archive[:2] != b"\x1f\x8b":
        raise ValueError("La signature gzip ne correspond pas à l’image SSTV.")

    tar_bytes = gzip.decompress(archive)
    with tarfile.open(fileobj=io.BytesIO(tar_bytes), mode="r:") as tar:
        for member in tar.getmembers():
            if not member.isfile():
                continue
            handle = tar.extractfile(member)
            if handle is None:
                continue
            contents = handle.read()
            match = re.search(rb"CSSCTF\{[^}]+\}", contents)
            if match:
                return match.group(0).decode("ascii")

    raise ValueError("Archive ouverte, mais aucun flag CSSCTF n’a été trouvé.")

def main():
    parser = argparse.ArgumentParser(
        description="Décode l’image et la télémétrie du black box KBR-17."
    )
    parser.add_argument("wav", type=Path, help="chemin du fichier KBR17_blackbox.wav")
    args = parser.parse_args()

    rate, audio = read_stereo_wav(args.wav)
    image_path = Path("kbr17_sstv.png")
    make_sstv_image(rate, audio, image_path)

    stream = decode_uart_bytes(rate, audio)
    packets = parse_packets(stream)
    flag = rebuild_archive(packets)
    print(f"\nFLAG : {flag}")

if __name__ == "__main__":
    main()
```

## La logique du challenge

Le challenge superpose deux protocoles de transmission dans un même fichier et oblige à traiter le signal : démoduler l'image SSTV, puis échantillonner le canal Bell 202 à 1200 bauds pour en extraire les octets. La difficulté est de gérer les imperfections d'une vraie liaison radio : doublons, paquets périmés et pertes.

Le chemin jusqu'au flag combine DSP et intégrité des données : on lit les paramètres dans l'image, on décode les paquets, on écarte la mauvaise session et la copie périmée de D6 grâce aux CRC, on reconstruit D2 et D5 par XOR de parité, puis on réassemble l'archive gzip et on lit le message.

## Comment corriger la faille

Côté conception, ce challenge montre l'intérêt d'un contrôle d'intégrité (CRC32) et d'un code correcteur simple (parité XOR) pour survivre aux pertes. Côté défense, il rappelle qu'un canal stéréo ou une sous-porteuse peut cacher un second flux : l'analyse d'un média suspect doit examiner chaque canal et chaque bande de fréquence, pas seulement le contenu audible.

## Résumé par phases

1. **Recon** : constater le WAV stéréo, séparer les deux canaux.
2. **DSP** : décoder l'image SSTV et démoduler le canal Bell 202.
3. **Intégrité** : vérifier les CRC, écarter la mauvaise session et le doublon périmé.
4. **Réparation** : reconstruire D2 et D5 par XOR de parité.
5. **Assemblage** : reformer l'archive gzip/TAR et lire le flag.


![Ghost Frequency : exécution](/assets/img/posts/cssctf/cssctf-ghost-frequency-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
