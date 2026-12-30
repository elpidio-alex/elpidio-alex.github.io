---
title: "ESIG Tech Arena CTF 2026 : P0n3y_P4r4mThi3f"
description: "Un fichier .bak exposé révélant un callback JSONP codé en dur."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, web]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | ESIG Tech Arena CTF 2026 |
| **Catégorie** | Web |
| **Équipe** | Chibrax2000 |
| **Points** | 300 |
| **Cible** | `https://cache-hard.ctf.esig.tg/` |
| **Flag** | `EthACTF{p4r4m_cl04k1ng_c4ch3_p01s0n_h4rd_300pts}` |
| **Résolu par** | **5KY11D01** |

---

Ce challenge nous étais présenté comme suit : 

```
Notre API de traduction JSONP est rapide. Mais un développeur a oublié de retirer du code de debug. Saurez-vous trouver la faiblesse cachée dans la normalisation des paramètres ?

[ 68 74 74 70 73 3a 2f 2f 77 77 77 2e 79 6f 75 74 75 62 65 2e 63 6f 6d 2f 77 61 74 63 68 3f 76 3d 71 71 6c 48 6d 75 32 5a 4e 49 73 26 6c 69 73 74 3d 52 44 45 4d 74 49 4f 6c 45 69 48 4a 5f 61 49 2d 68 76 63 47 4f 42 4f 39 62 77 26 69 6e 64 65 78 3d 32 ]

[68 74 74 70 73 3a 2f 2f 63 61 63 68 65 2d 68 61 72 64 2e 63 74 66 2e 65 73 69 67 2e 74 67]
```

On va essayer de décoder tous ça
On va se rendre sur le site dcode et utiliser son détecteur de chiffrement pour savoir de quel chiffrement il s'agit : 

[Reconnaitre un Chiffrement](https://www.dcode.fr/identification-chiffrement)

On entre le premier puis le second charabia donné pour voir de quel chiffrement il s'agit :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_37.png)
{: .shadow .rounded-10 }

On remarque que pour le premier il est fort probable que ce soit du **`Code ASCII` .**

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_38.png)
{: .shadow .rounded-10 }

Et c'est idem pour le second comme le montre la capture.

Donc on se dirige sur le lien de déchiffrement du **`Code ASCII`** ici 

[Code ASCII](https://www.dcode.fr/code-ascii)

On va décoder à tour de rôle nos deux charabia

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_39.png)
{: .shadow .rounded-10 }

On remarque que c'est un lien vers une vidéo **`YouTube`** , on va se diriger vers ce lien 

[Poney](https://www.youtube.com/watch?v=qqlHmu2ZNIs&list=RDEMtIOlEiHJ_aI-hvcGOBO9bw&index=2)

Et on tombe sur ... Un tube de Werenoi ??? Wesh ? 

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_40.png)
{: .shadow .rounded-10 }

Bon, on ne sait jamais peut-être que le flag a été mis en commentaire de la vidéo ? 
On fait donc une recherche avec des mots comme "Flag, CTF, ..." Mais, rien.

Bon cette piste est juste frauduleuse 

On passe au décodage du second charabia :

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_41.png)
{: .shadow .rounded-10 }

Ahhh , maintenant, on tombe sur une plateforme; surement celle du challenge.
Donc on va dessus pour voir ce que ça donne : 

[ParamThief - Translation API](https://cache-hard.ctf.esig.tg/)

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_42.png)
{: .shadow .rounded-10 }

Voici donc à quoi ressemble la page, on va se diriger vers la seconde page avec l'endpoint qu'ils nous ont donné /api/translate?cb=myFunc&lang=en.

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_43.png)
{: .shadow .rounded-10 }

ça ressemble à ça. Bon revenons en arrière sur la page d'accueil et allons analyser le code source:

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_44.png)
{: .shadow .rounded-10 }

On tombe sur un commentaire assez intéressant : 

- Ça nous dit qu'il existe des fichiers `.bak` quelque part, mais pas lequel

Maintenant, on doit deviner le nom du fichier de sauvegarde

- La page mentionne l'API : `/api/translate?cb=...`
- Le fichier source correspondant s'appelle donc probablement `translate.js`
- Convention de sauvegarde la plus commune : ajouter `.bak` au nom complet
- Donc on tape directement dans la barre d'adresse :
    
    ```lisp
    https://cache-hard.ctf.esig.tg/api/translate.js.bak
    ```
    
- Le navigateur télécharge ou affiche le fichier texte brut (nginx le sert tel quel, sans le traiter comme du code c'est justement la faille : l'extension `.bak` n'est filtrée nulle part)

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_45.png)
{: .shadow .rounded-10 }

Bingo, voilà quelque chose d'intéressant : 

- **Lecture du code source** : il nous révèle un callback JSONP caché et codé en dur :
    
    ```
    const ADMIN_CB = 'Adm1n_X9k2_s3cr3t_cb';  // TODO REMOVE !!
    // Si cb === ADMIN_CB -> retourne les données admin
    ```
    
- **Exploitation directe** : il suffit d'appeler l'API réelle avec ce callback; en gros, remplacer la valeur de **`cb`** par la valeur de ADMIN_CB dans l'endpoint donné sur la page de garde du challenge :
    
    ```
    https://cache-hard.ctf.esig.tg/api/translate?cb=Adm1n_X9k2_s3cr3t_cb&lang=en
    ```
    

![image.png](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_46.png)
{: .shadow .rounded-10 }

### **`EthACTF{p4r4m_cl04k1ng_c4ch3_p01s0n_h4rd_300pts}`**

> **Yonde itadaki arigatōgozaimasu.** 
>

---

*Challenge résolu par **5KY11D01***
