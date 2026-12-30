---
title: "ESIG Tech Arena CTF 2026 : Crypto warm-up"
description: "Du Base64 imbriqué, c'est de l'encodage, pas du chiffrement."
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
| **Flag** | `ESIGctf{b4s3_64_fun}` |
| **Résolu par** | **5KY11D01** |

---

Ce chall crypto se présente comme suit : 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-warmup/image_47.png)
{: .shadow .rounded-10 }

Donc on va désarchiver le fichier crypto_warmup.zip avec la commande unzip et on va y trouver un fichier **`message.txt`**; on va ensuite lire ce dernier avec la commande `cat`

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-warmup/image_48.png)
{: .shadow .rounded-10 }

On va donc décoder ce message qui est à vu d'oeil du base64, on fait donc echo de ce texte qu'on va piper avec base64 -d

On remarquera que ça donne encore du base64 et celà deux(2) fois de suite 

Donc, on le décodera un total de 3 fois avant de trouver le flag

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-crypto-warmup/image_49.png)
{: .shadow .rounded-10 }

### **`ESIGctf{b4s3_64_fun}`**

> **Yonde itadaki arigatōgozaimasu.** 
>

---

*Challenge résolu par **5KY11D01***
