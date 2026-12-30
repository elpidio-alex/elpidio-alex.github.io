---
title: "ESIG Tech Arena CTF 2026 : Z3r0 for Str1pp&d"
description: "Un flag présent dans les chaînes d'un binaire stripped."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, reverse]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | ESIG Tech Arena CTF 2026 |
| **Catégorie** | Reverse |
| **Équipe** | Chibrax2000 |
| **Flag** | `EthACTF{stripped_but_not_broken}` |
| **Résolu par** | **5KY11D01** |

---

Le challenge nous est présenté avec une archive Zip nommé GAN.zip avec la description **`Just a simple malware`** . On va onc extraire le contenu avec la commande **`unzip` ;** voici la sortie de la commande 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-zero-for-stripped/image_59.png)
{: .shadow .rounded-10 }

On remarque qu'il y a un fichier nommé **`04_stripped`** mis dans un dossier GAN

On se dirige dans le dossier GAN avec la commande **`cd` ;** puis on analyse le fichier avec la commande **`file` ;** voici la sortie

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-zero-for-stripped/image_60.png)
{: .shadow .rounded-10 }

Comme pour tous reverse, la première possibilité à exploitée est que le flag pourrait se retrouver en clair dans le binaire, ou Xoré, ou encrypter, ... bref, on va checker le binaire 

Pour ce faire, on va utiliser la commande **`strings`**  et on va rediriger sa sortie vers une commande **`grep`** à l'aide d'un pipe; au final on aura comme commande : 

```bash
 strings 04_stripped | grep CTF
```

Voici la sortie de cette commande : 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-zero-for-stripped/image_61.png)
{: .shadow .rounded-10 }

Donc le flag était directement dans le binire 

### **`EthACTF{stripped_but_not_broken}`**

> **Yonde itadaki arigatōgozaimasu.** 
>

---

*Challenge résolu par **5KY11D01***
