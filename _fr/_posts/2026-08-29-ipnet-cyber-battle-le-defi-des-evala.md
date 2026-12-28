---
title: "IPNET CYBER BATTLE 2026 : Le Defi des Evala (Reverse)"
description: "Trois rituels qui ressemblent a un jeu, mais le flag est encode en XOR avec une cle fixe dans le binaire. On le lit en statique, on le decode, c'est fini."
date: 2026-08-29 11:30:00 +0000
categories: [Writeups, IPNET CYBER BATTLE 2026]
hidden: true
tags: [ctf, ipnet-cyber-battle, reverse, xor, objdump, cpp]
image:
  path: /assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-03.png
  alt: La bannière Evala Kara affichée par le binaire
---

Le challenge de reverse engineering de l'événement. En surface, c'est un jeu avec trois rituels à passer. En dessous, le flag ne dépend d'aucun d'eux : il est encodé en XOR avec une clé fixe, directement dans le binaire, et une lecture statique suffit à le récupérer sans exécuter le programme une seule fois.

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | IPNET CYBER BATTLE 2026 |
| **Catégorie** | Reverse |
| **Flag** | `IPNET{fr14_h00k_3v4l4_ch4mp10n_k4r4}` |
| **Auteur du challenge** | Default |
| **Résolu par** | **5KY11D01** |

---

## Énoncé du challenge

> Les épreuves initiatiques des guerriers Evala de Kara sont ouvertes ! Saurez-vous instrumenter le binaire et sa bibliothèque sacrée pour débloquer les 3 rituels et devenir le Grand Champion ?
>
> Un fichier `evala_arena.zip` est joint.

---

## Étape 1 : reconnaissance

On désarchive le fichier avec `unzip evala_arena.zip` :

![Extraction de l'archive](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-01.png){: .shadow .rounded-10 }

Deux fichiers sont extraits : `evala_arena` et `libevala.so`. On vérifie leur nature avec `file` :

```bash
file evala_arena libevala.so
```

![La sortie de la commande file](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-02.png){: .shadow .rounded-10 }

- **`evala_arena`** : ELF 64-bit, `pie executable` (adresses relogeables via ASLR), dynamiquement lié, et surtout **`not stripped`**.
- **`libevala.so`** : ELF 64-bit, `shared object` (une bibliothèque partagée chargée par `evala_arena`), également **`not stripped`**.

Le point clé pour la suite : comme les deux sont non strippés, la table de symboles est intacte, donc on peut lister les noms de fonctions directement avec `nm` plutôt que de désassembler à l'aveugle.

Avant ça, on exécute le binaire pour voir à quoi il ressemble avec `./evala_arena` :

![La bannière Evala Kara affichée par le binaire](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-03.png){: .shadow .rounded-10 }

On remarque directement qu'il annonce 3 rituels à vaincre, et que le premier rituel demande un code OTP. L'analyse des deux fichiers va nous en dire plus, vu qu'à ce stade on ne dispose d'aucune information.

## Étape 2 : cartographie des fonctions

Avec `nm`, on liste les noms de fonctions. `-C` démangle les noms C++ en une forme lisible, et `grep ' T '` ne garde que les vraies fonctions définies dans chaque fichier (pas celles importées comme `printf`) :

```bash
nm -C evala_arena | grep ' T '
nm -C libevala.so | grep ' T '
```

![La liste des fonctions avec nm](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-04.png){: .shadow .rounded-10 }

On a maintenant une carte assez claire. Dans `evala_arena` :

- `main` : le point d'entrée, où s'articule la logique des 3 rituels.
- `type_print(...)` : un helper d'affichage (l'effet de texte qui s'écrit lettre par lettre).
- `print_banner()` : affiche la bannière ASCII vue au lancement.
- `ritual_progress(...)` : la barre de progression entre les rituels.
- `play_drum_animation()` : l'animation des tambours.
- **`print_victory_flag()`** : celle-ci saute aux yeux. C'est très probablement la fonction qui affiche le flag final, appelée seulement si on gagne.

Dans `libevala.so` :

- `valider_offrandei(int, int)` : "valider l'offrande", sûrement un des rituels.
- `verifier_initiati(char const*)` : "vérifier l'initiation", prend une chaîne, sûrement un autre rituel.
- `_Z18generer_code_otpi` : le nom suggère "générer code OTP", probablement lié au Rituel 1.

Trois fonctions dans la bibliothèque correspondent chacune à un rituel, cohérent avec la structure "3 rituels". Côté binaire principal, `print_victory_flag()` est clairement la cible finale à comprendre. On la désassemble :

```bash
objdump -d --disassemble=print_victory_flag -M intel evala_arena
```

![La sortie objdump vide pour le nom démanglé](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-05.png){: .shadow .rounded-10 }

Résultat vide : aucune instruction n'apparaît. Ça veut dire que `objdump --disassemble=print_victory_flag` n'a pas trouvé de symbole portant exactement ce nom. Le nom démanglé dans `nm -C` a des parenthèses `()` à la fin parce que c'est du C++, mais `objdump --disassemble=NOM` attend le nom **mangled** exact tel qu'il apparaît dans la table de symboles brute. On récupère donc le nom mangled :

```bash
nm evala_arena | grep -i victory
```

![Le nom mangled de print_victory_flag](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-06.png){: .shadow .rounded-10 }

Le nom mangled est `_Z18print_victory_flagv`. On relance avec ce nom exact :

```bash
objdump -d --disassemble=_Z18print_victory_flagv -M intel evala_arena
```

La fonction est longue, mais elle se découpe en deux parties distinctes.

**Partie 1 : beaucoup de `call ...__ostream_insert...@plt`.** Tout le début enchaîne des appels à `__ostream_insert` avec des chaînes fixes et des longueurs fixes. C'est juste `std::cout << "texte..."` répété plein de fois, la bannière de victoire. Rien d'intéressant côté logique, c'est de l'habillage visuel.

**Partie 2 : la boucle intéressante.** C'est ici que ça devient pertinent :

```nasm
3400: movdqa xmm0, XMMWORD PTR [rip+0x1f38]   # charge 16 octets a l'adresse 0x5340
3408: mov DWORD PTR [rsp+0x30], 0x3c753375     # ecrit 4 octets IMMEDIATS en dur
341a: movaps [rsp+0x10], xmm0                  # stocke ces 16 octets dans le buffer local
341f: movdqa xmm0, XMMWORD PTR [rip+0x1f29]   # charge 16 AUTRES octets a l'adresse 0x5350
3427: movaps [rsp+0x20], xmm0                  # les stocke aussi
```

Le code construit donc un **buffer de 36 octets** en mémoire (16 + 16 + 4), à partir de trois sources : deux blocs de 16 octets lus dans le `.rodata` (offsets `0x5340` et `0x5350`), et 4 octets écrits directement dans l'instruction (`0x3c753375`).

Ensuite, la boucle :

```nasm
36be: movzx esi, BYTE PTR [rbp+0x0]   # charge un octet du buffer
36c6: xor esi, 0x41                    # XOR avec la constante 0x41
36c9: mov BYTE PTR [rsp+0xf], sil      # stocke le resultat
...
call ...put(char)                      # affiche le caractere
```

Pour chaque octet du buffer de 36 octets, on fait un XOR avec `0x41`, puis on l'affiche caractère par caractère. C'est exactement un **déchiffrement XOR à clé fixe**, appliqué juste avant l'affichage.

Ce que ça veut dire concrètement : le flag n'est jamais stocké en clair dans le binaire. Il est stocké **XORé avec `0x41`**, réparti en 36 octets à l'adresse `0x5340` (32 octets) plus l'immédiat `0x3c753375` (4 octets), et n'est déchiffré qu'en mémoire, juste avant d'être imprimé caractère par caractère.

On doit donc extraire ces 36 octets bruts depuis le `.rodata`, à l'adresse `0x5340`, sur 36 octets (0x24).

## Étape 3 : extraction des 36 octets bruts

```bash
objdump -s -j .rodata --start-address=0x5340 --stop-address=0x5364 evala_arena
```

![L'extraction du rodata](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-07.png){: .shadow .rounded-10 }

```text
5340  08110f04 153a2733 70751e29 71712a1e
5350  7237752d 751e2229 752c3170 712f1e2a
```

C'est 32 octets, correspondant aux deux blocs de 16 octets chargés via `movdqa` à `0x5340` et `0x5350`. Les 4 derniers octets ne sont pas dans le `.rodata` ; ils viennent de l'immédiat dans le désassemblage :

```nasm
3408: mov DWORD PTR [rsp+0x30], 0x3c753375
```

Ces 4 octets sont encodés directement dans l'instruction. En x86, un immédiat 32 bits est stocké en **little-endian** dans le code machine, donc `0x3c753375` décomposé dans l'ordre d'utilisation (inversé) donne : `75 33 75 3c`.

Donc, au total, les 36 octets XORés sont :

```text
08 11 0f 04 15 3a 27 33 70 75 1e 29 71 71 2a 1e
72 37 75 2d 75 1e 22 29 75 2c 31 70 71 2f 1e 2a
75 33 75 3c
```

## Étape 4 : décodage

On applique le XOR avec `0x41` sur chacun des 36 octets pour révéler le texte en clair. Une ligne en Python suffit :

```bash
python3 -c "
xored = bytes([0x08,0x11,0x0f,0x04,0x15,0x3a,0x27,0x33,0x70,0x75,0x1e,0x29,0x71,0x71,0x2a,0x1e,
                0x72,0x37,0x75,0x2d,0x75,0x1e,0x22,0x29,0x75,0x2c,0x31,0x70,0x71,0x2f,0x1e,0x2a,
                0x75,0x33,0x75,0x3c])
print(bytes([c ^ 0x41 for c in xored]))
"
```

![Le flag décodé](/assets/img/posts/ipnet-cyber-battle-2026/le-defi-des-evala-08.png){: .shadow .rounded-10 }

Et le flag est là, bien en clair :

```text
IPNET{fr14_h00k_3v4l4_ch4mp10n_k4r4}
```

## Conclusion

Ce challenge repose sur une chaîne de protections qui a l'air solide, mais qui ne tient pas dès qu'on décide de lire le binaire plutôt que de jouer le jeu :

```text
Couche 1 : Rituel 1 (OTP) - une valeur aleatoire, jamais affichee a l'ecran
    (censee forcer une interaction honnete avec le programme en cours d'execution)
Couche 2 : Rituel 2 (offrande) - une comparaison 10 >= 1000000 codee en dur
    (donne l'illusion d'un mini-jeu, mais aucune entree utilisateur ne change le resultat)
Couche 3 : Rituel 3 (serment) - verifie juste longueur=64, premier caractere='E', dernier='Z'
    (un controle de forme sans aucun controle de contenu)
Couche 4 : print_victory_flag() - flag encode en XOR a cle fixe (0x41), affiche uniquement en cas de victoire
Resultat : le flag est lu directement dans le .rodata et decode en Python, sans executer le binaire
```

Chaque couche donne l'impression qu'il faut interagir avec le programme pour obtenir le flag. Mais dans les faits, **aucune des trois épreuves ne conditionne réellement la valeur ou le déchiffrement du flag**. `print_victory_flag()` construit son buffer de 36 octets et applique le XOR `0x41` à partir de **constantes fixes** dans le binaire (`.rodata` plus un immédiat dans l'instruction elle-même), pas à partir de l'OTP, ni du serment, ni de rien qui dépende d'une exécution réelle.

Le binaire étant non strippé, `nm -C` a suffi à repérer cette fonction par son nom explicite. Le désassemblage de cette seule fonction a révélé l'algorithme de "chiffrement" (un XOR à un octet), et une simple extraction d'octets bruts via `objdump -s -j .rodata` a donné toute la matière nécessaire. Le décodage final s'est fait en une ligne de Python, en dehors de tout contexte d'exécution du programme.

### Le point le plus important

La mise en scène des 3 rituels n'a **aucune incidence cryptographique** sur le flag. Elle sert uniquement de récit : le programme *pourrait* afficher le flag sans jamais demander d'OTP, d'offrande ou de serment, et le résultat serait identique. C'est cette absence totale de dépendance entre "logique de jeu" et "logique de déchiffrement" qui permet de contourner intégralement l'exécution : le flag n'est jamais protégé par le fait de gagner, seulement par le fait de ne pas savoir où regarder dans le binaire, et `nm` et `objdump` suffisent à le lever.

### Comment prévenir ce genre de faiblesse

La correction prioritaire serait de **rendre le déchiffrement du flag dépendant du déroulement réel du programme**, pas seulement de constantes statiques : dériver la clé XOR (ou mieux, une vraie clé de chiffrement) à partir de valeurs calculées au runtime et dépendantes d'une entrée utilisateur validée (par exemple, un hash de l'OTP réellement généré par `rand()`), plutôt qu'une constante `0x41` écrite en dur. Stripper le binaire final (`strip evala_arena libevala.so`) pour qu'un simple `nm -C` ne désigne pas directement `print_victory_flag()`. Et éviter de placer la donnée chiffrée et l'algorithme de déchiffrement tous les deux en clair dans le même binaire statique et immuable : tant que les deux sont présents ensemble et indépendants de toute donnée dynamique, l'extraction statique reste possible, quel que soit le soin apporté à la difficulté apparente du jeu.

Challenge résolu par **5KY11D01**.
