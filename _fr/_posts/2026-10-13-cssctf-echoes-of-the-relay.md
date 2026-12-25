---
title: "CSSCTF 2026 : Echoes of the Relay (Forensics)"
date: 2026-10-13 12:30:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, forensics, carving, png, zip]
---

## Réponse

**Flag : CSSCTF{d3l3t3d_d03snt_m34n_g0n3}**

Le message est caché dans une archive ZIP ajoutée juste après la fin d’une image PNG. Une note de l’opérateur donne le mot de passe de cette archive.

## L’histoire, comme pour un enfant de 5 ans

Imagine une grande boîte avec plein de tiroirs. On ouvre les tiroirs que l’on voit, mais le message n’y est pas.

Alors, au lieu de regarder seulement les tiroirs, on examine la boîte entière, petit morceau après petit morceau. On trouve une image. Et juste après la fin de cette image, il y a une autre petite boîte cachée.

Cette petite boîte est fermée avec un mot de passe. Une note oubliée donne le mot de passe. On ouvre la boîte, et on trouve le message final.

C’est tout le truc du challenge :

1. regarder les octets bruts de l’image disque ;
2. trouver l’image PNG et lire son marqueur de fin ;
3. regarder juste après ce marqueur et trouver le ZIP ;
4. retrouver le mot de passe dans la note de l’opérateur ;
5. ouvrir le ZIP et lire la transmission.

## Ce qu’il y a dans le fichier

Le fichier relay_backup.img fait **32 Mio**. Son début est presque entièrement rempli de zéros. Cela explique pourquoi regarder seulement les premiers octets ne révèle pas le message.

En cherchant dans tout le fichier, on voit des indices comme :

- le nom de volume **KUIPER_RELAY** ;
- des journaux qui parlent du terminal **KR-04** et de l’opérateur **NX-17** ;
- un fichier image appelé **relay_status.png** ;
- une note disant qu’une archive a été ajoutée à l’image de diagnostic ;
- le mot de passe **severance2101**.

La note n’apparaît pas comme un fichier ordinaire dans la liste visible. On la trouve en cherchant du texte lisible dans les octets bruts.

## La découverte : une archive après la fin de l’image

Un PNG est formé de morceaux. Le dernier morceau s’appelle **IEND**. C’est comme un panneau qui dit : « l’image est finie ».

Dans l’image disque, le PNG se termine à l’offset **2 284 362**. Juste après, au même endroit, commence une archive ZIP. Sa signature commence par les octets PK 03 04.

Le ZIP contient son propre marqueur de fin, PK 05 06. L’archive va de l’offset **2 284 362** à l’offset **2 284 922**. L’image disque, elle, continue jusqu’à 32 Mio.

Un outil ZIP ordinaire cherche souvent la fin de l’archive près de la fin du fichier. Ici, elle est au milieu de l’image disque. Il faut donc découper la partie ZIP cachée et ouvrir cette partie séparément.

## Le mot de passe et les fichiers cachés

La note de l’opérateur dit :

~~~~text
archive password = severance2101
~~~~

L’archive contient deux fichiers :

- transmission/manifest.txt
- transmission/core_recovery.txt

Le manifeste explique d’où vient l’archive. Le fichier core_recovery.txt contient la dernière transmission et le flag.

## L’attaque en détail

### 1. Chercher dans toute l’image disque

Une image disque n’est pas seulement une liste de fichiers. C’est une copie des octets du disque. Elle peut garder des restes de fichiers ou des données qui ne sont plus montrées normalement.

On cherche donc des signatures et des mots lisibles partout dans l’image. Cela révèle le PNG, les journaux et la note avec le mot de passe.

### 2. Trouver la fin exacte du PNG

Le script lit la structure du PNG morceau par morceau. Chaque morceau indique sa taille. Quand il rencontre le morceau IEND, il sait exactement où le PNG se termine.

### 3. Découper le ZIP caché

Après IEND, le script vérifie qu’il voit le début d’un ZIP, puis cherche le marqueur de fin du ZIP. Il crée une petite tranche en mémoire qui contient uniquement l’archive.

C’est du carving : retrouver un fichier dans les octets du disque grâce à sa forme, même si le système de fichiers ne le montre pas.

### 4. Ouvrir l’archive et vérifier le résultat

Le script cherche le mot de passe dans la note, ouvre le ZIP en mémoire, puis lit le manifeste et le fichier de récupération. La bibliothèque ZIP vérifie aussi que les données extraites sont cohérentes. Enfin, le script cherche le flag CSSCTF.

## Script complet

Il faut seulement Python 3. Enregistre le code dans solve_echoes.py. Place relay_backup.img à côté du script, ou laisse l’image au chemin d’origine dans le script. Lance ensuite :

~~~~powershell
python solve_echoes.py
~~~~

Le script lit l’image sans la modifier.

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

## Résultat attendu

Le script affiche les fichiers contenus dans l’archive, le texte de la transmission, puis :

**CSSCTF{d3l3t3d_d03snt_m34n_g0n3}**

## Résumé en une phrase

Le message n’avait pas disparu : il était dans un ZIP caché après la fin du PNG, et la note de l’opérateur donnait le mot de passe pour l’ouvrir.

---

*Challenge résolu par **5KY11D01***
