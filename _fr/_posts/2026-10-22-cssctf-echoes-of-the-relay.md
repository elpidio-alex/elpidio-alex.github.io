---
title: "CSSCTF 2026 : Echoes of the Relay (Forensics)"
description: "Une archive ZIP extraite derrière la fin d'un PNG."
date: 2026-10-22 12:30:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, forensics, carving, png, zip]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Catégorie** | Forensics / Carving de fichiers |
| **Difficulté** | Facile-Moyen |
| **Fichiers** | `relay_backup.img` (32 Mio) |
| **Flag** | `CSSCTF{d3l3t3d_d03snt_m34n_g0n3}` |
| **Résolu par** | **5KY11D01** |

---

![Echoes of the Relay : aperçu](/assets/img/posts/cssctf/cssctf-echoes-of-the-relay-01-brief.svg){: .shadow .rounded-10 }


## Réponse

**Flag : CSSCTF{d3l3t3d_d03snt_m34n_g0n3}**

Le message est caché dans une archive ZIP ajoutée juste après la fin d’une image PNG. Une note de l’opérateur donne le mot de passe de cette archive.

## Vue d'ensemble

Le fichier fourni est une image disque de 32 Mio dont le début n'est rempli que de zéros, ce qui masque son contenu utile à une inspection superficielle. En parcourant les octets bruts, on trouve une image PNG, des journaux, et surtout une archive ZIP ajoutée juste après la fin du PNG.

Cette archive est protégée par un mot de passe que l'on retrouve dans une note d'opérateur présente dans l'image. Il suffit alors de découper (carving) la partie ZIP, de l'ouvrir avec ce mot de passe et de lire la transmission finale, qui contient le flag.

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

## La logique du challenge

Le challenge illustre un principe clé en forensique : supprimer ou cacher un fichier ne détruit pas ses octets. L'archive est stockée dans l'espace de l'image situé après le marqueur de fin du PNG (IEND), là où les outils classiques ne regardent pas, et le mot de passe traîne en clair dans une note.

Le chemin jusqu'au flag consiste à lire l'image au niveau des octets, localiser précisément la fin du PNG, isoler le ZIP par ses signatures (PK 03 04 et PK 05 06), récupérer le mot de passe dans la note, puis extraire et lire la transmission.

## Comment corriger la faille

Côté défense, on retient qu'une donnée sensible ne doit jamais être simplement ajoutée en fin de fichier ni protégée par un mot de passe stocké à côté. Pour réellement effacer des données, il faut écraser l'espace concerné (wipe) et non se contenter d'une suppression logique ; et tout secret doit être chiffré avec une clé qui ne voyage pas avec la donnée.

## Résumé par phases

1. **Recon** : repérer la taille de l'image et son début nul, chercher des chaînes lisibles.
2. **Carving** : trouver la fin du PNG (IEND) et la signature ZIP qui suit.
3. **Extraction** : récupérer le mot de passe dans la note, ouvrir l'archive.
4. **Lecture** : lire la transmission et extraire le flag.


![Echoes of the Relay : exécution](/assets/img/posts/cssctf/cssctf-echoes-of-the-relay-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
