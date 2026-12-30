---
title: "IPNET Cyberclub : Find Me (Stéganographie)"
description: "Un PDF qui est en réalité un PNG, et un QR code lu en ligne de commande avec zbarimg."
date: 2026-03-06 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{a_qr_C0d_4lw4ys_h4s_s0m37h1n9_1n_17}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Find Me

**Find Me** est un challenge de stéganographie : on reçoit un fichier `Find_Me.pdf` et il faut y trouver l'information cachée.

On vérifie d'abord le type réel du fichier avec `file` :

```bash
file Find_Me.pdf
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_151425.png)
{: .shadow .rounded-10 }

Surprise : ce n'est pas un PDF mais une image **PNG**. D'où l'importance de toujours vérifier le type réel. On renomme le fichier avec `mv` :

```bash
mv Find_Me.pdf Find_Me.png
```

![Renommage avec mv](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_152150.png)
{: .shadow .rounded-10 }

On l'ouvre :

```bash
open Find_Me.png
```

![Ouverture de l'image](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_152613.png)
{: .shadow .rounded-10 }

C'est un QR code. Au lieu de le scanner au téléphone, on le lit en ligne de commande avec `zbarimg`, qui détecte et décode les codes-barres et QR codes d'une image :

```bash
zbarimg Find_Me.png
```

![Lecture du QR code avec zbarimg](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_153122.png)
{: .shadow .rounded-10 }

![Le flag dans la sortie](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_153312.png)
{: .shadow .rounded-10 }

Au milieu d'un texte en russe se cache le flag.

**Flag :** `IPNET{a_qr_C0d_4lw4ys_h4s_s0m37h1n9_1n_17}`

## Comment se prémunir

Changer l'extension ne protège rien : `file` révèle le vrai type en une seule commande. Et un QR code encode l'information, il ne la chiffre pas : n'importe quel lecteur la restitue. Pour un vrai secret, il faut chiffrer le contenu avant de l'encoder, et ne jamais se reposer sur un simple changement d'extension.

---

*Challenge résolu par **5KY11D01***
