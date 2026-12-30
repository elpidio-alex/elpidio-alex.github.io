---
title: "IPNET Cyberclub : reverse (Stéganographie)"
description: "Un fichier texte contient le hexdump d'un fichier audio, et l'audio contient du morse."
date: 2026-03-15 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{M0RS3ISV3RYUS3FUL}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge reverse

**reverse** est un challenge de stéganographie. On nous remet un fichier texte, `reverse.txt`, et la stéganographie étant l'art de cacher de l'information, l'objectif est de retrouver ce qui s'y cache.

Premier réflexe sur un challenge stegano : vérifier la vraie nature du fichier, car une extension peut mentir (un `document.pdf` peut en réalité être un exécutable). La commande `file` lit les *magic bytes* (la signature binaire) et donne le type réel :

```bash
file reverse.txt
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/reverse/capture_dcran_2026-03-15_175157.png)
{: .shadow .rounded-10 }

C'est bien un fichier texte. On l'affiche avec `cat` :

```bash
cat reverse.txt
```

![Contenu du fichier](/assets/img/posts/ipnet-cyberclub/reverse/capture_dcran_2026-03-15_175733.png)
{: .shadow .rounded-10 }

Le fichier contient en réalité le **hexdump** d'un autre fichier. Un hexdump est la représentation hexadécimale des octets bruts d'un fichier ; les caractères lisibles en marge trahissent souvent sa nature. Ici on repère `RIFF....WAVEfmt`, l'en-tête d'un fichier audio **.wav**.

Plutôt que de reconstruire le fichier à la main, on utilise **CyberChef** et son opération `From Hexdump` pour régénérer le binaire :

![CyberChef From Hexdump](/assets/img/posts/ipnet-cyberclub/reverse/capture_dcran_2026-03-15_180715.png)
{: .shadow .rounded-10 }

On sauvegarde le résultat :

![Sauvegarde du fichier reconstruit](/assets/img/posts/ipnet-cyberclub/reverse/image__1.png)
{: .shadow .rounded-10 }

À l'écoute dans **Audacity**, le son ressemble à du Morse :

![Lecture du fichier audio dans Audacity](/assets/img/posts/ipnet-cyberclub/reverse/image.png)
{: .shadow .rounded-10 }

Pour confirmer et décoder, on passe l'audio dans un décodeur Morse en ligne ([Boxentriq](https://www.boxentriq.com/alphabets/morse-audio-decoder)) :

![Décodeur Morse Boxentriq](/assets/img/posts/ipnet-cyberclub/reverse/image__2.png)
{: .shadow .rounded-10 }

![Résultat du décodage Morse](/assets/img/posts/ipnet-cyberclub/reverse/image_1.png)
{: .shadow .rounded-10 }

Le texte décodé est le corps du flag ; la description du challenge précise le format à lui donner :

![Format du flag dans la description](/assets/img/posts/ipnet-cyberclub/reverse/image_2.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{M0RS3ISV3RYUS3FUL}`

## Comment se prémunir

L'information n'était pas chiffrée, seulement encodée (hexdump, puis Morse) : chaque couche se défait avec un outil public. Pour protéger un vrai secret, il faut le chiffrer avec un algorithme solide et une clé qui ne voyage pas avec le fichier. On peut aussi fragmenter le message et chiffrer chaque fragment séparément, pour qu'aucune couche d'encodage seule ne révèle le tout.

---

*Challenge résolu par **5KY11D01***
