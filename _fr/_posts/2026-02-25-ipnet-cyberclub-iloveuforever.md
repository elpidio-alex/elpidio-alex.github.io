---
title: "IPNET Cyberclub : Iloveuforever (Stéganographie)"
description: "Aucune wordlist ne marche : la passphrase steghide était dans les chaînes lisibles de l'image."
date: 2026-02-25 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{easyyy_right_??}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Iloveuforever

**Iloveuforever** est livré sous forme d'archive zip. On la décompresse :

```bash
unzip iloveuforever.zip
```

![Décompression de l'archive](/assets/img/posts/ipnet-cyberclub/iloveuforever/003df8da-b2ed-4858-a576-df5799a14ff4.png)
{: .shadow .rounded-10 }

Le fichier `iloveuforever.jpg` en sort. On confirme le type :

```bash
file iloveuforever.jpg
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/iloveuforever/c6e5aa20-992b-4806-a3b3-e3f48c0160f2.png)
{: .shadow .rounded-10 }

`stegseek --seed` confirme qu'un fichier a bien été caché avec `steghide` :

```bash
stegseek --seed iloveuforever.jpg
```

![Vérification avec stegseek --seed](/assets/img/posts/ipnet-cyberclub/iloveuforever/capture_dcran_2026-02-25_233544.png)
{: .shadow .rounded-10 }

rockyou ne donne rien ; on enchaine alors les autres wordlists natives de Kali (`dnsmap`, `fasttrack`, `john.lst`, `nmap.lst`, `sqlmap`, `wifite`), toutes sans succès :

```bash
stegseek iloveuforever.jpg /usr/share/wordlists/rockyou.txt
```

![Echec des wordlists classiques](/assets/img/posts/ipnet-cyberclub/iloveuforever/b989b165-da5e-4e28-bce7-17441f533962.png)
{: .shadow .rounded-10 }

La passphrase n'est donc pas dans un dictionnaire : elle est peut-être cachée ailleurs dans le fichier. On regarde d'abord les métadonnées avec `exiftool` (rien d'anormal) :

```bash
exiftool iloveuforever.jpg
```

![Métadonnées avec exiftool](/assets/img/posts/ipnet-cyberclub/iloveuforever/76c82b59-1bbe-4584-85e7-ec2b898cd52d.png)
{: .shadow .rounded-10 }

Puis on extrait les chaines lisibles avec `strings` :

```bash
strings iloveuforever.jpg
```

![Sortie de strings](/assets/img/posts/ipnet-cyberclub/iloveuforever/capture_dcran_2026-02-25_235435.png)
{: .shadow .rounded-10 }

Une ligne détonne au milieu des chaines d'une image : `iloveuforevermyvalentine`.

![La chaine suspecte](/assets/img/posts/ipnet-cyberclub/iloveuforever/capture_dcran_2026-02-25_235615.png)
{: .shadow .rounded-10 }

On l'essaie comme passphrase avec `steghide` :

```bash
steghide extract -sf iloveuforever.jpg
```

![Extraction avec steghide](/assets/img/posts/ipnet-cyberclub/iloveuforever/1efbb105-82f5-4991-bf08-48a5ed28ecf2.png)
{: .shadow .rounded-10 }

C'était bien la passphrase ; `steghide` extrait `flag.txt`. On le lit :

```bash
cat flag.txt
```

![Lecture du flag](/assets/img/posts/ipnet-cyberclub/iloveuforever/e81c966d-7424-4167-97fd-e95f1b64ed64.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{easyyy_right_??}`

## Comment se prémunir

La passphrase avait été insérée en clair dans les chaines lisibles du fichier (via un `echo`), donc `strings` la révèle. Il ne faut jamais laisser la passphrase dans le fichier ; et si on y tient, au minimum la chiffrer, même si cela ne fait que ralentir un analyste.

---

*Challenge résolu par **5KY11D01***
