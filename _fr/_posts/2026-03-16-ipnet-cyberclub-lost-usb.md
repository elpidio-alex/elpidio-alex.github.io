---
title: "IPNET Cyberclub : LOST USB (Stéganographie et Forensics)"
description: "Explorer l'image forensique d'une clé USB avec FTK Imager pour retrouver ce qu'elle cachait."
date: 2026-03-16 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano, forensics]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie et Forensics |
| **Flag** | `NCTF{nEVER_Forg3t_AI_isnotapasswordMANAGER_wwwL}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge LOST USB

**LOST USB** mêle forensics et stéganographie. L'énoncé pose un scénario : un homme est mort dans des circonstances inexpliquées et, lors de la perquisition, une clé USB a été retrouvée dans sa main. Il avait peut-être quelque chose à révéler. On nous fournit une image forensique de la clé, `USB.ad1`.

On commence par vérifier le type du fichier :

```bash
file USB.ad1
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/lost-usb/image.png)
{: .shadow .rounded-10 }

Rien d'exploitable directement. On extrait les chaines lisibles avec `strings` :

```bash
strings USB.ad1
```

![Sortie de strings](/assets/img/posts/ipnet-cyberclub/lost-usb/image_1.png)
{: .shadow .rounded-10 }

Vers la fin, une ligne attire l'attention : elle mentionne `TheLastQuantumSearch.zip`.

![Mention d'une archive zip](/assets/img/posts/ipnet-cyberclub/lost-usb/image_2.png)
{: .shadow .rounded-10 }

Plutôt que de fouiller à l'aveugle, on monte l'image forensique avec **FTK Imager**, l'outil de référence pour explorer une preuve numérique en lecture seule. Il n'existe que pour Windows, mais on le fait tourner sur Kali via **Wine** :

```bash
sudo apt install -y wine
sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install wine32:i386 -y
wine --version
```

![Vérification de la version de Wine](/assets/img/posts/ipnet-cyberclub/lost-usb/image_3.png)
{: .shadow .rounded-10 }

Une fois FTK Imager installé, on monte `USB.ad1` et on parcourt l'arborescence :

![Arborescence de la clé dans FTK Imager](/assets/img/posts/ipnet-cyberclub/lost-usb/image_4.png)
{: .shadow .rounded-10 }

On y trouve l'archive chiffrée `TheLastQuantumSearch.zip`, quelques fichiers leurres, et un dossier `my day`. L'archive demande un mot de passe. On le casse avec **John the Ripper** : on convertit d'abord le zip en hash, puis on applique `rockyou.txt` :

```bash
zip2john TheLastQuantumSearch.zip > hash
```

![Conversion du zip en hash](/assets/img/posts/ipnet-cyberclub/lost-usb/image_5.png)
{: .shadow .rounded-10 }

```bash
john hash --wordlist=/usr/share/wordlists/rockyou.txt
```

![Cassage du mot de passe avec John](/assets/img/posts/ipnet-cyberclub/lost-usb/image_6.png)
{: .shadow .rounded-10 }

Le mot de passe est `volleyball`. On décompresse l'archive et on y trouve un fichier texte :

![Fichier extrait de l'archive](/assets/img/posts/ipnet-cyberclub/lost-usb/image_7.png)
{: .shadow .rounded-10 }

Un indice relie les initiales de la victime (G. R. O. K.) au nom **GROK** : le contenu du fichier est en réalité l'identifiant d'une conversation partagée avec l'IA Grok. On ouvre la conversation, dont la fin contient un texte chiffré :

![Fin de la conversation Grok](/assets/img/posts/ipnet-cyberclub/lost-usb/image_8.png)
{: .shadow .rounded-10 }

On passe ce texte dans CyberChef (mode bruteforce des recettes) et on en tire la seule phrase lisible du lot :

![Déchiffrement dans CyberChef](/assets/img/posts/ipnet-cyberclub/lost-usb/image_9.png)
{: .shadow .rounded-10 }

On revient au dossier `my day`, jusque-là ignoré. On compare la taille des fichiers :

```bash
ls -la
```

![Taille des fichiers du dossier my day](/assets/img/posts/ipnet-cyberclub/lost-usb/image_10.png)
{: .shadow .rounded-10 }

Tous les fichiers pèsent entre 740 et 820 octets, sauf `Day_72.txt` qui dépasse 1300. On l'ouvre :

```bash
cat Day_72.txt
```

![Contenu de Day_72.txt](/assets/img/posts/ipnet-cyberclub/lost-usb/image_11.png)
{: .shadow .rounded-10 }

Le fichier contient un surplus d'espaces en fin de ligne : la signature de **stegsnow**, qui cache un message dans les espaces et tabulations invisibles. On tente l'extraction sans clé (option `-C`), sans résultat :

```bash
stegsnow -C Day_72.txt
```

![Extraction stegsnow sans clé](/assets/img/posts/ipnet-cyberclub/lost-usb/image_12.png)
{: .shadow .rounded-10 }

On réutilise alors la phrase obtenue dans la conversation Grok comme clé :

```bash
stegsnow -C -p 'groK_ai_IS_n0ts4f3_DUde!' Day_72.txt
```

![Le flag extrait avec stegsnow](/assets/img/posts/ipnet-cyberclub/lost-usb/image_13.png)
{: .shadow .rounded-10 }

Le flag apparait enfin.

**Flag :** `NCTF{nEVER_Forg3t_AI_isnotapasswordMANAGER_wwwL}`

## Comment se prémunir

Ce challenge enchaine plusieurs faiblesses : un mot de passe d'archive présent dans rockyou (`volleyball`), une clé de déchiffrement laissée accessible dans une conversation en ligne, et un message caché par simples espaces de fin de ligne (stegsnow). La leçon tient dans le flag lui-même : une IA ou une conversation partagée n'est pas un coffre-fort. Les secrets doivent être chiffrés avec une vraie clé, conservés hors des canaux publics, et protégés par des mots de passe absents de toute wordlist.

---

*Challenge résolu par **5KY11D01***
