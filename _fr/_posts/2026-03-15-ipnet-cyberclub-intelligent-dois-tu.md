---
title: "IPNET Cyberclub : Intelligent dois-tu (Stéganographie)"
description: "Un QR code dissimulé dans les plans de bits d'un PNG, révélé avec StegSolve."
date: 2026-03-15 12:30:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{qr_c0d3_is_v3rry_us3full_625465}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Intelligent dois-tu

**Intelligent dois-tu** présente une image PNG, `intelligent_dois_tu_!.png`.

La commande `file` confirme le PNG :

```bash
file "intelligent_dois_tu_!.png"
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/intelligent-dois-tu/capture_dcran_2026-03-15_185839.png)
{: .shadow .rounded-10 }

Le fichier est lourd (environ 4,5 Mo). Une analyse forensique en ligne ([Forensically](https://29a.ch/photo-forensics/)) laisse déjà deviner un QR code dissimulé dans l'image. Pour le faire ressortir proprement, on ouvre l'image dans **StegSolve** et on parcourt les plans de bits :

![QR code révélé dans StegSolve](/assets/img/posts/ipnet-cyberclub/intelligent-dois-tu/image.png)
{: .shadow .rounded-10 }

Le QR code apparait. On le scanne pour obtenir le flag :

![Le flag après lecture du QR code](/assets/img/posts/ipnet-cyberclub/intelligent-dois-tu/6cd2f22a-b5a3-44d0-9535-8dea68b6b2d0.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{qr_c0d3_is_v3rry_us3full_625465}`

## Comment se prémunir

Le QR code encode l'information, il ne la chiffre pas : une fois révélé, il se lit en un scan. Il faut chiffrer le contenu du QR code avant de le dissimuler, pour qu'un simple scan ne suffise pas.

---

*Challenge résolu par **5KY11D01***
