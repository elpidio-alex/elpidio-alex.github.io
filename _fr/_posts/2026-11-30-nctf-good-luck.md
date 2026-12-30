---
title: "NCTF 2026 : Good Luck (OSINT clavier + brute-force steghide)"
description: "La photo d'un clavier rétroéclairé révèle l'alphabet d'un mot de passe. Non résolu : brute-force arrêté avant la fin."
date: 2026-11-30 13:50:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, forensics]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Forensics / Stéganographie |
| **Flag** | `NCTF{...}` |
| **Statut** | Non résolu (brute-force arrêté avant la fin) |
| **Résolu par** | **5KY11D01** |

---

![Good Luck : aperçu](/assets/img/posts/nctf/nctf-good-luck-01-brief.svg){: .shadow .rounded-10 }


### Write-up de Good Luck

Une photo de clavier rétro-éclairé fuit l'alphabet du mot de passe d'une analyste. Cet alphabet brute-force la passphrase qui protège un fichier caché dans l'image (steghide), lequel contient un zip protégé par mot de passe contenant le flag. La question piège (« le mot de passe a été tapé vite, était-il court ? ») suggère que non.

> Write-up honnête : l'approche est entièrement mise en place et prouvée ; le brute-force en longueur 6 a été arrêté avant la fin.
{: .prompt-warning }

#### Reconnaissance du fichier

Le fichier est un JPEG 4000x3000. Rien n'est ajouté après le marqueur `FFD9`, pas de signature zip `PK`, pas d'EXIF utile, donc le contenu est intégré dans les coefficients de l'image (steghide). `stegseek --seed` le confirme :

```
Plain size: 206.0 Byte(s) (compressed)
Encryption Algorithm: rijndael-128
Encryption Mode:      cbc
```

Il faut donc une passphrase, et elle vient des touches du clavier.

#### Lecture de la photo (l'alphabet)

Sur ce clavier translucide, la légende d'une touche allumée brille en orange ; une touche éteinte est grise. En zoomant par quadrants, les touches allumées donnent l'alphabet du mot de passe, et le `Shift` allumé ajoute majuscules et symboles shiftés. Contrôle de cohérence : exactement 8 lettres éteintes et 18 allumées, soit les 26. Alphabet complet (60 caractères) :

```
1 2 3 4 7 9 0 -      ! @ # $ & ( ) _
q w e u i o p a s d j k l z x c n m
Q W E U I O P A S D J K L Z X C N M
[ ; , .              { : < >
```

#### Brute-force (où ça s'arrête)

Les longueurs 1 à 5 sur l'alphabet complet de 60 caractères sont épuisées sans résultat, et rockyou est négatif, donc la passphrase fait au moins 6 caractères. La longueur 6 sur l'alphabet complet, c'est `60^6` (environ 46,6 milliards), soit environ 326 Go de wordlist, impossible à stocker d'un bloc. Un pipeline optimisé (découpage par 1er caractère, `mp64` générant dans `/dev/shm`, `stegseek` lisant depuis la RAM, en double-buffer) a été mis en place ; à pleine vitesse `stegseek` fait 5 à 10 M/s, soit environ 1,5 à 4 h de CPU. Il a été arrêté avant la fin.

Pour terminer : mener le pipeline longueur 6 à son terme pour trouver la passphrase, puis :

```bash
steghide extract -sf Good_Luck.jpg -p "<PASSPHRASE>" -xf hidden.zip
zip2john hidden.zip > hidden.hash
john --wordlist=<wordlist> hidden.hash && john --show hidden.hash
```

Le zip s'ouvre alors sur le flag `NCTF{...}`.

#### La logique et les failles

Pas une faille applicative mais un exercice d'OSINT visuel plus mot de passe. Une photo innocente fuit de l'information : les touches allumées révèlent l'alphabet du mot de passe, ce qui rend un brute-force à alphabet réduit envisageable. La morale (réponse au piège) : un mot de passe tapé en quelques secondes n'est pas forcément court ; ici il fait au moins 6 caractères sur un alphabet riche, un espace de recherche énorme.

#### Leçons de défense

- Ne jamais laisser une photo de son poste où les touches sont lisibles ; le rétro-éclairage réactif (ou l'usure des touches) fuit le jeu de caractères.
- Utiliser des passphrases longues et aléatoires (générées, pas tapées vite), qui rendent le brute-force irréaliste même avec l'alphabet connu.
- La sécurité de steghide ne doit pas reposer sur une passphrase faible ; préférer un vrai chiffrement avec une clé forte.
- Verrouiller la session : un vrai verrouillage d'écran aurait empêché d'exploiter un poste resté allumé.


![Good Luck : exécution](/assets/img/posts/nctf/nctf-good-luck-02-run.svg){: .shadow .rounded-10 }

---

*Challenge par **5KY11D01***
