---
title: "IPNET Cyberclub : l00K_AT_m3 (Stéganographie)"
description: "Quand rockyou ne suffit pas : essayer les autres wordlists de Kali pour ouvrir un JPEG protégé par steghide."
date: 2026-02-24 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{ALWAYS_check_THE_ORTHERS_wordlIST}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge l00K_AT_m3

**l00K_AT_m3** présente une image JPEG.

La commande `file` confirme le JPEG :

```bash
file l00K_AT_m3.jpg
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/1726959f-0d96-4fbf-8166-1a52035a6d7e.png)
{: .shadow .rounded-10 }

`stegseek --seed` confirme qu'un fichier a bien été caché avec `steghide` :

```bash
stegseek --seed l00K_AT_m3.jpg
```

![Vérification avec stegseek --seed](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/ac86bd78-76e0-4ce2-b21d-10927c06c34d.png)
{: .shadow .rounded-10 }

On tente la wordlist classique `rockyou.txt`, mais aucune passphrase n'est trouvée :

```bash
stegseek l00K_AT_m3.jpg /usr/share/wordlists/rockyou.txt
```

![Echec avec rockyou](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/d9bb31f9-3820-4aed-ae6b-2574f8a1663f.png)
{: .shadow .rounded-10 }

rockyou n'est pas la seule wordlist de Kali. On liste les autres :

```bash
ls /usr/share/wordlists
```

![Wordlists disponibles sur Kali](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/capture_dcran_2026-02-24_104923.png)
{: .shadow .rounded-10 }

On les essaie une à une. `dnsmap.txt` échoue :

```bash
stegseek l00K_AT_m3.jpg /usr/share/wordlists/dnsmap.txt
```

![Echec avec dnsmap](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/9218d13b-67c0-4203-bb24-009c2ecb90df.png)
{: .shadow .rounded-10 }

`fasttrack.txt` trouve la passphrase `sqlsql` et extrait `flag.txt` vers `l00K_AT_m3.jpg.out` :

```bash
stegseek l00K_AT_m3.jpg /usr/share/wordlists/fasttrack.txt
```

![Succès avec fasttrack](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/8c84b1c5-085e-4d8d-9685-a3fee4dfd336.png)
{: .shadow .rounded-10 }

On lit le fichier extrait :

```bash
cat l00K_AT_m3.jpg.out
```

![Lecture du flag](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/f0568873-766c-4a57-bf7a-996d10341956.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{ALWAYS_check_THE_ORTHERS_wordlIST}`

## Comment se prémunir

La passphrase `sqlsql` est courte et figure dans une wordlist publique de Kali : il suffisait d'essayer les dictionnaires au-delà de rockyou. Une passphrase longue et aléatoire, absente de toute wordlist, est la seule vraie protection.

---

*Challenge résolu par **5KY11D01***
