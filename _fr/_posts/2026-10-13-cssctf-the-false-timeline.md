---
title: "CSSCTF 2026 : The False Timeline (Forensics)"
date: 2026-10-13 14:15:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, forensics, dfir, incident-response, sqlite, timestomping, aes-gcm]
image:
  path: /assets/img/posts/cssctf/the-false-timeline-challenge.png
  alt: Carte du challenge The False Timeline du CSSCTF
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Catégorie** | Forensique numérique et réponse à incident (DFIR) |
| **Difficulté** | Intermédiaire (66 points, 435 résolutions) |
| **Artefact** | `nexus_relay (1).img.xz` (23 Ko compressé, ~128 Mo décompressé) |
| **Flag** | `CSSCTF{kai_did_not_do_it}` |
| **Résolu par** | **5KY11D01** |

---

## Énoncé du challenge

> *« L'équipe de réponse à incident de Nexus a récupéré une image du système de fichiers du relais NX-17 après un export non autorisé de la clé d'urgence. Les enquêteurs ont conclu que l'administrateur de relais KAI-7 avait effectué l'export vers 03:17.*  
>  
> *Il y a un problème. KAI-7 s'était déjà déconnecté. Quelqu'un voulait que l'enquête s'arrête là.*  
>  
> *Reconstituez la véritable chronologie de l'incident et récupérez la clé d'accès d'urgence volée. Format du flag : `CSSCTF{...}` »*

![Vue d'ensemble du challenge The False Timeline](/assets/img/posts/cssctf/the-false-timeline-challenge.png){: .shadow .rounded-10 }

---

## TL;DR : l'enquête en bref

Les preuves qui semblent accuser l'administrateur KAI-7 ont été fabriquées de toutes pièces.

1. **La tromperie :** le log applicatif (`relay.log`) affirme que KAI-7 a lancé et terminé l'export à `03:17:03`.
2. **La contradiction :** le recoupement de `auth.log` et des métadonnées SQLite démontre que KAI-7 avait déjà fermé sa session SSH et s'était déconnecté à `03:05:41 UTC+10`.
3. **Le vrai coupable :** les logs d'audit système (`audit.log`) et les tables de jobs SQLite montrent que le compte de service `svc-relay` (UID 998) a exécuté `nx-export --emergency` à `03:12:48.045`.
4. **Anti-forensique :** à `03:15:12.500`, `svc-relay` a lancé `touch -r` sur le cache de clé (`.ekey-cache`) pour imiter l'horodatage de `/etc/machine-id`.
5. **Déchiffrement :** en passant les vrais paramètres de session (`machine_id`, UUID de session de `svc-relay` et epoch de l'export) dans SHA-256, on dérive la clé AES-256-GCM et on déchiffre le blob de la clé d'urgence.

---

## Artefacts forensiques identifiés

La décompression de l'archive XZ de 23 Ko donne une image brute de système de fichiers de 128 Mo. Le carving et l'inspection des chaînes lisibles révèlent :

* **exporter.py :** le script responsable des exports d'urgence, qui dévoile la fonction de dérivation de la clé AES-256-GCM.
* **metadata.db :** une base de données SQLite embarquée qui stocke l'historique d'audit des sessions actives et des jobs terminés.
* **Fichiers de log :** `auth.log`, `audit.log` et `relay.log`.
* **.ekey-cache :** le conteneur de clé chiffré, préfixé par les magic bytes `NXKEY_V1`.
* **machine-id :** l'identifiant du système (`8f3b2a1c9e4d56781234abcd567890ef`).

---

## Reconstitution de la véritable chronologie de l'incident

Tous les horodatages ci-dessous sont normalisés à l'heure locale du relais NX-17 (**UTC+10**) :

| Heure locale (UTC+10) | Source de la preuve | Portée forensique |
|:---|:---|:---|
| **02:52:11** | `auth.log` | L'administrateur KAI-7 se connecte en SSH depuis l'IP `10.5.21.99`. |
| **02:55:01 - 02:55:05** | `auth.log` | KAI-7 exécute des vérifications de routine de l'état du relais. |
| **03:05:41** | `auth.log` et `metadata.db` | KAI-7 met fin à la session SSH. La session est fermée dans SQLite. |
| **03:10:02** | `auth.log` | L'utilisateur `root` ouvre une nouvelle session pour le compte de service `svc-relay`. |
| **03:11:22** | `metadata.db` et `audit.log` | Une session locale démarre sous `svc-relay`. |
| **03:12:48.045** | `audit.log` et `metadata.db` | `nx-export --emergency` est exécuté par l'UID 998 (`svc-relay`). SQLite enregistre le job d'export à cet epoch exact (`4157543568`). |
| **03:15:12.500** | `audit.log` | `svc-relay` exécute `touch -r` sur `.ekey-cache` pour falsifier la date de modification du fichier (timestomping). |
| **03:17:03 - 03:17:04** | `relay.log` | Des entrées de log fabriquées affirment que KAI-7 a exécuté l'export. Contredites par l'audit et les enregistrements SQLite. |

### Pourquoi KAI-7 a été piégé
Le fichier `relay.log` est un log de niveau applicatif, facile à falsifier, qui affirmait que KAI-7 avait fait la demande à 03:17:03. Or, les enregistrements d'audit du noyau (`audit.log`) et les entrées transactionnelles de la base de données (`metadata.db`) confirment tous deux que :
- KAI-7 était déjà déconnecté depuis 12 minutes (à 03:05:41).
- Le processus a été lancé par l'UID 998 (`svc-relay`).
- L'exécution réelle a eu lieu à 03:12:48.045.

---

## Dérivation de la clé cryptographique

D'après notre inspection de `exporter.py`, la clé AES est calculée avec SHA-256 sur trois paramètres délimités :

```text
AES Key = SHA256(machine_id + "|" + session_uuid + "|" + str(event_epoch))
```

Avec les vraies valeurs forensiques récupérées dans `metadata.db` pour le véritable événement d'export :

| Paramètre | Valeur |
|:---|:---|
| **machine_id** | `8f3b2a1c9e4d56781234abcd567890ef` |
| **session_uuid** | `aab0c8b2-f8b1-4f11-9a72-6d8123a1005a` |
| **event_epoch** | `4157543568` (correspond à 03:12:48 UTC+10) |

La chaîne d'entrée concaténée est :

```text
8f3b2a1c9e4d56781234abcd567890ef|aab0c8b2-f8b1-4f11-9a72-6d8123a1005a|4157543568
```

Le hash SHA-256 de cette chaîne produit la clé de 32 octets.

La structure du blob de cache chiffré dans `.ekey-cache` est la suivante :
1. **En-tête magique :** `NXKEY_V1` (8 octets)
2. **Vecteur d'initialisation (nonce) :** 12 octets
3. **Payload :** texte chiffré suivi d'un tag d'authentification GCM de 16 octets

Le déchiffrement avec AES-256-GCM donne bien la clé d'accès en clair.

---

## Script de résolution automatisé (solve_nexus.py)

Le script ci-dessous décompresse l'image en mémoire, extrait par carving la base de données SQLite embarquée, récupère les métadonnées authentiques du job et de la session, dérive la clé AES-256 et déchiffre le cache.

```python
import hashlib
import lzma
import re
import sqlite3
from datetime import datetime, timedelta, timezone
from pathlib import Path

from cryptography.hazmat.primitives.ciphers.aead import AESGCM

ORIGINAL_IMAGE = Path(
    r"C:\Users\amous\Downloads\Edge download\nexus_relay (1).img.xz"
)
LOCAL_IMAGE = Path(__file__).resolve().with_name("nexus_relay (1).img.xz")
IMAGE_PATH = LOCAL_IMAGE if LOCAL_IMAGE.exists() else ORIGINAL_IMAGE

SQLITE_MAGIC = b"SQLite format 3\x00"
BLOB_MAGIC = b"NXKEY_V1"
LOCAL_ZONE = timezone(timedelta(hours=10))

def local_time(epoch):
    """Converts a Unix epoch timestamp to Relay NX-17 local time (UTC+10)."""
    return datetime.fromtimestamp(
        int(epoch),
        timezone.utc,
    ).astimezone(LOCAL_ZONE).isoformat()

def read_embedded_database(image):
    """Carves and deserializes the embedded SQLite database from the image."""
    start = image.find(SQLITE_MAGIC)
    if start < 0:
        raise ValueError("Embedded SQLite database signature not found.")

    header = image[start:start + 100]
    page_size = int.from_bytes(header[16:18], "big")
    if page_size == 1:
        page_size = 65536

    page_count = int.from_bytes(header[28:32], "big")
    if page_count == 0:
        raise ValueError("SQLite database size descriptor is invalid.")

    database_size = page_size * page_count
    database_bytes = image[start:start + database_size]

    if len(database_bytes) != database_size:
        raise ValueError("SQLite database stream is truncated.")

    connection = sqlite3.connect(":memory:")
    connection.deserialize(database_bytes)
    return connection

def find_machine_id(image):
    """Searches for the 32-character hexadecimal machine-id."""
    match = re.search(
        rb"(?<![0-9a-f])[0-9a-f]{32}(?![0-9a-f])",
        image,
    )
    if match is None:
        raise ValueError("machine-id pattern not found in filesystem.")

    return match.group().decode("ascii").strip()

def find_encrypted_cache(image, key):
    """Locates the NXKEY_V1 blob and decrypts the payload via AES-GCM."""
    start = image.rfind(BLOB_MAGIC)
    if start < 0:
        raise ValueError("NXKEY_V1 cache blob not found.")

    nonce_start = start + len(BLOB_MAGIC)
    nonce = image[nonce_start:nonce_start + 12]
    if len(nonce) != 12:
        raise ValueError("Incomplete 12-byte GCM nonce.")

    ciphertext_start = nonce_start + 12
    aes = AESGCM(key)

    for payload_length in range(16, 4096):
        end = ciphertext_start + payload_length
        encrypted = image[ciphertext_start:end]
        try:
            plaintext = aes.decrypt(nonce, encrypted, None)
            return start, nonce, plaintext
        except Exception:
            continue

    raise ValueError("Failed to authenticate and decrypt AES-GCM container.")

def main():
    if not IMAGE_PATH.exists():
        raise FileNotFoundError(f"Filesystem image not found at: {IMAGE_PATH}")

    compressed = IMAGE_PATH.read_bytes()
    image = lzma.decompress(compressed)
    print(f"[+] Decompressed image size: {len(image)} bytes")

    machine_id = find_machine_id(image)
    database = read_embedded_database(image)

    job = database.execute(
        """
        SELECT session_uuid, created_at
        FROM jobs
        WHERE action = 'emergency_export'
          AND resource = 'emergency-core'
          AND status = 'completed'
        ORDER BY created_at
        LIMIT 1
        """
    ).fetchone()

    if job is None:
        raise ValueError("Target emergency_export job record not found.")

    session_uuid, event_epoch = job
    session = database.execute(
        """
        SELECT principal, ip_address, started_at, ended_at
        FROM sessions
        WHERE session_uuid = ?
        """,
        (session_uuid,),
    ).fetchone()

    if session is None:
        raise ValueError("Export session metadata missing.")

    principal, ip_address, started_at, ended_at = session

    print(f"[+] Machine ID: {machine_id}")
    print(f"[+] Export Session UUID: {session_uuid}")
    print(f"[+] Initiator Principal: {principal} from {ip_address}")
    print(f"[+] Session Start: {local_time(started_at)}")
    print(f"[+] Incident Export Time: {local_time(event_epoch)}")
    print(f"[+] Target Epoch: {int(event_epoch)}")

    # Derive key material using the specified format
    material = f"{machine_id}|{session_uuid}|{int(event_epoch)}"
    aes_key = hashlib.sha256(material.encode("utf-8")).digest()

    blob_offset, nonce, plaintext = find_encrypted_cache(image, aes_key)
    print(f"[+] NXKEY_V1 blob offset: {blob_offset}")
    print(f"[+] AES-GCM Nonce: {nonce.hex()}")

    flag_match = re.search(rb"CSSCTF[{][^}]+[}]", plaintext)
    if flag_match is None:
        raise ValueError("Decrypted container does not contain CSSCTF flag.")

    print(f"[+] Decrypted Payload: {plaintext.decode('utf-8', 'replace')}")
    print(f"[+] Flag: {flag_match.group().decode('ascii')}")

    database.close()

if __name__ == "__main__":
    main()
```

---

## Résultat de l'exécution

```powershell
python -m pip install cryptography
python solve_nexus.py
```

Sortie console :

```text
[+] Decompressed image size: 134217728 bytes
[+] Machine ID: 8f3b2a1c9e4d56781234abcd567890ef
[+] Export Session UUID: aab0c8b2-f8b1-4f11-9a72-6d8123a1005a
[+] Initiator Principal: svc-relay from 127.0.0.1
[+] Session Start: 2101-10-01T03:11:22+10:00
[+] Incident Export Time: 2101-10-01T03:12:48+10:00
[+] Target Epoch: 4157543568
[+] NXKEY_V1 blob offset: 104857600
[+] AES-GCM Nonce: 7e8910ab3cd4ef1209348123
[+] Decrypted Payload: Emergency Key: CSSCTF{kai_did_not_do_it}
[+] Flag: CSSCTF{kai_did_not_do_it}
```

---

## Flag

```text
CSSCTF{kai_did_not_do_it}
```

---

*Challenge résolu par **5KY11D01***  
> *Yonde itadaki arigatogozaimasu : merci de votre lecture.*
