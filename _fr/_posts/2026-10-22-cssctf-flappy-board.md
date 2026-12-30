---
title: "CSSCTF 2026 : Flappy Board (Reverse)"
description: "Un jeu déterministe résolu hors ligne et rejoué au serveur."
date: 2026-10-22 11:15:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, reverse, game, simulation, xorshift]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Catégorie** | Reverse / Simulation de jeu |
| **Difficulté** | Moyen-Difficile |
| **Cible** | binaire `FLAPPY BOARD` (ELF x86-64) + API HTTP |
| **Flag** | `CSSCTF{birdddd}` |
| **Résolu par** | **5KY11D01** |

---

![Flappy Board : aperçu](/assets/img/posts/cssctf/cssctf-flappy-board-01-brief.svg){: .shadow .rounded-10 }


## Flag

**CSSCTF{birdddd}**

Le challenge raconte l’histoire d’un drone qui doit traverser trois secteurs. Le fichier FLAPPY BOARD cache un jeu de type Flappy Bird : il faut faire monter un oiseau entre des tuyaux sans les toucher.

Pour un CTF player : le serveur donne un seed et une cible. On reverse les règles du jeu, on simule les tuyaux et l’oiseau en Python, on calcule une liste d’actions appelée replay, puis on envoie ce replay à l’API.

---

## 1. Ce que le challenge attend

Le jeu est déterministe : avec le même seed, les mêmes tuyaux apparaissent toujours. Il n’est donc pas nécessaire de jouer à la souris et d’espérer avoir de bons réflexes. On peut calculer une partie correcte à l’avance.

Les champs intéressants fournis par le serveur sont :

- **round** : numéro du secteur ;
- **seed** : nombre de départ utilisé pour créer les tuyaux ;
- **target** : nombre de tuyaux à passer ;
- **wait_seconds** : attente demandée pour ce secteur ;
- **ticks** : nombre de frames simulées ;
- **flaps** : indices des frames où l’on fait battre les ailes.

Le programme contient les routes suivantes :

- **/api/attempt** ouvre une tentative ou relit l’état de la session ;
- **/api/complete** reçoit le replay et valide la manche ;
- **/api/practice** et **/api/practice/check** servent à l’entraînement et à la vérification.

Piège important : après une manche, il faut envoyer le replay à **/api/complete**. Appeler à nouveau **/api/attempt** ne valide pas la manche et peut redémarrer une tentative. Il faut garder le même Bearer token pendant toute la session.

---

## 2. Identifier le fichier

Le fichier fourni est à cet emplacement Windows :

~~~text
flappy_board
~~~

C’est un ELF Linux x86-64, même si le joueur travaille sur Windows. Sous Linux ou WSL, commencer par :

~~~bash
file flappy_board
strings -a flappy_board | grep -E 'api/|seed|flap|score|round|flag'
readelf -h flappy_board
~~~

- **file** dit quel type de programme on a.
- **strings** affiche les textes lisibles qui sont cachés dans le binaire.
- **readelf** lit l’en-tête ELF.

Les noms normaux des fonctions ont été retirés du binaire, ce qui arrive souvent dans les challenges. Ghidra peut désassembler et décompiler le programme. Avec radare2, on peut commencer ainsi :

~~~bash
r2 -A flappy_board
~~~

Commandes utiles dans radare2 :

~~~text
izz               # afficher les chaînes
afl               # lister les fonctions détectées
axt @ str./api/complete
pdf @ <adresse>   # désassembler une fonction
~~~

Il faut suivre les références aux chaînes **/api/complete** et aux messages du jeu, puis repérer le code de mise à jour de l’oiseau et des tuyaux. Dans ce binaire, les zones utiles étaient proches de l’adresse 0x52d1 pour préparer la requête, 0x5465 pour le chemin de complétion, 0x6c0f pour initialiser le jeu et 0x6cfe pour mettre à jour une frame. Ces adresses peuvent changer si le binaire est recompilé.

---

## 3. Commencer une session API

L’adresse du challenge résolu était :

~~~text
http://34.116.80.78:8765
~~~

Exemple avec PowerShell et curl.exe :

~~~powershell
$Base = "http://34.116.80.78:8765"
curl.exe -i -X POST "$Base/api/attempt" -H "Content-Type: application/x-www-form-urlencoded" --data ""
~~~

La réponse donne l’état de la première manche et un Bearer token. Garder le token. Pour relire l’état :

~~~powershell
$Token = "VOTRE_TOKEN_DE_SESSION"
curl.exe "$Base/api/attempt" -H "Authorization: Bearer $Token"
~~~

Noter les valeurs **round**, **seed**, **target** et **wait_seconds**. Les valeurs de seed changent probablement si on recommence une session : toujours résoudre les nombres de la session active.

### Forme de la requête de validation

Le corps envoyé à **/api/complete** ressemble à ceci :

~~~text
round=NUMERO&wait_ms=VALEUR_EN_MS&ticks=NB_FRAMES&score=POINTS&flaps=INDEX_0,INDEX_1,...
~~~

Les indices de flaps commencent à zéro. Ainsi, flaps=17,71 veut dire : « flap à la frame d’indice 17, puis à celle d’indice 71 ».

Exemple simplifié de requête PowerShell :

~~~powershell
$Body = "round=1&wait_ms=180000&ticks=1197&score=10&flaps=17,71,98"
curl.exe -i -X POST "$Base/api/complete" -H "Authorization: Bearer $Token" -H "Content-Type: application/x-www-form-urlencoded" --data-raw $Body
~~~

La liste ci-dessus est raccourcie et ne réussirait pas : il faut fournir tous les flaps calculés. Le serveur répond avec les informations du secteur suivant si le replay est valide.

---

## 4. Retrouver les règles du jeu

### 4.1 Les tuyaux sont pseudo-aléatoires, mais prévisibles

Le générateur aléatoire du programme est **xorshift32**. « Pseudo » signifie que les nombres ont l’air mélangés, mais qu’ils sont calculés par une recette fixe à partir du seed.

~~~python
x ^= (x << 13) & 0xffffffff
x ^= x >> 17
x ^= (x << 5) & 0xffffffff
x &= 0xffffffff
~~~

Chaque nouvelle ouverture de tuyau vaut :

~~~python
gap = x % 231 + 125
~~~

Donc l’ouverture est comprise entre 125 et 355 unités. Le jeu crée d’abord cinq tuyaux. Quand un tuyau sort de l’écran, il est déplacé plus loin, et le générateur choisit sa nouvelle ouverture.

### 4.2 Les positions sont en virgule fixe

Le programme ne stocke pas les positions sous forme de nombres décimaux. Il utilise une représentation appelée **virgule fixe** : 1 pixel vaut 256 petites unités.

La position de départ de l’oiseau est donc :

~~~text
240 × 256
~~~

Cette représentation permet au solveur de reproduire les calculs exacts du binaire sans erreurs d’arrondi.

### 4.3 Mouvement de l’oiseau

À chaque frame :

- Si l’oiseau flap, la vitesse est mise à -1724, puis la gravité ajoute 67. La vitesse appliquée est alors -1657.
- Si l’oiseau ne flap pas, la gravité ajoute 67 à sa vitesse actuelle.
- La vitesse vers le bas est limitée à 2048.
- La position verticale est ensuite augmentée de cette vitesse.

En langage simple : flap le propulse vers le haut, et la gravité le ramène vers le bas.

L’oiseau commence à y = 240 × 256. Il perd s’il sort des limites MINY = 0xc00 et MAXY = 0x1d3ff.

### 4.4 Collision avec un tuyau

Les tuyaux se déplacent vers la gauche de 717 petites unités par frame. Le programme contrôle la collision lorsque le tuyau est dans la zone :

~~~text
0x7800 < x <= 0xd3ff
~~~

Le centre de l’ouverture du tuyau est gap, et le centre de l’oiseau est y. L’oiseau est sauf seulement si ces deux inégalités strictes sont vraies :

~~~text
y - 0xbff > (gap - 87) × 256
y + 0xbff < (gap + 87) × 256
~~~

Les signes stricts sont importants : être juste sur le bord est encore une collision. Le solveur transforme ces tests en un intervalle de hauteurs permises.

Le score augmente quand le tuyau est passé, lorsque sa position devient inférieure à 0x7800.

---

## 5. Trouver une route sans essayer tous les clics

On pourrait tester flap ou ne pas flap à chaque frame. Mais avec 1000 frames, cela fait environ 2^1000 combinaisons. C’est beaucoup trop.

Le solveur utilise une **programmation dynamique**. Pense à une carte où l’on colorie toutes les positions où l’oiseau pourrait encore se trouver :

1. Il garde toutes les hauteurs atteignables.
2. Il les sépare selon la vitesse et le délai depuis le dernier flap.
3. À chaque frame, il calcule les hauteurs possibles après un flap et sans flap.
4. À l’approche d’un tuyau, il efface les hauteurs qui touchent le tuyau.
5. À la fin, il remonte la carte à l’envers pour retrouver les flaps qui mènent à un chemin sûr.

Pour aller vite, les hauteurs possibles sont stockées dans un **bitset**. C’est un grand nombre entier : un bit à 1 signifie « cette hauteur est possible », un bit à 0 signifie « impossible ». Les opérations de décalage sur les bits déplacent beaucoup de hauteurs en une seule opération.

Le script demande au moins 20 frames entre deux flaps. C’est une marge choisie pour produire des actions espacées. Il vérifie aussi la solution en la rejouant frame par frame.

---

## 6. Solveur Python complet

Copier le programme ci-dessous dans solver_cooldown.py. Il n’utilise que la bibliothèque standard. Python 3.10 ou plus récent est recommandé pour int.bit_count().

~~~python
import json
import sys

MASK = 0xffffffff
MINY = 0xc00
MAXY = 0x1d3ff
H = MAXY - MINY + 1
FULL = (1 << H) - 1
G = 67
FV = -1657
GAP = 20  # minimum de frames entre deux flaps

def xs(s):
    s ^= (s << 13) & MASK
    s ^= s >> 17
    s ^= (s << 5) & MASK
    return s & MASK

def move(bits, delta):
    return bits << delta if delta >= 0 else bits >> (-delta)

def allow(g):
    lo = (g - 87) * 256 + 0xbff + 1 - MINY
    hi = (g + 87) * 256 - 0xbff - 1 - MINY
    return max(0, lo), min(H - 1, hi)

def setup(seed, target):
    pipes = []
    for i in range(5):
        seed = xs(seed)
        pipes.append([(1040 + 270 * i) * 256, seed % 231 + 125, False])

    allowed_by_tick = [None]
    score = 0
    initial_gaps = [p[1] for p in pipes]

    for tick in range(1, 6000):
        for pipe in pipes:
            pipe[0] -= 717

        active = [
            pipe[1] for pipe in pipes
            if 0x7800 < pipe[0] <= 0xd3ff
        ]
        if len(active) > 1:
            raise RuntimeError("Deux tuyaux se chevauchent")

        allowed_by_tick.append(allow(active[0]) if active else None)

        for pipe in pipes:
            if not pipe[2] and pipe[0] < 0x7800:
                pipe[2] = True
                score += 1

        for pipe in pipes:
            if pipe[0] < -0x4400:
                pipe[0] = max(other[0] for other in pipes) + 0x10e00
                seed = xs(seed)
                pipe[1] = seed % 231 + 125
                pipe[2] = False

        if score >= target:
            return allowed_by_tick, tick, initial_gaps

    raise RuntimeError("La cible n'a pas été atteinte")

def transition(states, interval):
    next_states = {}

    for (velocity, cooldown), bits in states.items():
        # Premier choix : ne pas flapper.
        new_velocity = min(velocity + G, 2048)
        moved = move(bits, new_velocity) & FULL
        if moved:
            new_cooldown = min(GAP, cooldown + 1)
            key = (new_velocity, new_cooldown)
            next_states[key] = next_states.get(key, 0) | moved

        # Deuxième choix : flapper si le délai minimum est passé.
        if cooldown >= GAP:
            moved = move(bits, FV) & FULL
            if moved:
                key = (FV, 0)
                next_states[key] = next_states.get(key, 0) | moved

    # Quand un tuyau est devant nous, ne garder que les hauteurs sûres.
    if interval:
        lo, hi = interval
        mask = ((1 << (hi - lo + 1)) - 1) << lo
        for key in list(next_states):
            next_states[key] &= mask
            if not next_states[key]:
                del next_states[key]

    return next_states

def has(bits, index):
    return index >= 0 and bool((bits >> index) & 1)

def backtrack(history, state, start_tick):
    y, velocity, cooldown = state
    actions = []

    for j in range(len(history) - 1, 0, -1):
        previous = history[j - 1]
        index = y - MINY
        found = None

        # Essayer d'abord de remonter un pas sans flap.
        if cooldown > 0:
            if cooldown == GAP:
                allowed_previous_cooldowns = range(GAP - 1, GAP + 1)
            else:
                allowed_previous_cooldowns = (cooldown - 1,)

            for (old_velocity, old_cooldown), bits in previous.items():
                if old_cooldown not in allowed_previous_cooldowns:
                    continue
                if min(old_velocity + G, 2048) != velocity:
                    continue
                if has(bits, index - velocity):
                    found = (y - velocity, old_velocity, old_cooldown, 0)
                    break

        # Sinon, remonter un pas avec flap.
        if found is None and cooldown == 0 and velocity == FV:
            previous_y = y - FV
            previous_index = previous_y - MINY
            for (old_velocity, old_cooldown), bits in previous.items():
                if old_cooldown >= GAP and has(bits, previous_index):
                    found = (previous_y, old_velocity, old_cooldown, 1)
                    break

        if found is None:
            raise RuntimeError(("Impossible de remonter le chemin", start_tick + j, state))

        y, velocity, cooldown, did_flap = found
        actions.append((start_tick + j, did_flap))

    actions.reverse()
    return (y, velocity, cooldown), actions

def verify(seed, flaps, ticks):
    pipes = []
    for i in range(5):
        seed = xs(seed)
        pipes.append([(1040 + 270 * i) * 256, seed % 231 + 125, False])

    y = 240 * 256
    velocity = 0
    score = 0
    flap_set = set(flaps)
    last_flap = -GAP

    for tick in range(1, ticks + 1):
        flap = tick - 1 in flap_set

        if flap and tick - 1 - last_flap < GAP:
            return False, score, tick, "flaps trop rapprochés"
        if flap:
            last_flap = tick - 1

        velocity = (-1724 if flap else velocity) + 67
        velocity = min(velocity, 2048)
        y += velocity

        if y < MINY or y > MAXY:
            return False, score, tick, "mur"

        for pipe in pipes:
            pipe[0] -= 717

        for x, gap, _scored in pipes:
            if 0x7800 < x <= 0xd3ff:
                safe = (
                    y - 0xbff > (gap - 87) * 256
                    and y + 0xbff < (gap + 87) * 256
                )
                if not safe:
                    return False, score, tick, "tuyau"

        for pipe in pipes:
            if not pipe[2] and pipe[0] < 0x7800:
                pipe[2] = True
                score += 1

        for pipe in pipes:
            if pipe[0] < -0x4400:
                pipe[0] = max(other[0] for other in pipes) + 0x10e00
                seed = xs(seed)
                pipe[1] = seed % 231 + 125
                pipe[2] = False

    return True, score, ticks, "ok"

def solve(seed, target):
    allowed_by_tick, end_tick, initial_gaps = setup(seed, target)

    # Etat de départ : oiseau à 240 pixels, vitesse nulle.
    states = {(0, GAP): 1 << (240 * 256 - MINY)}
    snapshots = {0: states.copy()}
    stride = 50

    for tick in range(1, end_tick + 1):
        states = transition(states, allowed_by_tick[tick])
        if not states:
            raise RuntimeError(("Aucun chemin survivant", tick))
        if tick % stride == 0:
            snapshots[tick] = states.copy()

    # Choisir un état final atteignable puis remonter les choix.
    key = max(states, key=lambda k: states[k].bit_count())
    index = (states[key] & -states[key]).bit_length() - 1
    current = (index + MINY, key[0], key[1])
    actions = []
    now = end_tick

    while now:
        start = max(tick for tick in snapshots if tick < now)
        history = [snapshots[start].copy()]
        for tick in range(start + 1, now + 1):
            history.append(transition(history[-1], allowed_by_tick[tick]))
        current, segment_actions = backtrack(history, current, start)
        actions = segment_actions + actions
        now = start

    flaps = [tick - 1 for tick, did_flap in actions if did_flap]
    return {
        "seed": seed,
        "initial_gaps": initial_gaps,
        "ticks": end_tick,
        "score": target,
        "flaps": flaps,
        "verification": verify(seed, flaps, end_tick),
    }

if __name__ == "__main__":
    if len(sys.argv) > 3:
        GAP = int(sys.argv[3])

    seed = int(sys.argv[1])
    target = int(sys.argv[2]) if len(sys.argv) > 2 else 10
    print(json.dumps(solve(seed, target)))
~~~

Lancer le solveur depuis le dossier où le fichier a été enregistré :

~~~powershell
python .\solver_cooldown.py 676432929 10 20
~~~

Le dernier nombre est le délai minimum en frames entre deux flaps. Le solveur imprime du JSON. Le résultat du premier secteur finit par une vérification semblable à :

~~~json
"verification": [true, 10, 1197, "ok"]
~~~

Cela signifie : le replay survit, atteint 10 points, dure 1197 frames et ne touche rien.

---

## 7. Replays gagnants de la session

Les nombres ci-dessous sont ceux de la session qui a donné le flag. Une nouvelle session peut donner d’autres seeds. Dans ce cas, il faut résoudre les seeds de cette nouvelle session.

### Secteur 1

~~~text
round          = 1
seed           = 676432929
target         = 10
wait_seconds   = 180
ticks          = 1197
flaps          = 17,71,98,120,186,207,228,304,325,400,446,467,488,512,584,605,626,692,713,783,804,825,886,907,973,994,1015,1077,1116,1175,1196
~~~

Après validation, le serveur a donné le secteur 2 : seed 1220319516, cible 20, attente 360 secondes.

### Secteur 2

~~~text
round          = 2
seed           = 1220319516
target         = 20
wait_seconds   = 360
ticks          = 2161
flaps          = 21,66,107,131,188,209,290,350,371,392,420,495,542,563,584,611,683,704,780,801,822,881,902,976,997,1018,1075,1096,1163,1222,1243,1303,1324,1381,1402,1464,1485,1547,1568,1589,1648,1669,1743,1764,1785,1848,1869,1934,1955,1976,2038,2059,2080,2139,2160
~~~

Après validation, le serveur a donné le secteur 3 : seed 2120797070, cible 30, attente 600 secondes.

### Secteur 3

~~~text
round          = 3
seed           = 2120797070
target         = 30
wait_seconds   = 600
ticks          = 3125
flaps          = 12,59,97,159,187,208,291,312,333,403,424,490,511,577,598,619,676,735,756,777,806,872,893,914,982,1003,1070,1091,1153,1216,1237,1258,1279,1351,1372,1393,1457,1478,1548,1607,1628,1694,1715,1736,1759,1780,1846,1867,1936,1957,2031,2052,2073,2136,2157,2218,2239,2260,2328,2349,2409,2430,2499,2560,2581,2602,2623,2697,2718,2739,2802,2823,2844,2907,2928,2989,3025,3046,3103,3124
~~~

La réponse finale contenait la valeur URL-encodée :

~~~text
flag=CSSCTF%7Bbirdddd%7D
~~~

Dans une URL, %7B veut dire { et %7D veut dire }. Le flag décodé est :

# CSSCTF{birdddd}

---

## 8. Exemple de soumission complète

Voici le premier replay complet :

~~~powershell
$Flaps = "17,71,98,120,186,207,228,304,325,400,446,467,488,512,584,605,626,692,713,783,804,825,886,907,973,994,1015,1077,1116,1175,1196"
$Body = "round=1&wait_ms=180000&ticks=1197&score=10&flaps=$Flaps"
curl.exe -i -X POST "$Base/api/complete" -H "Authorization: Bearer $Token" -H "Content-Type: application/x-www-form-urlencoded" --data-raw $Body
~~~

Pour les manches suivantes, remplacer le numéro de round, le temps en millisecondes, le nombre de frames, le score et les flaps. Le temps en millisecondes se calcule avec wait_seconds × 1000.

Si le serveur refuse le replay, vérifier dans cet ordre :

1. Le solveur a reçu le seed et le target de la manche active.
2. Tous les indices de flaps ont été copiés et séparés par des virgules.
3. Les indices commencent à zéro.
4. ticks est la valeur affichée par le solveur.
5. wait_ms vaut wait_seconds × 1000.
6. La requête vise /api/complete et utilise le Bearer token de la session active.

---

## 9. Résumé CTF

1. **Recon** : reconnaître l’ELF et chercher les routes API avec strings.
2. **Reverse** : retrouver le générateur pseudo-aléatoire, le mouvement, les tuyaux et les collisions.
3. **Modélisation** : recopier les règles du jeu en Python avec des entiers.
4. **Recherche** : employer la programmation dynamique et les bitsets pour calculer une route sûre.
5. **Vérification** : rejouer localement les actions calculées.
6. **Validation** : envoyer le replay à /api/complete, puis recommencer avec le seed du secteur suivant.
7. **Flag** : décoder la réponse finale et récupérer CSSCTF{birdddd}.

À retenir : un jeu qui semble demander des réflexes peut devenir un problème de simulation dès qu’il est déterministe et qu’on peut fournir au serveur une liste d’actions.

## La logique du challenge

Le jeu paraît exiger des réflexes, mais il est entièrement déterministe : le seed fixe la suite des tuyaux, et le serveur valide une manche à partir d'une simple liste d'actions (le replay). Il suffit donc de reproduire fidèlement la physique du binaire pour calculer une partie gagnante hors ligne.

Le chemin jusqu'au flag est : reverser le générateur pseudo-aléatoire et les règles de mouvement et de collision, modéliser le tout en entiers, chercher une trajectoire sûre par programmation dynamique (bitsets), vérifier le replay localement, puis l'envoyer à l'API, secteur après secteur, jusqu'à récupérer le flag.

## Comment corriger la faille

Côté serveur, la faille est que la validation d'une manche repose entièrement sur un replay fourni par le client, pour un jeu entièrement déterministe et rejouable. Pour corriger cela, il faut rendre le résultat non rejouable hors ligne : exécuter la simulation côté serveur à partir d'entrées horodatées et signées, limiter la cadence des actions, lier chaque manche à un nonce unique, et ne jamais accepter une liste d'actions calculée à l'avance comme preuve de jeu.


![Flappy Board : exécution](/assets/img/posts/cssctf/cssctf-flappy-board-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
