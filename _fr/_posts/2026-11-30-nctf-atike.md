---
title: "NCTF 2026 : Atike (padding oracle CBC, Vaudenay)"
description: "Déchiffrer de l'AES-CBC octet par octet, sans la clé, avec un padding oracle (attaque de Vaudenay)."
date: 2026-11-30 11:20:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Crypto (medium) |
| **Flag** | `NCTF{7c0c5c6be6ca8ec3bd10ab23}` |
| **Résolu par** | **5KY11D01** |

---

![Atike : aperçu](/assets/img/posts/nctf/nctf-atike-01-brief.svg){: .shadow .rounded-10 }


### Write-up d'Atike

Le service chiffre un message en **AES-CBC** et expose un oracle qui dit seulement si le **padding PKCS#7** du déchiffré est **valide** ou non. Comme pour Manger en RSA, ce « 1 bit » suffit à reconstruire tout le clair, octet par octet, **sans la clé**. C'est l'**attaque de Vaudenay**.

Points d'entrée : `GET /challenge`, `GET /oracle`, `GET /check`.

#### Rappels express

- En **CBC**, `P_i = D(C_i) XOR C_{i-1}` (le premier bloc `C_0` est l'IV). `D` est le déchiffrement AES brut d'un bloc.
- Le **padding PKCS#7** complète le dernier bloc : si `N` octets manquent, on ajoute l'octet `N`, `N` fois (`\x01`, ou `\x02\x02`, ..., `\x10` seize fois).
- Idée de Vaudenay : si je contrôle le bloc précédent `C'` et que j'envoie `C' || C_i` à l'oracle, je peux faire varier `C'` jusqu'à obtenir un padding valide. Quand `D(C_i) XOR C' = \x01` sur le dernier octet, l'oracle dit « valide », et j'en déduis `D(C_i)[15] = C'[15] XOR 0x01`. On remonte ainsi octet par octet, puis `P_i = D(C_i) XOR C_{i-1}` (le vrai bloc précédent).

#### Le piège de ce challenge (format de l'oracle)

L'exploit « générique » suppose `/oracle?c=<hex>` renvoyant `{"valid": true}`. **Faux ici.** Après sondage :

- `GET /oracle?data=<hex IV||CT>` renvoie du **texte** « valid padding » (HTTP 200) ou « invalid padding » (HTTP 400) ;
- `c=` / `ct=` / etc. renvoient **500** ; le bon paramètre est **`data`**.
- `GET /check` sert à **soumettre le clair** une fois trouvé, avec le paramètre **`pt`**.

> Morale : **toujours sonder le vrai format** (nom du paramètre, forme de la réponse) avant de lancer un exploit tout fait. Un oracle qui renvoie 500 partout n'est pas « cassé » : c'est souvent le mauvais nom de paramètre.
{: .prompt-tip }

#### Exploitation

1. Récupérer la cible :

   ```bash
   curl -s https://<instance>/challenge
   # {"block_size":16,"target":"<hex>"}  -> 48 octets = IV + C1 + C2
   ```

2. Définir l'oracle au **bon format** :

   ```python
   def oracle(iv, ct):
       r = sess.get(B + "/oracle", params={"data": (iv + ct).hex()}, timeout=20)
       return "valid padding" in r.text and "invalid" not in r.text
   ```

3. Déchiffrer chaque bloc (le bloc précédent sert de « faux IV » manipulable), avec la gestion du **faux positif** sur `\x01` (on reflippe l'avant-dernier octet pour confirmer). Version parallélisée (16 threads) pour tester les 256 valeurs d'un octet à la fois :

   ```python
   from concurrent.futures import ThreadPoolExecutor
   def decrypt_block(ct, bs=16):
       inter = bytearray(bs)
       for pad in range(1, bs+1):
           pos = bs - pad
           def make_iv(g):
               iv = bytearray(bs)
               for k in range(pos+1, bs): iv[k] = inter[k] ^ pad
               iv[pos] = g
               return bytes(iv)
           with ThreadPoolExecutor(max_workers=16) as ex:
               cands = [g for g in ex.map(lambda g: g if oracle(make_iv(g), ct) else None, range(256)) if g is not None]
           if pad == 1 and len(cands) > 1:   # lever l'ambiguite \x01 vs \x02\x02
               tmp = []
               for g in cands:
                   iv = bytearray(make_iv(g)); iv[pos-1] ^= 0xFF
                   if oracle(bytes(iv), ct): tmp.append(g)
               cands = tmp
           inter[pos] = cands[0] ^ pad
       return bytes(inter)
   ```

   Puis `P_i = inter XOR bloc_precedent`.
4. Clair reconstruit : `permission:admin@corp.io` (après retrait du padding `\x08`, huit fois).
5. **Soumettre le clair** pour obtenir le flag :

   ```bash
   curl -s "https://<instance>/check" --data-urlencode "pt=permission:admin@corp.io" -G
   # -> {"flag":"NCTF{...}"}
   ```

#### La logique derrière le challenge

Atike est le jumeau « symétrique » de Kpata : encore une fois, **la fuite d'un seul bit** (padding valide ou non) détruit la confidentialité. CBC est **malléable** et **non authentifié** ; la validation du padding, faite avant toute authentification, crée un oracle qui transforme « je ne sais rien » en « je lis tout, octet par octet ». Le challenge ajoute une couche pédagogique très réaliste : la moitié du travail est de **découvrir le protocole** (bon paramètre `data`, réponse en texte, soumission via `/check?pt=`). En conditions réelles, comprendre l'interface vaut autant que connaître l'attaque.

#### Comment corriger

Ne **jamais** utiliser CBC seul : passer à un mode **authentifié** (AES-GCM, ChaCha20-Poly1305) ou, à défaut, appliquer **Encrypt-then-MAC** et **vérifier le MAC d'abord** : un chiffré trafiqué est alors rejeté avant même qu'on regarde le padding, donc plus d'oracle. Côté implémentation, rendre les erreurs **indistinguables** (padding invalide contre MAC invalide : même message, même temps). Et ne pas exposer de service de déchiffrement « brut » qui révèle la validité du padding à un attaquant.


![Atike : exécution](/assets/img/posts/nctf/nctf-atike-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
