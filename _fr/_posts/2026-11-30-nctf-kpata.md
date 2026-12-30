---
title: "NCTF 2026 : Kpata (attaque de Manger sur RSA-OAEP)"
description: "Un seul bit de fuite suffit à déchiffrer du RSA-OAEP sans la clé : l'attaque de Manger."
date: 2026-11-30 11:10:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Crypto (medium/hard) |
| **Flag** | `NCTF{...}` (propre à l'instance) |
| **Résolu par** | **5KY11D01** |

---

![Kpata : aperçu](/assets/img/posts/nctf/nctf-kpata-01-brief.svg){: .shadow .rounded-10 }


### Write-up de Kpata

Le service déchiffre un RSA-**OAEP** et expose un **oracle** qui révèle **une seule** information : est-ce que le **premier octet** du bloc déchiffré (avant décodage OAEP) est **nul** ou non ? Cette fuite minuscule suffit à reconstituer tout le message clair, sans jamais connaître la clé privée. C'est l'**attaque de Manger** (2001).

#### Rappels express

- RSA : chiffré `c = m^e mod n`. On peut multiplier le clair par une constante connue `f` **à l'aveugle** : `c' = c * f^e mod n` déchiffre vers `m * f mod n`. C'est la **malléabilité** de RSA.
- OAEP impose qu'après déchiffrement, le bloc commence par un octet `0x00`. L'oracle nous dit donc si `m * f mod n < B`, où `B = 2^(8*(k-1))` (`k` = taille du module en octets). C'est une **inégalité**.

#### L'attaque (idée)

En choisissant astucieusement les multiplicateurs `f` et en observant « < B » ou « >= B », on **encadre** `m` par dichotomie. En environ `log2(n)` requêtes (ici environ 1000-1100 pour du RSA-1024), l'intervalle se réduit à une seule valeur : on obtient le bloc OAEP complet, qu'on **décode** ensuite (MGF1/SHA-256) pour sortir le message et le flag.

#### Exploitation

1. Récupérer les paramètres : `GET /challenge` donne `n`, `e`, `c`.
2. Implémenter l'oracle :

   ```python
   import requests
   def oracle(f):
       cc = (c * pow(f, e, n)) % n
       r = requests.get(URL + "/oracle", params={"c": cc})
       return r.json()["valid"]   # True si premier octet nul (m*f < B)
   ```

3. Dérouler les **3 étapes de Manger** (f1 pour trouver un multiplicateur franchissant B ; f2 pour cadrer autour de n/B ; f3 : dichotomie fine qui resserre `[mmin, mmax]`) :

   ```python
   k = (n.bit_length()+7)//8
   B = 1 << (8*(k-1))
   # Étape 1 : doubler f1 tant que oracle(f1) est vrai
   # Étape 2 : chercher f2 proche de (n+B)//B
   # Étape 3 : restreindre l'intervalle jusqu'à mmin == mmax
   m = mmin
   ```

   L'algorithme exact est celui du papier *« A Chosen Ciphertext Attack on RSA Optimal Asymmetric Encryption Padding (OAEP) as Standardized in PKCS #1 v2.0 »*, Manger, CRYPTO 2001.
4. **Décoder OAEP** le bloc `m` obtenu (séparer `maskedSeed` / `maskedDB`, dé-masquer via MGF1-SHA256, retrouver `seed` et `DB`, retirer le padding `0x01`) pour sortir le clair, et le flag.

#### La logique derrière le challenge

Le challenge montre qu'un **oracle minuscule** (1 bit : « premier octet nul ? ») est **catastrophique** en crypto. C'est le pendant « OAEP » de l'attaque de Bleichenbacher sur PKCS#1 v1.5. La leçon profonde : la sécurité d'un schéma s'effondre si l'implémentation **laisse filtrer** la raison d'un échec de déchiffrement (message d'erreur différent, temps de réponse, code HTTP, etc.). Le joueur manipule aussi la **malléabilité** de RSA, cœur de nombreuses attaques, et apprend qu'« utiliser OAEP » ne suffit pas si l'oracle existe.

#### Comment corriger

Rendre le déchiffrement **indistinguable** en cas d'échec : même réponse, même temps, pas de détail sur l'étape qui a échoué (c'est exactement ce que recommande PKCS#1 v2.2 pour contrer Manger). Idéalement, **ne pas exposer** d'oracle de déchiffrement du tout ; si un service doit déchiffrer, utiliser un schéma **authentifié** (par exemple encapsulation hybride RSA-KEM plus AEAD) où un chiffré trafiqué est rejeté par l'authentification avant toute fuite d'information.


![Kpata : exécution](/assets/img/posts/nctf/nctf-kpata-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
