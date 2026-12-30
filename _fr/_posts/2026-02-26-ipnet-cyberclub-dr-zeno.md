---
title: "IPNET Cyberclub : Dr Zeno (Stéganographie)"
description: "Construire une wordlist sur mesure avec crunch à partir d'un indice, puis casser la passphrase steghide."
date: 2026-02-26 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{dUmps73r_d1v1nG_&&_w0rdl1sT_c4N_H3lp_y0u_t0_r3tri3v3_p4ssssw0r$$D}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Dr Zeno

**Dr Zeno** est un challenge de stéganographie livré sous forme d'archive zip.

On décompresse l'archive :

```bash
unzip "Dr. Zeno.zip"
```

![Décompression de l'archive](/assets/img/posts/ipnet-cyberclub/dr-zeno/186ce282-46dc-43ce-a117-a2200bae125a.png)
{: .shadow .rounded-10 }

Le fichier `Dr Zeno.jpg` en sort. On le renomme pour éviter l'espace dans le nom :

```bash
mv "Dr. Zeno.jpg" zeno.jpg
```

![Renommage du fichier](/assets/img/posts/ipnet-cyberclub/dr-zeno/758c5398-ed82-4222-96bb-0291d653a5e7.png)
{: .shadow .rounded-10 }

On vérifie le type réel :

```bash
file zeno.jpg
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/dr-zeno/0ca3bde6-0106-47f9-b203-75519b6b25fb.png)
{: .shadow .rounded-10 }

C'est un JPEG. On vérifie qu'un fichier y est bien dissimulé par `steghide` avec `stegseek --seed` :

```bash
stegseek --seed zeno.jpg
```

![Vérification avec stegseek --seed](/assets/img/posts/ipnet-cyberclub/dr-zeno/55b6e0bd-0a42-4069-8d84-b73e8bf8fb22.png)
{: .shadow .rounded-10 }

Une graine est trouvée : un fichier a bien été caché. Plutôt que de tester des wordlists à l'aveugle, la description du challenge donne une piste précise sur la passphrase :

![Indice fourni par la description](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_002310.png)
{: .shadow .rounded-10 }

On construit alors une wordlist sur mesure avec `crunch`, qui génère toutes les combinaisons de 6 à 7 caractères sur l'alphabet indiqué :

```bash
crunch 6 7 '!#$&-0345_degotz9' -o dump.txt
```

![Génération de la wordlist avec crunch](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_002922.png)
{: .shadow .rounded-10 }

On lance `stegseek` avec ce dictionnaire ciblé :

```bash
stegseek zeno.jpg dump.txt
```

![Cassage avec la wordlist sur mesure](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_003302.png)
{: .shadow .rounded-10 }

La passphrase est `33333-e` ; le fichier `pass.txt` est extrait vers `zeno.jpg.out`. On le lit :

```bash
cat zeno.jpg.out
```

![Lecture du fichier extrait](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_003537.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{dUmps73r_d1v1nG_&&_w0rdl1sT_c4N_H3lp_y0u_t0_r3tri3v3_p4ssssw0r$$D}`

## Comment se prémunir

La passphrase, pourtant non triviale, suivait un schéma décrit dans l'énoncé, ce qui a permis de générer une wordlist ciblée avec crunch. Une passphrase réellement aléatoire et longue, hors de tout schéma devinable, résiste bien mieux à ce type d'attaque.

---

*Challenge résolu par **5KY11D01***
