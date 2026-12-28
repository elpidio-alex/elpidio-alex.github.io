---
title: "IPNET CYBER BATTLE 2026 : Trust the Process (Misc)"
description: "Un petit challenge misc : identifier un hash, reconnaitre du MD5, et le casser avec une recherche en ligne."
date: 2026-08-29 10:30:00 +0000
categories: [Writeups, IPNET CYBER BATTLE 2026]
hidden: true
tags: [ctf, ipnet-cyber-battle, misc, md5, hash]
image:
  path: /assets/img/posts/ipnet-cyber-battle-2026/trust-the-process-01.png
  alt: Le résultat de la recherche MD5 sur dcode
---

Un petit challenge misc pour s'échauffer. Tout tient dans un seul hash à reconnaître et à inverser.

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET CYBER BATTLE 2026 |
| **Catégorie** | Misc |
| **Flag** | `IPNET{letmein}` |
| **Résolu par** | **5KY11D01** |

---

## Énoncé du challenge

> Catch me now :
>
> `0d107d09f5bbe40cade3de5c71e9e9b7`

---

## Résolution

On nous donne une seule chaîne et rien d'autre. Le premier travail est de déterminer de quel type d'encodage ou de hash il s'agit.

Je me rends sur le site dcode, dans sa section d'identification de chiffrement :

- [Reconnaître un chiffrement](https://www.dcode.fr/identification-chiffrement)

En collant `0d107d09f5bbe40cade3de5c71e9e9b7` et en cliquant sur **Analyser**, le résultat pointe vers du **MD5**. C'est cohérent avec la forme de la chaîne : 32 caractères hexadécimaux, exactement la longueur d'une empreinte MD5.

MD5 est un hash à sens unique, donc on ne peut pas l'inverser mathématiquement. Mais il est ancien et extrêmement répandu, donc pour des mots courants la valeur est presque toujours déjà présente dans des bases de données publiques. On se rend sur l'outil MD5 de dcode :

- [MD5](https://www.dcode.fr/hash-md5)

On soumet le hash et on obtient la réponse :

![Le résultat de la recherche MD5 sur dcode](/assets/img/posts/ipnet-cyber-battle-2026/trust-the-process-01.png){: .shadow .rounded-10 }

Le texte en clair derrière le hash est `letmein`, donc le flag est :

```text
IPNET{letmein}
```

La leçon est la même que MD5 ne cesse de rappeler : il ne convient à rien qui doive rester secret. Pour un mot court et courant, l'empreinte est réversible en quelques secondes via une simple recherche en ligne, parce que tout internet l'a déjà précalculée.

Challenge résolu par **5KY11D01**.
