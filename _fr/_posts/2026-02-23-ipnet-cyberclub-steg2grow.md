---
title: "IPNET Cyberclub : Steg2grow (Stéganographie)"
description: "Un fichier caché dans un JPEG avec steghide, et une passphrase vide : stegseek l'extrait du premier coup."
date: 2026-02-23 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{U_catch_m3_suBMIT_7HEFLAGTOGETURPOINT}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Steg2grow

**Steg2grow** présente une image JPEG.

La commande `file` confirme le JPEG :

```bash
file steg2grow.jpg
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/steg2grow/cce9c2b4-049a-4429-9dde-22d57703fcc8.png)
{: .shadow .rounded-10 }

`stegseek --seed` confirme qu'un fichier a bien été caché avec `steghide` :

```bash
stegseek --seed steg2grow.jpg
```

![Vérification avec stegseek --seed](/assets/img/posts/ipnet-cyberclub/steg2grow/c274c41e-a7be-44c1-a32d-8007fe29a70f.png)
{: .shadow .rounded-10 }

On lance `stegseek` avec `rockyou.txt`. L'outil extrait le fichier caché : la passphrase était en fait **vide** (fichier protégé sans mot de passe) :

```bash
stegseek steg2grow.jpg rockyou.txt
```

![Extraction avec stegseek](/assets/img/posts/ipnet-cyberclub/steg2grow/d5b434d3-e576-4d1c-8b43-06d8e1bef4b0.png)
{: .shadow .rounded-10 }

Le fichier `flag.txt` est extrait vers `steg2grow.jpg.out`. On le lit :

```bash
cat steg2grow.jpg.out
```

![Lecture du flag](/assets/img/posts/ipnet-cyberclub/steg2grow/1514570e-06ed-4b05-acdc-df7cca2a2575.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{U_catch_m3_suBMIT_7HEFLAGTOGETURPOINT}`

## Comment se prémunir

Le fichier avait été dissimulé avec une passphrase vide : n'importe quel essai l'extrait immédiatement. Il faut toujours protéger le contenu caché par une passphrase robuste, et idéalement chiffrer le secret lui-même.

---

*Challenge résolu par **5KY11D01***
