---
title: "IPNET Cyberclub : A Mail To You (Stéganographie)"
description: "Un courriel qui ressemble à un spam cache un message : spammimic le décode."
date: 2026-03-10 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{g00d_w4y_to_encode_4_m41l_m3ss4g3}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge A Mail To You

**A Mail To You** est un challenge de stéganographie du club. On nous présente un courriel qui pourrait bien passer pour un spam, et l'indice est là : le message est caché dans ce spam.

Certains outils encodent un message dans un faux courriel indésirable, dont la structure et le vocabulaire imitent un vrai spam. Le même outil fait l'opération inverse et retrouve le message caché. L'outil en ligne `spammimic` fait exactement cela.

Lien : [spammimic - decode](https://www.spammimic.com/decode.shtml)

On copie le contenu du courriel, on le colle dans le champ, puis on clique sur `decode`. On obtient :

```text
Elle est super cette option pour envoyer mon message codé, elle code mon message en se servant de messages spams ! Ah oui, j'oubliais, En2eavor te passe un message : IPNET{g00d_w4y_to_encode_4_m41l_m3ss4g3}
```

Le message décodé contient le flag.

**Flag :** `IPNET{g00d_w4y_to_encode_4_m41l_m3ss4g3}`

## Comment se prémunir

Ce challenge repose sur la dissimulation du canal, pas sur du vrai chiffrement : n'importe qui connaissant `spammimic` retrouve le message. Pour protéger une information réelle, il faut la chiffrer avec un algorithme solide et une clé qui ne circule pas avec le message. La stéganographie peut alors servir de couche supplémentaire, mais jamais d'unique protection.

---

*Challenge résolu par **5KY11D01***
