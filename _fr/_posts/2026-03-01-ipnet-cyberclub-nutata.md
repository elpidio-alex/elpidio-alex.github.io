---
title: "IPNET Cyberclub : Nutata (Stéganographie)"
description: "Un fichier audio dont le flag est écrit dans le spectrogramme, visible avec Audacity."
date: 2026-03-01 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie (audio) |
| **Flag** | `IPNET{gg_n3t}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Nutata

**Nutata** présente un fichier audio, `nutata.wav`.

La commande `file` confirme qu'il s'agit bien d'un fichier audio :

```bash
file nutata.wav
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/nutata/image.png)
{: .shadow .rounded-10 }

Réflexe en forensic audio : ouvrir le fichier dans **Audacity** et examiner son **spectrogramme**. Un spectrogramme est la représentation visuelle des fréquences d'un signal dans le temps ; c'est un endroit classique pour cacher un dessin ou du texte. On active la vue spectrogramme :

![Le flag dans le spectrogramme](/assets/img/posts/ipnet-cyberclub/nutata/image_1.png)
{: .shadow .rounded-10 }

Le flag est écrit directement dans le spectre.

**Flag :** `IPNET{gg_n3t}`

## Comment se prémunir

Un message peint dans le spectrogramme devient visible dès qu'on ouvre la bonne vue. Pour protéger l'information, il faut la chiffrer avant de l'encoder dans le signal audio.

---

*Challenge résolu par **5KY11D01***
