---
title: "NCTF 2026 : Breach Investigation (forensics réseau)"
description: "Remonter une infection dans une capture réseau, du script téléchargé aux données exfiltrées."
date: 2026-11-30 09:00:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, forensics]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Forensics (réseau) |
| **Flag** | `NCTF{k3yl0gg3r_3xf1ltr4t10n_c00k13s}` |
| **Résolu par** | **5KY11D01** |

---

![Breach Investigation : aperçu](/assets/img/posts/nctf/nctf-forensics-breach-01-brief.svg){: .shadow .rounded-10 }


### Write-up de Breach Investigation

On fournit une capture réseau `nctf_breach_investigation.pcapng`. Scénario : un poste d'un hôtel est infecté ; un script téléchargé depuis un serveur de commande (C2) collecte discrètement des données et les exfiltre. Il faut retrouver le flag.

#### Outils

- Wireshark (ou `tshark` en ligne de commande), Python pour le décodage.

#### Reconnaissance

1. Ouvrir la capture dans Wireshark. 288 paquets. On regarde d'abord **Statistics -> Conversations** et **Statistics -> Protocol Hierarchy** : on voit du HTTP et beaucoup de DNS.
2. Suivre les flux HTTP (`Follow -> HTTP Stream`). On repère :
   - un `GET /keylogger.py` : la victime (`192.168.1.50`) télécharge un script depuis le C2 `nctf-hotel.thm` (`192.168.1.100`) ;
   - de nombreux `GET /collect` avec un en-tête **`Cookie: nctf_data=<base64>`**.
3. Les **64 requêtes DNS** vers des domaines légitimes sont un **leurre** (du bruit destiné à masquer l'exfiltration réelle, qui passe par les cookies HTTP).

#### Compréhension du mécanisme

Le script `keylogger.py` récupéré dans la capture montre la logique d'exfiltration : chaque frappe clavier est **XORée** avec une clé, puis **encodée en base64**, et envoyée dans le cookie `nctf_data`. La clé est la concaténation de deux morceaux visibles dans le script : `NCTF2026S3cr3t` + `K3yL0gg3r!` = `NCTF2026S3cr3tK3yL0gg3r!`.

#### Exploitation (reconstruction)

On extrait tous les cookies `nctf_data=` (36 valeurs), on décode le base64, on XOR avec la clé, et on recolle les frappes dans l'ordre.

```python
import base64

key = b"NCTF2026S3cr3tK3yL0gg3r!"
# cookies = liste des valeurs base64 nctf_data=... dans l'ordre des paquets
cookies = [ ... ]  # extraites de la capture (tshark -Y http.cookie ...)

out = b""
for c in cookies:
    raw = base64.b64decode(c)
    out += bytes(b ^ key[j % len(key)] for j, b in enumerate(raw))
print(out.decode(errors="replace"))
```

Extraction des cookies en ligne de commande :

```bash
tshark -r nctf_breach_investigation.pcapng -Y 'http.cookie' \
  -T fields -e http.cookie | sed -n 's/.*nctf_data=//p'
```

En recollant les frappes décodées, on lit le flag tapé par la victime.

#### La logique derrière le challenge

Ce challenge illustre une technique réelle d'exfiltration « bas bruit » : plutôt que d'ouvrir une connexion suspecte, le malware réutilise un canal parfaitement banal (des requêtes HTTP avec cookies) pour sortir les données petit à petit. Le flot massif de requêtes DNS vers des domaines légitimes sert de **leurre** : l'analyste pressé perd du temps à les examiner alors que l'information utile est ailleurs. La « crypto » employée (XOR avec une clé fixe plus base64) n'apporte aucune sécurité réelle : c'est juste de l'**obfuscation**, mais elle suffit à échapper à une lecture en clair. Le cœur du challenge est donc méthodologique : savoir trier les protocoles, repérer le canal anormal (le cookie qui change à chaque requête) et retrouver la clé directement dans l'artefact (le script téléchargé).

#### Comment se défendre

Côté défense, il faut surveiller les **anomalies comportementales** plutôt que les seules signatures : un poste qui émet des centaines de cookies à forte entropie vers un domaine jamais vu est détectable par un IDS/NDR et par des règles de DLP (Data Loss Prevention). On segmente le réseau (le poste invité d'un hôtel ne devrait pas joindre librement Internet), on force le trafic sortant via un proxy qui journalise et inspecte les en-têtes HTTP, et on bloque le DNS/HTTP vers des domaines non catégorisés. Enfin, l'exécution de scripts téléchargés (`keylogger.py`) doit être empêchée par de l'allow-listing d'applications et la journalisation des processus (EDR), de sorte que le téléchargement du C2 déclenche une alerte avant même l'exfiltration.


![Breach Investigation : exécution](/assets/img/posts/nctf/nctf-forensics-breach-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
