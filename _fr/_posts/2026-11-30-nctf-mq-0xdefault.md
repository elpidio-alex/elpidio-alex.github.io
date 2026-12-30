---
title: "NCTF 2026 : MQ (0xdefault) - non résolu"
description: "81 équations quadratiques à 57 inconnues sur GF(2) : l'analyse complète d'un challenge non résolu."
date: 2026-11-30 12:30:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Crypto (MQ) |
| **Statut** | **Non résolu** (analyse documentée) |
| **Résolu par** | **5KY11D01** |

---

![MQ : aperçu](/assets/img/posts/nctf/nctf-mq-0xdefault-01-brief.svg){: .shadow .rounded-10 }


> Ce challenge n'a **pas été résolu**. Le write-up documente l'analyse et les raisons pour lesquelles l'instance a résisté aux approches tentées, afin que le raisonnement serve à nouveau.
{: .prompt-warning }

### Write-up de MQ (0xdefault)

Un système de **81 équations quadratiques à 57 inconnues sur GF(2)** (`system.txt`) a une unique solution, qui dérive la clé AES-256-GCM ouvrant `vault.txt`. L'analyse a montré :

- le système est **dense et aléatoire** (le graphe des produits `x_i * x_j` est complet) : aucune structure « huile-vinaigre » exploitable ;
- son **degré de régularité vaut 8** : un calcul de base de Groebner (PolyBoRi, Singular, msolve) ferait exploser la RAM (matrices sur environ 1,6 milliard de monômes) ;
- les solveurs SAT degré-2 (CryptoMiniSat, WDSat) se comportent ici en **force brute** (environ 2^57) ;
- même le solveur hybride de référence (**Crossbred**) ne ramène l'énumération qu'à environ 2^36, au prix d'un prétraitement qui ne tient pas dans 8 Go.

Conclusion : tel quel, l'instance est au niveau d'environ 2^40 et plus opérations, non cassable sur une machine modeste. La résolution attendue passe probablement par un indice révélant une **faiblesse de structure** du système, ou par une puissance de calcul (GPU/cluster) exécutant Crossbred. Le pipeline de déchiffrement (dériver `SHA-256(solution)` puis AES-256-GCM) est prêt dès que les 57 bits seront connus.

```
NCTF{...}  # à compléter une fois le système résolu
```

#### Pourquoi c'est instructif malgré tout

Les problèmes MQ (Multivariate Quadratic) sont au cœur de plusieurs schémas de signature post-quantiques. Ce challenge rappelle que résoudre un système MQ aléatoire générique est **NP-difficile**, et que les attaques pratiques (bases de Groebner, approches hybrides, SAT) n'aident que lorsque le système a une structure ou que ses paramètres sont assez petits. Une instance aléatoire dense de cette taille est, par conception, un mur sans information supplémentaire.


![MQ : exécution](/assets/img/posts/nctf/nctf-mq-0xdefault-02-run.svg){: .shadow .rounded-10 }

---

*Challenge par **5KY11D01***
