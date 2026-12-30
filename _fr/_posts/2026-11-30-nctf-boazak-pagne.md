---
title: "NCTF 2026 : boazak--pagne (cut-and-paste AES-ECB)"
description: "Découper et recoller des blocs AES-ECB pour passer du rôle user au rôle admin."
date: 2026-11-30 12:50:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, crypto]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Crypto (hard, 200 pts) |
| **Flag** | `NCTF{f44e5cef8b736c43aec19979}` |
| **Résolu par** | **5KY11D01** |

---

![boazak--pagne : aperçu](/assets/img/posts/nctf/nctf-boazak-pagne-01-brief.svg){: .shadow .rounded-10 }


### Write-up de boazak--pagne

Le magasin « Pagne » chiffre son profil `email=...&role=user` en **AES-ECB**. Objectif : découper et recoller des blocs chiffrés pour passer le rôle à `admin`. En ECB, chaque bloc de 16 octets est chiffré indépendamment, donc un même bloc clair donne le même bloc chiffré, et les blocs chiffrés sont **interchangeables**. Comme `/encrypt` est un oracle de chiffrement pour un clair qu'on contrôle en partie, on fait produire au serveur exactement les blocs voulus, puis on les recolle.

> L'URL d'instance ci-dessous est propre à chaque joueur et éphémère.
{: .prompt-info }

#### Étape 1 : les deux routes

```bash
curl -s "https://6zp3lk3hwzl6ul4d.t.ctf.tg/encrypt?email=test@mail.com"
# {"profile":"email=test@mail.com&role=user","cookie":"6d2f...a91c"}

curl -s "https://6zp3lk3hwzl6ul4d.t.ctf.tg/admin?data=6d2f...a91c"
# {"error":"forbidden: role is not admin"}
```

`/encrypt` construit `email=<nous>&role=user`, le chiffre en AES-ECB et renvoie l'hex. `/admin` déchiffre le `data` fourni, lit `role`, et refuse si ce n'est pas `admin`.

#### Étape 2 : alignement des blocs

Le clair est `email=` (6 octets) + NOTRE_EMAIL + `&role=user`. Un bloc fait 16 octets.

Bloc voulu #1, `email=AAAA&role=` (exactement 16 octets), obtenu avec `email=AAAA` :

```
 e m a i l = A A A A & r o l e =  | u s e r ...
[----------- BLOC 0 (16) -------] [-- BLOC 1 --]
```

Bloc voulu #2, `admin` suivi d'un padding PKCS#7 valide. `admin` fait 5 octets, il en manque 11 : PKCS#7(11) = onze octets `0x0b`. On pousse ce contenu sur le bloc 1 en remplissant d'abord le bloc 0 (6 octets `email=` + 10 octets) avec NOTRE_EMAIL = `AAAAAAAAAA` + `admin` + onze `\x0b` :

```
 e m a i l = A..A(10) | a d m i n 0b 0b 0b 0b 0b 0b 0b 0b 0b 0b 0b | & r o l e = u s e r ...
[---- BLOC 0 (16) ---] [-------------- BLOC 1 (16) --------------] [--- BLOC 2 ---]
```

Recoller `bloc0(#1) || bloc1(#2)` déchiffre en `email=AAAA&role=admin` suivi d'un padding valide. On fournit nous-mêmes les octets de padding pour que le message forgé se termine proprement et soit accepté.

#### Étape 3 : exploit

```python
import requests

U = "https://6zp3lk3hwzl6ul4d.t.ctf.tg"
B = 16

def encrypt(email):
    r = requests.get(f"{U}/encrypt", params={"email": email})
    return bytes.fromhex(r.json()["cookie"])

c1 = encrypt("AAAA")                              # bloc 0 = "email=AAAA&role="
c2 = encrypt("A"*10 + "admin" + "\x0b"*11)        # bloc 1 = "admin" + PKCS#7(11)
forged = c1[0:B] + c2[B:2*B]                       # cut-and-paste

print(requests.get(f"{U}/admin", params={"data": forged.hex()}).text)
# {"flag":"NCTF{f44e5cef8b736c43aec19979}"}
```

**Flag :** `NCTF{f44e5cef8b736c43aec19979}`

> Les octets `\x0b` ne sont pas imprimables ; `requests` les URL-encode en `%0b`. À la main en curl, écrire `email=AAAAAAAAAAadmin%0b%0b%0b%0b%0b%0b%0b%0b%0b%0b%0b`.
{: .prompt-warning }

#### La logique et les failles

La faille est l'usage d'**AES-ECB** sur une donnée qui mêle une partie contrôlée par l'utilisateur (`email`) et une partie sensible (`role`). L'ECB chiffre chaque bloc indépendamment, donc les blocs sont interchangeables, et l'oracle de chiffrement me laisse récolter exactement les blocs chiffrés voulus et les recoller. De plus, le **jeton d'autorisation n'est pas authentifié** (pas de signature/MAC), donc rien ne détecte le bricolage. Le padding PKCS#7 est même détourné à mon avantage : j'injecte moi-même les octets de padding pour que le message forgé reste valide.

#### Comment corriger toutes les failles

- **Ne jamais utiliser AES-ECB.** Utiliser un mode qui chaîne les blocs et empêche le recollage, de préférence **authentifié** (AES-GCM, ou AES-CTR/CBC avec HMAC) : le bricolage est alors détecté et rejeté.
- **Authentifier le jeton.** Même avec un bon chiffrement, ajouter un MAC/signature sur l'ensemble des données (encrypt-then-MAC).
- **Séparer données de confiance et données utilisateur.** Le `role` ne doit pas vivre dans un blob chiffré renvoyé au client puis re-soumis. L'autorisation se décide côté serveur, à partir d'un identifiant de session opaque et aléatoire.
- **Valider l'entrée.** Interdire les caractères de contrôle (`\x0b`) et les séparateurs `clé=valeur` (`&`, `=`) dans `email`, et vérifier le padding en temps constant.


![boazak--pagne : exécution](/assets/img/posts/nctf/nctf-boazak-pagne-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
