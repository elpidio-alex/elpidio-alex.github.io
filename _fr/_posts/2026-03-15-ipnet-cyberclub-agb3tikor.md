---
title: "IPNET Cyberclub : agb3tikor (Stéganographie)"
description: "Un motif répété qui cache un relief : résoudre un stéréogramme avec StegSolve."
date: 2026-03-15 12:20:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{wh4t_d0_y0u_kn0wn_4bou7_st3r3ogr4m_?}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge agb3tikor

**agb3tikor** est un challenge de stéganographie. On reçoit une image `agb3tikor.bmp`.

La commande `file` confirme le format BMP :

```bash
file agb3tikor.bmp
```

![Sortie de la commande file](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_170817.png)
{: .shadow .rounded-10 }

On ouvre l'image. Elle n'a pas une allure banale : on dirait un empilement de motifs répétés.

```bash
open agb3tikor.bmp
```

![Ouverture de l'image](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_171342.png)
{: .shadow .rounded-10 }

Pour analyser une image sous tous ses angles (plans de bits, canaux RGB séparés, filtres de couleur), on utilise **StegSolve**, un classique de la stéganographie :

```bash
java -jar Stegsolve.jar
```

![Lancement de StegSolve](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_172709.png)
{: .shadow .rounded-10 }

On ouvre `agb3tikor.bmp` et on parcourt les plans ; surtout, son option **Stereogram Solver** révèle le message :

![Résolution du stéréogramme](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_174026.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{wh4t_d0_y0u_kn0wn_4bou7_st3r3ogr4m_?}`

Le flag était caché dans un **stéréogramme** : un léger décalage des pixels dans un motif répétitif encode une carte de profondeur. Le texte n'est pas écrit dans l'image, il est dissimulé dans la structure du motif et apparait en relief une fois le stéréogramme résolu.

## Comment se prémunir

Le stéréogramme est astucieux mais reste une simple dissimulation : un solveur public le casse. Pour protéger un vrai secret, fragmenter le message et chiffrer chaque fragment séparément, pour qu'aucune couche seule ne suffise à le révéler.

---

*Challenge résolu par **5KY11D01***
