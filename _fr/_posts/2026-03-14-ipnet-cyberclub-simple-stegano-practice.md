---
title: "IPNET Cyberclub : simple_stegano_practice (Stéganographie)"
description: "La passphrase steghide était dans le champ commentaire des métadonnées de l'image."
date: 2026-03-14 12:10:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{y34h_y0u_4re_4_sm4r7_h4ck3r_!}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge simple_stegano_practice

**simple_stegano_practice** présente une image JPEG.

La commande `file` confirme le JPEG et montre un champ **comment** qui ressemble à une passphrase :

```bash
file simple_stegano_practice.jpg
```

![Le champ comment dans la sortie de file](/assets/img/posts/ipnet-cyberclub/simple-stegano-practice/capture_dcran_2026-03-14_140247.png)
{: .shadow .rounded-10 }

On tente ce commentaire comme passphrase avec `steghide`, l'outil classique pour cacher un fichier dans un JPEG :

```bash
steghide extract -sf simple_stegano_practice.jpg
```

![Extraction avec steghide](/assets/img/posts/ipnet-cyberclub/simple-stegano-practice/capture_dcran_2026-03-14_140823.png)
{: .shadow .rounded-10 }

`steghide` extrait un fichier `flag.txt`. On le lit :

```bash
cat flag.txt
```

![Lecture de flag.txt](/assets/img/posts/ipnet-cyberclub/simple-stegano-practice/capture_dcran_2026-03-14_141055.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{y34h_y0u_4re_4_sm4r7_h4ck3r_!}`

## Comment se prémunir

Laisser la passphrase dans le champ `comment` du fichier revient à laisser la clé sur la porte : `file` l'affiche immédiatement. La passphrase doit rester secrète et hors du fichier ; idéalement, le secret lui-même est chiffré séparément.

---

*Challenge résolu par **5KY11D01***
