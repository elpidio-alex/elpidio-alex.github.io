---
title: "CSSCTF 2026 : Silicon Snare (Reverse)"
date: 2026-10-13 11:45:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, reverse, hardware, logic-gates, sat]
---

## Le défi, expliqué simplement

Imagine 32 petits interrupteurs. Chacun peut être éteint (`0`) ou allumé (`1`). Ils sont appelés `I00`, `I01`, …, `I31`.

Les interrupteurs envoient leurs signaux dans un grand labyrinthe de petites boîtes. Chaque boîte applique une règle très simple : certaines boîtes combinent deux signaux, d’autres en inversent un. À la fin, tous ces chemins arrivent au cercle au milieu du dessin.

Le but est de trouver quels interrupteurs allumer pour que le cercle central s’allume. Le texte du schéma appelle ce cercle l’**override** et précise qu’il s’active quand son signal vaut `1`.

Le flag attendu est la liste des 32 réglages, dans l’ordre indiqué par le dessin : `I00` d’abord, puis dans le sens horaire jusqu’à `I31`.

## 1. Comprendre les deux chiffres

Dans ce circuit, il n’y a que deux valeurs possibles :

- `0` veut dire « éteint » ou « faux » ;
- `1` veut dire « allumé » ou « vrai ».

Un fil transporte simplement un de ces deux chiffres d’une boîte à l’autre. Si le fil se sépare à un point noir, les deux chemins reçoivent le même chiffre. Un croisement sans point noir ne signifie pas forcément que les deux fils se touchent : il faut suivre le dessin et sa jonction.

## 2. Apprendre les règles des boîtes

La légende du SVG donne quatre types de composants. Les lettres au début de leurs noms permettent de les reconnaître : `f`, `n`, `m` et `s`.

### Boîte `f` : ET

La boîte `f` ne donne `1` que si **les deux** entrées valent `1`. Pense à une porte qui s’ouvre seulement si deux boutons sont pressés en même temps.

| Entrée A | Entrée B | Sortie Y |
|---:|---:|---:|
| 0 | 0 | 0 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

Équation : `Y = A AND B`.

### Boîte `n` : NON

La boîte `n` retourne le chiffre : `0` devient `1`, et `1` devient `0`. C’est comme un interrupteur inverseur.

| Entrée A | Sortie Y |
|---:|---:|
| 0 | 1 |
| 1 | 0 |

Équation : `Y = NOT A`.

### Boîte `m` : XOR

La boîte `m` donne `1` quand ses deux entrées sont **différentes**. Si elles sont pareilles, elle donne `0`.

| Entrée A | Entrée B | Sortie Y |
|---:|---:|---:|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

Équation : `Y = A XOR B`.

### Boîte `s` : deux sorties

La boîte `s` est spéciale : elle produit **deux sorties à la fois**. Il faut garder les deux, sans les mélanger.

- `Y0` vaut `1` si au moins une entrée vaut `1` : `Y0 = A OR B`.
- `Y1` vaut `1` seulement si A vaut `1` et B vaut `0` : `Y1 = A AND NOT B`.

| A | B | Y0 (`A OR B`) | Y1 (`A AND NOT B`) |
|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 1 | 0 |

Sur le dessin, le côté pointu indique l’entrée `A` et la sortie `Y0`. Le côté plat indique l’entrée `B` et la sortie `Y1`. L’ordre est important pour calculer cette boîte.

## 3. Lire le dessin comme un plan de routes

On peut voir chaque fil comme une petite route et chaque boîte comme un carrefour qui applique une règle. Pour refaire le travail sans deviner :

1. Commencer par les 32 entrées autour du cercle et repérer leur ordre : `I00`, `I01`, …, `I31` dans le sens horaire.
2. Suivre chaque fil jusqu’à la première boîte. Les noms inscrits sur les boîtes, comme `m00` ou `f03`, servent d’étiquettes pour ne pas les confondre.
3. Pour chaque boîte, noter les noms des signaux qui entrent, le type de boîte et le nom du signal qui en sort.
4. Continuer ainsi, boîte après boîte, jusqu’au signal qui commande l’override central.
5. Quand un fil se sépare sur un point noir, écrire le même nom de signal sur toutes ses branches : le chiffre ne change pas juste parce que le fil se sépare.
6. Pour une boîte `s`, noter les sorties `Y0` et `Y1` séparément. La légende explique quel chemin correspond à chacune.

Un tableau de notes aide à ne pas perdre le fil :

| Boîte | Type | Signal A | Signal B | Sortie(s) et règle |
|---|---|---|---|---|
| Exemple de notation, pas un composant du schéma | `m` | `A` | `B` | `Y = A XOR B` |

La ligne d’exemple montre seulement comment remplir le tableau : pour chaque composant réel, il faut lire ses fils sur le schéma. Ainsi, quelqu’un d’autre peut contrôler les connexions une par une au lieu de se fier à une supposition.

## 4. Faire résoudre le casse-tête

Une fois les boîtes recopiées, le circuit devient une suite de règles mathématiques très petites. Par exemple, si une boîte ET reçoit les signaux `x` et `z`, on écrit `sortie = x AND z`. On fait la même chose avec chaque boîte jusqu’à obtenir l’expression du signal central.

À la main, on pourrait essayer des réglages jusqu’à ce que le centre s’allume. Mais 32 interrupteurs donnent `2^32` combinaisons possibles, soit plus de quatre milliards. Il est beaucoup plus pratique de donner les règles à un solveur booléen (SAT/SMT). Ce type de programme est un chercheur de réglages : on lui donne les règles des boîtes et on lui demande de trouver un réglage qui allume le centre.

Les instructions à encoder sont les suivantes :

```text
Pour chaque boîte f : sortie = A AND B
Pour chaque boîte n : sortie = NOT A
Pour chaque boîte m : sortie = A XOR B
Pour chaque boîte s : Y0 = A OR B
                    Y1 = A AND NOT B

Le signal de l’override central = 1
I00 = 0
```

Procédure complète :

1. Créer une variable qui peut valoir `0` ou `1` pour chacune des entrées `I00` à `I31`.
2. Créer aussi une variable pour chaque sortie de boîte, en conservant les noms relevés dans le tableau.
3. Ajouter une règle pour chaque boîte, en utilisant les tables de vérité ci-dessus.
4. Réutiliser la même variable partout où un même fil se divise en plusieurs branches.
5. Dire au solveur que le signal de l’override doit être `1`.
6. Dire au solveur que `I00` doit être `0`.
7. Lui demander une solution, puis lire les valeurs de `I00` à `I31` dans cet ordre exact.
8. Pour vérifier le résultat, recalculer les sorties de boîte avec les 32 valeurs trouvées. Le signal au centre doit finir à `1`.

Fixer `I00 = 0` est important pour cette résolution : cela sélectionne la combinaison demandée pour former le flag. Il ne faut pas placer `I00` à la fin de la chaîne : le schéma dit que c’est le tout premier bit.

## 5. Résultat et vérification

Les valeurs obtenues se séparent naturellement en quatre groupes de huit bits :

| Entrées | Bits trouvés |
|---|---|
| `I00` à `I07` | `01010000` |
| `I08` à `I15` | `01000001` |
| `I16` à `I23` | `01010011` |
| `I24` à `I31` | `01010011` |

En assemblant ces groupes sans espaces, on obtient les 32 bits du flag :

```text
01010000010000010101001101010011
```

On peut faire un contrôle supplémentaire en lisant chaque groupe de huit bits comme un caractère ASCII :

| Groupe binaire | Valeur hexadécimale | Lettre |
|---|---:|:---:|
| `01010000` | `0x50` | `P` |
| `01000001` | `0x41` | `A` |
| `01010011` | `0x53` | `S` |
| `01010011` | `0x53` | `S` |

Les lettres forment `PASS`. C’est un bon contrôle pour vérifier qu’on a gardé le bon ordre et qu’on a séparé les bits par groupes de huit. Le challenge demande toutefois de mettre **les bits**, pas le mot `PASS`, entre accolades.

## Flag

```text
CSSCTF{01010000010000010101001101010011}
```

---

*Challenge résolu par **5KY11D01***
