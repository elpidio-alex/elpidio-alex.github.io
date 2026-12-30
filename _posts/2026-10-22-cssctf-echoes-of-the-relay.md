---
title: "CSSCTF 2026: Echoes of the Relay (Forensics)"
description: "A ZIP archive carved out from behind the end of a PNG."
date: 2026-10-22 12:30:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, forensics, carving, png, zip]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Category** | Forensics / File carving |
| **Difficulty** | Easy-Medium |
| **Files** | `relay_backup.img` (32 MiB) |
| **Flag** | `CSSCTF{d3l3t3d_d03snt_m34n_g0n3}` |
| **Solved By** | **5KY11D01** |

---

![Echoes of the Relay: overview](/assets/img/posts/cssctf/cssctf-echoes-of-the-relay-01-brief.svg){: .shadow .rounded-10 }


## Answer

**Flag: CSSCTF{d3l3t3d_d03snt_m34n_g0n3}**

The message is hidden in a ZIP archive appended right after the end of a PNG image. An operator note gives the password of that archive.

## Overview

The provided file is a 32 MiB disk image whose beginning is filled only with zeros, which hides its useful content from a shallow inspection. Scanning the raw bytes reveals a PNG image, some logs, and above all a ZIP archive appended right after the end of the PNG.

That archive is password-protected, and the password is found in an operator note stored in the image. It is then enough to carve out the ZIP part, open it with that password, and read the final transmission, which holds the flag.

## What is inside the file

The file relay_backup.img is **32 MiB**. Its beginning is almost entirely filled with zeros. This is why looking only at the first bytes does not reveal the message.

By searching the whole file, we see clues such as:

- the volume name **KUIPER_RELAY**;
- logs mentioning the terminal **KR-04** and the operator **NX-17**;
- an image file called **relay_status.png**;
- a note saying that an archive was appended to the diagnostic image;
- the password **severance2101**.

The note does not appear as an ordinary file in the visible listing. We find it by searching for readable text in the raw bytes.

## The discovery: an archive after the end of the image

A PNG is made of chunks. The last chunk is called **IEND**. It is like a sign saying: "the image is finished".

In the disk image, the PNG ends at offset **2,284,362**. Right after it, at the same place, a ZIP archive begins. Its signature starts with the bytes PK 03 04.

The ZIP holds its own end marker, PK 05 06. The archive runs from offset **2,284,362** to offset **2,284,922**. The disk image itself continues up to 32 MiB.

An ordinary ZIP tool often looks for the end of the archive near the end of the file. Here, it is in the middle of the disk image. So we have to carve out the hidden ZIP part and open that part separately.

## The password and the hidden files

The operator note says:

~~~~text
archive password = severance2101
~~~~

The archive holds two files:

- transmission/manifest.txt
- transmission/core_recovery.txt

The manifest explains where the archive comes from. The file core_recovery.txt holds the last transmission and the flag.

## The attack in detail

### 1. Search the whole disk image

A disk image is not just a list of files. It is a copy of the bytes of the disk. It can keep remnants of files or data that are no longer shown normally.

So we search for signatures and readable words everywhere in the image. This reveals the PNG, the logs and the note with the password.

### 2. Find the exact end of the PNG

The script reads the PNG structure chunk by chunk. Each chunk states its size. When it reaches the IEND chunk, it knows exactly where the PNG ends.

### 3. Carve out the hidden ZIP

After IEND, the script checks that it sees the start of a ZIP, then looks for the ZIP end marker. It creates a small in-memory slice that holds only the archive.

This is carving: recovering a file from the bytes of the disk thanks to its shape, even if the file system does not show it.

### 4. Open the archive and verify the result

The script looks for the password in the note, opens the ZIP in memory, then reads the manifest and the recovery file. The ZIP library also checks that the extracted data is consistent. Finally, the script looks for the CSSCTF flag.

## Full script

You only need Python 3. Save the code in solve_echoes.py. Put relay_backup.img next to the script, or leave the image at its original path in the script. Then run:

~~~~powershell
python solve_echoes.py
~~~~

The script reads the image without modifying it.

~~~~python
import io
import re
import struct
import zipfile
from pathlib import Path

ORIGINAL_IMAGE = Path(
    r"relay_backup.img"
)
LOCAL_IMAGE = Path(__file__).resolve().with_name("relay_backup.img")
IMAGE_PATH = LOCAL_IMAGE if LOCAL_IMAGE.exists() else ORIGINAL_IMAGE

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
ZIP_START = b"PK\x03\x04"
ZIP_END = b"PK\x05\x06"

def find_png_end(image):
    """Renvoie le début et la fin du PNG en lisant ses morceaux."""
    png_start = image.find(PNG_SIGNATURE)
    if png_start < 0:
        raise ValueError("Image PNG introuvable.")

    position = png_start + len(PNG_SIGNATURE)

    while True:
        if position + 12 > len(image):
            raise ValueError("Le PNG est incomplet.")

        length = struct.unpack(">I", image[position:position + 4])[0]
        chunk_type = image[position + 4:position + 8]
        chunk_end = position + 12 + length

        if chunk_end > len(image):
            raise ValueError("La taille d'un morceau PNG est incorrecte.")

        if chunk_type == b"IEND":
            return png_start, chunk_end

        position = chunk_end

def find_password(image):
    """Cherche le mot de passe dans la note de l'opérateur."""
    pattern = re.compile(
        rb"archive\s+password\s*=\s*([A-Za-z0-9_-]+)",
        re.IGNORECASE,
    )
    match = pattern.search(image)

    if match is None:
        raise ValueError("Note avec mot de passe introuvable.")

    return match.group(1)

def carve_zip(image, start):
    """Découpe l'archive ZIP accolée à la fin du PNG."""
    if image[start:start + 4] != ZIP_START:
        raise ValueError("Le ZIP ne commence pas juste après le PNG.")

    end_record = image.find(ZIP_END, start)
    if end_record < 0:
        raise ValueError("Marqueur de fin ZIP introuvable.")

    # L'enregistrement de fin fixe mesure 22 octets.
    if end_record + 22 > len(image):
        raise ValueError("Marqueur de fin ZIP tronqué.")

    # Les deux derniers octets fixes indiquent la taille du commentaire.
    comment_length = struct.unpack(
        "<H",
        image[end_record + 20:end_record + 22],
    )[0]
    end = end_record + 22 + comment_length

    if end > len(image):
        raise ValueError("La fin du ZIP dépasse la taille de l'image.")

    return image[start:end], end

def main():
    if not IMAGE_PATH.exists():
        raise FileNotFoundError(
            "relay_backup.img introuvable. Place-le à côté du script "
            "ou corrige ORIGINAL_IMAGE."
        )

    image = IMAGE_PATH.read_bytes()
    print(f"Image lue : {len(image)} octets")

    png_start, png_end = find_png_end(image)
    print(f"PNG : début {png_start}, fin {png_end}")

    password = find_password(image)
    print(f"Mot de passe découvert : {password.decode('ascii')}")

    zip_bytes, zip_end = carve_zip(image, png_end)
    print(f"ZIP caché : début {png_end}, fin {zip_end}")

    with zipfile.ZipFile(io.BytesIO(zip_bytes)) as archive:
        print("Fichiers trouvés :")
        for item in archive.infolist():
            print(f"  {item.filename} ({item.file_size} octets)")

        manifest = archive.read(
            "transmission/manifest.txt",
            pwd=password,
        )
        transmission = archive.read(
            "transmission/core_recovery.txt",
            pwd=password,
        )

    print("\n--- Manifeste ---")
    print(manifest.decode("utf-8"))

    print("--- Transmission récupérée ---")
    print(transmission.decode("utf-8"))

    match = re.search(rb"CSSCTF[{][^}]+[}]", transmission)
    if match is None:
        raise ValueError("Aucun flag CSSCTF trouvé.")

    print("FLAG :", match.group().decode("ascii"))

if __name__ == "__main__":
    main()
~~~~

## Expected result

The script prints the files held in the archive, the text of the transmission, then:

**CSSCTF{d3l3t3d_d03snt_m34n_g0n3}**

## The logic behind the challenge

The challenge illustrates a key forensic principle: deleting or hiding a file does not destroy its bytes. The archive is stored in the region of the image after the PNG end marker (IEND), where standard tools do not look, and the password is left in clear in a note.

The path to the flag is to read the image at the byte level, precisely locate the end of the PNG, isolate the ZIP by its signatures (PK 03 04 and PK 05 06), recover the password from the note, then extract and read the transmission.

## Hardening and remediation

On the defensive side, the lesson is that sensitive data must never be simply appended to the end of a file nor protected by a password stored next to it. To truly erase data, you must overwrite the region (wipe) rather than rely on a logical deletion; and any secret must be encrypted with a key that does not travel with the data.

## Phase summary

1. **Recon**: note the image size and its zeroed start, search for readable strings.
2. **Carving**: find the end of the PNG (IEND) and the ZIP signature that follows.
3. **Extraction**: recover the password from the note, open the archive.
4. **Reading**: read the transmission and extract the flag.


![Echoes of the Relay: exploit run](/assets/img/posts/cssctf/cssctf-echoes-of-the-relay-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
