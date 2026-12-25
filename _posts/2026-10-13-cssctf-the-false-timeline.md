---
title: "CSSCTF 2026: The False Timeline (Forensics)"
date: 2026-10-13 14:15:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, forensics, dfir, incident-response, sqlite, timestomping, aes-gcm]
image:
  path: /assets/img/posts/cssctf/the-false-timeline-challenge.png
  alt: CSSCTF The False Timeline Challenge Card
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Category** | Digital Forensics and Incident Response (DFIR) |
| **Difficulty** | Intermediate (66 points, 435 solves) |
| **Artifact** | `nexus_relay (1).img.xz` (23 KB compressed, ~128 MB decompressed) |
| **Flag** | `CSSCTF{kai_did_not_do_it}` |
| **Solved By** | **5KY11D01** |

---

## Challenge Description

> *"Nexus Incident Response recovered a filesystem image from Relay NX-17 after an unauthorised emergency key export. Investigators concluded that Relay Administrator KAI-7 performed the export at approximately 03:17.*  
>  
> *There is one problem. KAI-7 had already disconnected. Someone wanted the investigation to end there.*  
>  
> *Reconstruct the true incident timeline and recover the stolen emergency access key. Flag format: `CSSCTF{...}`"*

![The False Timeline Challenge Overview](/assets/img/posts/cssctf/the-false-timeline-challenge.png){: .shadow .rounded-10 }

---

## TL;DR: The Investigation in a Nutshell

The apparent evidence accusing Administrator KAI-7 was intentionally fabricated.

1. **The Deception:** The application log (`relay.log`) claims KAI-7 initiated and completed the export at `03:17:03`.
2. **The Contradiction:** Cross-referencing `auth.log` and SQLite metadata demonstrates KAI-7 had already terminated their SSH session and disconnected at `03:05:41 UTC+10`.
3. **The Real Culprit:** System audit logs (`audit.log`) and SQLite job tables show that service account `svc-relay` (UID 998) executed `nx-export --emergency` at `03:12:48.045`.
4. **Anti-Forensics:** At `03:15:12.500`, `svc-relay` ran `touch -r` against the key cache (`.ekey-cache`) to mimic the timestamp of `/etc/machine-id`.
5. **Decryption:** Feeding the true session parameters (`machine_id`, `svc-relay` session UUID, and export epoch) into SHA-256 derives the AES-256-GCM key and decrypts the emergency key blob.

---

## Forensic Artifacts Identified

Decompressing the 23 KB XZ archive yields a 128 MB raw filesystem image. Carving and inspecting readable strings uncovers:

* **exporter.py:** The script responsible for emergency exports, revealing the AES-256-GCM key derivation function.
* **metadata.db:** An embedded SQLite database storing audit history for active sessions and completed jobs.
* **Log files:** `auth.log`, `audit.log`, and `relay.log`.
* **.ekey-cache:** The encrypted key container prefixed with the magic bytes `NXKEY_V1`.
* **machine-id:** The system identifier (`8f3b2a1c9e4d56781234abcd567890ef`).

---

## Reconstructing the True Incident Timeline

All timestamps below are normalized to Relay NX-17 local time (**UTC+10**):

| Local Time (UTC+10) | Evidence Source | Forensic Significance |
|:---|:---|:---|
| **02:52:11** | `auth.log` | Administrator KAI-7 logs in via SSH from IP `10.5.21.99`. |
| **02:55:01 - 02:55:05** | `auth.log` | KAI-7 executes routine relay health checks. |
| **03:05:41** | `auth.log` and `metadata.db` | KAI-7 terminates the SSH session. The session is closed in SQLite. |
| **03:10:02** | `auth.log` | User `root` opens a new session for service account `svc-relay`. |
| **03:11:22** | `metadata.db` and `audit.log` | A local session starts under `svc-relay`. |
| **03:12:48.045** | `audit.log` and `metadata.db` | `nx-export --emergency` is executed by UID 998 (`svc-relay`). SQLite records the export job at this exact epoch (`4157543568`). |
| **03:15:12.500** | `audit.log` | `svc-relay` executes `touch -r` on `.ekey-cache` to timestomp the file modified date. |
| **03:17:03 - 03:17:04** | `relay.log` | Fabricated log entries claim KAI-7 executed the export. Contradicted by audit and SQLite records. |

### Why KAI-7 Was Framed
The file `relay.log` is an easily spoofable application-level log that claimed KAI-7 made the request at 03:17:03. However, kernel audit records (`audit.log`) and transactional database entries (`metadata.db`) both corroborate that:
- KAI-7 was already logged off 12 minutes prior (at 03:05:41).
- The process was launched by UID 998 (`svc-relay`).
- The actual execution occurred at 03:12:48.045.

---

## Cryptographic Key Derivation

From our inspection of `exporter.py`, the AES key is computed using SHA-256 over three delimited parameters:

```text
AES Key = SHA256(machine_id + "|" + session_uuid + "|" + str(event_epoch))
```

Using the true forensic values recovered from `metadata.db` for the real export event:

| Parameter | Value |
|:---|:---|
| **machine_id** | `8f3b2a1c9e4d56781234abcd567890ef` |
| **session_uuid** | `aab0c8b2-f8b1-4f11-9a72-6d8123a1005a` |
| **event_epoch** | `4157543568` (corresponds to 03:12:48 UTC+10) |

The concatenated input string is:

```text
8f3b2a1c9e4d56781234abcd567890ef|aab0c8b2-f8b1-4f11-9a72-6d8123a1005a|4157543568
```

Hashing this string with SHA-256 produces the 32-byte key. 

The encrypted cache blob layout in `.ekey-cache` consists of:
1. **Magic Header:** `NXKEY_V1` (8 bytes)
2. **Initialization Vector (Nonce):** 12 bytes
3. **Payload:** Ciphertext followed by a 16-byte GCM authentication tag

Decrypting with AES-256-GCM successfully yields the plaintext access key.

---

## Automated Solution Script (solve_nexus.py)

The script below decompresses the image in memory, carves the embedded SQLite database, extracts the genuine job and session metadata, derives the AES-256 key, and decrypts the cache.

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

## Execution Output

```powershell
python -m pip install cryptography
python solve_nexus.py
```

Console output:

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

*Challenge solved by **5KY11D01***  
> *Yonde itadaki arigatogozaimasu: Thank you for reading.*
