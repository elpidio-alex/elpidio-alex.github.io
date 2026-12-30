---
title: "IPNET Cyberclub : Gnɔŋou (Stéganographie)"
description: "Pas de steghide cette fois : un document Word embarqué dans une image, retrouvé avec strings et binwalk."
date: 2026-02-28 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{1_w4nt_to_s33_w0m4n_1n_cyber_77654}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Gnɔŋou

**Gnɔŋou** est un challenge de stéganographie. On nous remet une image, `Gnonou.jpg`, et il faut y retrouver l'information cachée.

On vérifie d'abord la nature réelle du fichier avec `file`, qui lit les *magic bytes* (la signature binaire) :

```bash
file Gnonou.jpg
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_192419.png)
{: .shadow .rounded-10 }

C'est bien une image JPEG. Pour cacher des données dans un JPEG, l'outil classique est `steghide`, protégé par une passphrase. `stegseek` automatise le bruteforce de cette passphrase, et son option `--seed` permet surtout de vérifier si un fichier a bien été dissimulé avec `steghide` :

```bash
stegseek --seed Gnonou.jpg
```

![Vérification avec stegseek --seed](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_192708.png)
{: .shadow .rounded-10 }

Aucune graine trouvée : rien n'a été caché via `steghide`. On change d'approche avec `strings`, qui extrait les chaines lisibles d'un binaire :

```bash
strings Gnonou.jpg
```

![Sortie de strings, partie 1](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_192954.png)
{: .shadow .rounded-10 }

![Sortie de strings, partie 2](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_193410.png)
{: .shadow .rounded-10 }

La dernière ligne mentionne un fichier **.docx** (un document Word), signe qu'un autre fichier est embarqué. On le confirme et on l'extrait avec `binwalk` (l'option `-e` extrait automatiquement les fichiers détectés) :

```bash
binwalk -e Gnonou.jpg
```

![Extraction avec binwalk](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_193927.png)
{: .shadow .rounded-10 }

Une archive zip est extraite. On liste le contenu, puis on entre dans le dossier d'extraction :

```bash
ls
cd _Gnonou.jpg.extracted
ls
```

![Dossier d'extraction](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_194717.png)
{: .shadow .rounded-10 }

On y trouve le document `woman_in_cyber.docx`. Ouvert dans Word, il ne montre qu'un paragraphe en latin :

![Ouverture du document Word](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_195024.png)
{: .shadow .rounded-10 }

En sélectionnant tout le texte (`Ctrl + A`), un texte masqué (de la même couleur que le fond) apparait : le flag.

![Texte masqué révélé par Ctrl + A](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_195332.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{1_w4nt_to_s33_w0m4n_1n_cyber_77654}`

## Comment se prémunir

Deux faiblesses se cumulent : le texte était simplement masqué par sa couleur (un `Ctrl + A` le révèle), et le document était embarqué dans l'image sans chiffrement (binwalk l'extrait en une commande). Pour protéger réellement le secret, il faut le chiffrer avec un algorithme robuste plutôt que de compter sur une dissimulation visuelle.

---

*Challenge résolu par **5KY11D01***
