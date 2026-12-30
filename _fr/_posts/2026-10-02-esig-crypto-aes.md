---
title: "ESIG Tech Arena CTF 2026 : Crypto AES"
description: "Une clé AES dérivée du MD5 d'un mot du dictionnaire, en mode ECB."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, crypto]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | ESIG Tech Arena CTF 2026 |
| **Catégorie** | Cryptographie |
| **Équipe** | Chibrax2000 |
| **Flag** | `ESIGctf{3cb_m0d3_f41ls}` |
| **Résolu par** | **5KY11D01** |

---

Ce challenge nous donne une archive **`crypto-aes.zip` ,** on va donc désarchiver tout ça avec la commande **`unzip` ; on obtient:** 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_50.png)
{: .shadow .rounded-10 }

On remarque 2 fichiers : **`hint.txt`** et **`message.enc` ;** on va les lires avec la commande **`cat` :**

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_51.png)
{: .shadow .rounded-10 }

Le hint est très explicite, on peut donc rechercher directement le mot de passe 

Cette commande permet de filtrer rockyou :

```bash
grep -E '^foo[a-zA-Z]{5}$' /usr/share/wordlists/rockyou.txt
```

Voici la sortie:

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_52.png)
{: .shadow .rounded-10 }

Dans tous ce qu'on a, ce qui est de type "Très fréquent"; c'est football
Donc on va partir avec ça comme option pour le moment:

Maintenant, on suppose que la clé AES est dérivée en prenant le hash MD5 du mot de passe (hypothèse courante dans ce genre de challenge), dans la pluspart des chall, c'est toujours ça .

On va donc sur 

[MD5](https://www.dcode.fr/hash-md5)

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_53.png)
{: .shadow .rounded-10 }

**1- La couleur verte :** on écrit football là bas

**2- La couleur orange:** on clique sur chiffrer

**3- la couleur violète:** on obtient notre hash MD5

Maintenant, on se dirige sur mon outil préféré : cyberchef 

[CyberChef](https://gchq.github.io/CyberChef/)

**1-** On choisi AES Decrypt 

**2-** On charge le fichier message.enc en input

**3-** On met le hash MD5 de football au niveau de la clé

**4-** On choisi le mode ECB

**5-** On met le vecteur IV à 0

**6-** On met Input et Output sur raw

Puis on a le résultat : 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-aes/image_54.png)
{: .shadow .rounded-10 }

Le flag ce fait voir : ESIGctf{3cb_m0d3_f41ls}

### `ESIGctf{3cb_m0d3_f41ls}`

> **Yonde itadaki arigatōgozaimasu.** 
>

---

*Challenge résolu par **5KY11D01***
