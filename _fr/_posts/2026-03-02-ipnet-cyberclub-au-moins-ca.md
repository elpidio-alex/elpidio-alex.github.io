---
title: "IPNET Cyberclub : Au moins ça (Stéganographie)"
description: "Un faux PNG, une passphrase trouvée dans rockyou, puis un flag encodé en Base64."
date: 2026-03-02 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{Jus73_P0ur_T3_d0nn3r_d3s_P01n7_Gr47u17s}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Au moins ça

**Au moins ça** fournit un fichier annoncé en `.png`.

La commande `file` révèle en réalité un **JPEG** ; on renomme donc le fichier en `.jpeg` :

```bash
file AuMoins_ça.png
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image.png)
{: .shadow .rounded-10 }

Pour un JPEG, l'outil de dissimulation classique est `steghide`. On vérifie d'abord qu'un fichier est bien caché avec `stegseek --seed` :

```bash
stegseek --seed AuMoins_ça.jpeg
```

![Vérification avec stegseek --seed](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_1.png)
{: .shadow .rounded-10 }

Une graine est trouvée : il y a bien un fichier caché. On bruteforce la passphrase avec `stegseek` et la wordlist `rockyou.txt` :

```bash
stegseek AuMoins_ça.jpeg /home/elpidio/Bureau/rockyou.txt
```

![Bruteforce de la passphrase](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_2.png)
{: .shadow .rounded-10 }

La passphrase est `kenichi` ; le fichier `flag.txt` est extrait vers `AuMoins_ça.jpeg.out`. On le lit :

```bash
cat AuMoins_ça.jpeg.out
```

![Contenu encodé en Base64](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_3.png)
{: .shadow .rounded-10 }

Le contenu est encodé ; les `==` finaux évoquent du Base64. On confirme le type d'encodage avec l'identificateur de dcode :

![Identification de l'encodage](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_4.png)
{: .shadow .rounded-10 }

C'est bien du Base64 ; on le décode :

![Décodage Base64 et flag](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_5.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{Jus73_P0ur_T3_d0nn3r_d3s_P01n7_Gr47u17s}`

## Comment se prémunir

La chaine n'était qu'encodée en Base64 (encodage réversible, pas un chiffrement), et la passphrase `kenichi` figure dans rockyou. Il faut une passphrase robuste et un vrai chiffrement du message, au lieu d'un simple encodage que n'importe qui inverse.

---

*Challenge résolu par **5KY11D01***
