---
title: "IPNET Cyberclub : Mysterious symbols (Stéganographie)"
description: "Un QR code qui donne un faux flag, une image cachée derrière, et des symboles Wingdings à déchiffrer."
date: 2026-03-03 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET Cyberclub |
| **Catégorie** | Stéganographie |
| **Flag** | `IPNET{4lw4ys_r3m3mb3r_7h1s_t00l_d3c0d3}` |
| **Résolu par** | **5KY11D01** |

---

### Write-up du challenge Mysterious symbols

**Mysterious symbols** présente un QR code à scanner.

On le lit avec `zbarimg`, qui décode les codes-barres et QR codes depuis le terminal :

```bash
zbarimg mysterious_symbols.png
```

![Lecture du QR code avec zbarimg](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image.png)
{: .shadow .rounded-10 }

Le QR contient un message qui ressemble à un flag, mais il est explicitement marqué *fake flag* (la description du challenge le confirme). On cherche donc plus loin. On inspecte le binaire avec `binwalk -e`, qui détecte et extrait les fichiers embarqués :

```bash
binwalk -e mysterious_symbols.png
```

![Extraction avec binwalk](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_1.png)
{: .shadow .rounded-10 }

On liste les fichiers extraits :

![Fichiers extraits](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_2.png)
{: .shadow .rounded-10 }

On entre dans le dossier `_mysterious_symbols.png.extracted` :

![Contenu du dossier d'extraction](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_3.png)
{: .shadow .rounded-10 }

Parmi les archives, c'est le fichier `image.png` extrait qui compte. On l'ouvre :

![Les symboles mystérieux](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_4.png)
{: .shadow .rounded-10 }

Il montre des symboles qui ressemblent à une écriture : des **glyphes**. Sur dcode, la recherche "glyphes" oriente vers l'outil de déchiffrement par symboles :

![Recherche sur dcode](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_5.png)
{: .shadow .rounded-10 }

En comparant les symboles, ils correspondent à la police **Wingdings**. On saisit les symboles dans l'ordre de l'image, puis on déchiffre :

![Déchiffrement Wingdings et flag](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_6.png)
{: .shadow .rounded-10 }

**Flag :** `IPNET{4lw4ys_r3m3mb3r_7h1s_t00l_d3c0d3}`

## Comment se prémunir

Le premier QR code servait de leurre, et le vrai message n'était qu'une substitution de symboles (Wingdings), triviale à retrouver. Pour protéger un secret, il faut le chiffrer réellement plutôt que de compter sur un alphabet de symboles.

---

*Challenge résolu par **5KY11D01***
