---
title: "IPNET Cyberclub : hidden hidden hideden (Stéganographie)"
description: "Un flag en deux parties : l'une dans les métadonnées d'un JPEG, l'autre dissimulée avec steghide."
date: 2026-03-14 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{gg_f1rst_part_y0u_just_f1nd_th3_n3xt_5432}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge hidden hidden hideden

**hidden hidden hideden** présente une image JPEG, et le flag est en deux parties.

La commande `file` confirme le JPEG et révèle un champ **comment** dans les métadonnées, qui contient la premiere partie du flag :

```bash
file "hidden hidden hideden.jpg"
```

![Le champ comment dans la sortie de file](/assets/img/posts/ipnet-cyberclub/hidden-hidden-hideden/5409e2c8-83e5-490e-8ab0-11f4be4882ab.png)
{: .shadow .rounded-10 }

Reste la seconde partie. On suppose un fichier dissimulé par `steghide` et on bruteforce la passphrase avec `stegseek` et la wordlist `rockyou.txt` (issue de la fuite massive du site RockYou en 2009, très efficace pour les attaques par dictionnaire) :

```bash
stegseek --crack "hidden hidden hideden.jpg" --wordlist /home/elpidio/Bureau/rockyou.txt
```

![Bruteforce de la passphrase avec stegseek](/assets/img/posts/ipnet-cyberclub/hidden-hidden-hideden/capture_dcran_2026-03-14_134627.png)
{: .shadow .rounded-10 }

La passphrase est `badminton` ; le fichier `flag.txt` caché est extrait vers `hidden hidden hideden.jpg.out`. On le lit :

```bash
cat "hidden hidden hideden.jpg.out"
```

![Lecture du fichier extrait](/assets/img/posts/ipnet-cyberclub/hidden-hidden-hideden/capture_dcran_2026-03-14_134959.png)
{: .shadow .rounded-10 }

On obtient la seconde partie, d'où le flag complet.

**Flag :** `IPNET{gg_f1rst_part_y0u_just_f1nd_th3_n3xt_5432}`

## Comment se prémunir

La premiere partie était posée dans un champ `comment` que `file` affiche directement : beaucoup trop exposée. Et `badminton` est une passphrase triviale, cassée en quelques secondes par dictionnaire. Il faut une passphrase longue et aléatoire et, mieux encore, chiffrer le secret au lieu de le laisser en clair dans les métadonnées.

---

*Challenge résolu par **5KY11D01***
