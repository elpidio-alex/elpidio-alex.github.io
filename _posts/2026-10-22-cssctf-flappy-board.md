---
title: "CSSCTF 2026: Flappy Board (Reverse)"
description: "A deterministic game solved offline and replayed to the server."
date: 2026-10-22 11:15:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, reverse, game, simulation, xorshift]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Category** | Reverse / Game simulation |
| **Difficulty** | Medium-Hard |
| **Target** | `FLAPPY BOARD` binary (ELF x86-64) + HTTP API |
| **Flag** | `CSSCTF{birdddd}` |
| **Solved By** | **5KY11D01** |

---

![Flappy Board: overview](/assets/img/posts/cssctf/cssctf-flappy-board-01-brief.svg){: .shadow .rounded-10 }


## Flag

**CSSCTF{birdddd}**

The challenge tells the story of a drone that must cross three sectors. The FLAPPY BOARD file hides a Flappy Bird style game: you have to make a bird rise between pipes without touching them.

For a CTF player: the server gives a seed and a target. We reverse the game rules, simulate the pipes and the bird in Python, compute a list of actions called a replay, then send that replay to the API.

---

## 1. What the challenge expects

The game is deterministic: with the same seed, the same pipes always appear. So there is no need to play with the mouse and hope for good reflexes. We can compute a correct run in advance.

The interesting fields given by the server are:

- **round**: sector number;
- **seed**: start number used to create the pipes;
- **target**: number of pipes to pass;
- **wait_seconds**: wait requested for this sector;
- **ticks**: number of simulated frames;
- **flaps**: indices of the frames where the wings flap.

The program has the following routes:

- **/api/attempt** opens an attempt or re-reads the session state;
- **/api/complete** receives the replay and validates the round;
- **/api/practice** and **/api/practice/check** are for practice and checking.

Important pitfall: after a round, you must send the replay to **/api/complete**. Calling **/api/attempt** again does not validate the round and may restart an attempt. You must keep the same Bearer token for the whole session.

---

## 2. Identifying the file

The provided file is at this Windows location:

~~~text
flappy_board
~~~

It is a Linux x86-64 ELF, even though the player works on Windows. On Linux or WSL, start with:

~~~bash
file flappy_board
strings -a flappy_board | grep -E 'api/|seed|flap|score|round|flag'
readelf -h flappy_board
~~~

- **file** says what kind of program we have.
- **strings** prints the readable texts hidden in the binary.
- **readelf** reads the ELF header.

The normal function names were stripped from the binary, which is common in challenges. Ghidra can disassemble and decompile the program. With radare2, we can start like this:

~~~bash
r2 -A flappy_board
~~~

Useful commands in radare2:

~~~text
izz               # afficher les chaînes
afl               # lister les fonctions détectées
axt @ str./api/complete
pdf @ <adresse>   # désassembler une fonction
~~~

We have to follow the references to the strings **/api/complete** and the game messages, then locate the code that updates the bird and the pipes. In this binary, the useful areas were near address 0x52d1 to prepare the request, 0x5465 for the completion path, 0x6c0f to initialize the game and 0x6cfe to update a frame. These addresses may change if the binary is recompiled.

---

## 3. Starting an API session

The address of the solved challenge was:

~~~text
http://34.116.80.78:8765
~~~

Example with PowerShell and curl.exe:

~~~powershell
$Base = "http://34.116.80.78:8765"
curl.exe -i -X POST "$Base/api/attempt" -H "Content-Type: application/x-www-form-urlencoded" --data ""
~~~

The response gives the state of the first round and a Bearer token. Keep the token. To re-read the state:

~~~powershell
$Token = "VOTRE_TOKEN_DE_SESSION"
curl.exe "$Base/api/attempt" -H "Authorization: Bearer $Token"
~~~

Note the values **round**, **seed**, **target** and **wait_seconds**. The seed values probably change if you restart a session: always solve the numbers of the active session.

### Shape of the validation request

The body sent to **/api/complete** looks like this:

~~~text
round=NUMERO&wait_ms=VALEUR_EN_MS&ticks=NB_FRAMES&score=POINTS&flaps=INDEX_0,INDEX_1,...
~~~

The flap indices start at zero. So flaps=17,71 means: "flap at the frame of index 17, then at the one of index 71".

Simplified PowerShell request example:

~~~powershell
$Body = "round=1&wait_ms=180000&ticks=1197&score=10&flaps=17,71,98"
curl.exe -i -X POST "$Base/api/complete" -H "Authorization: Bearer $Token" -H "Content-Type: application/x-www-form-urlencoded" --data-raw $Body
~~~

The list above is shortened and would not succeed: you must supply all the computed flaps. The server replies with the information for the next sector if the replay is valid.

---

## 4. Recovering the game rules

### 4.1 The pipes are pseudo-random, but predictable

The program's random generator is **xorshift32**. "Pseudo" means that the numbers look shuffled, but they are computed by a fixed recipe from the seed.

~~~python
x ^= (x << 13) & 0xffffffff
x ^= x >> 17
x ^= (x << 5) & 0xffffffff
x &= 0xffffffff
~~~

Each new pipe opening is:

~~~python
gap = x % 231 + 125
~~~

So the opening is between 125 and 355 units. The game first creates five pipes. When a pipe leaves the screen, it is moved further away, and the generator picks its new opening.

### 4.2 Positions are in fixed point

The program does not store positions as decimal numbers. It uses a representation called **fixed point**: 1 pixel is 256 small units.

The bird's starting position is therefore:

~~~text
240 × 256
~~~

This representation lets the solver reproduce the binary's exact computations without rounding errors.

### 4.3 Bird movement

On each frame:

- If the bird flaps, the velocity is set to -1724, then gravity adds 67. The applied velocity is then -1657.
- If the bird does not flap, gravity adds 67 to its current velocity.
- The downward velocity is capped at 2048.
- The vertical position is then increased by this velocity.

In plain words: a flap propels it upward, and gravity brings it back down.

The bird starts at y = 240 x 256. It loses if it goes out of the bounds MINY = 0xc00 and MAXY = 0x1d3ff.

### 4.4 Collision with a pipe

The pipes move left by 717 small units per frame. The program checks for a collision when the pipe is in the zone:

~~~text
0x7800 < x <= 0xd3ff
~~~

The center of the pipe opening is gap, and the center of the bird is y. The bird is safe only if these two strict inequalities hold:

~~~text
y - 0xbff > (gap - 87) × 256
y + 0xbff < (gap + 87) × 256
~~~

The strict signs matter: being right on the edge is still a collision. The solver turns these tests into an interval of allowed heights.

The score increases when the pipe is passed, when its position drops below 0x7800.

---

## 5. Finding a route without trying every click

We could try flap or no-flap on each frame. But with 1000 frames, that is about 2^1000 combinations. That is far too much.

The solver uses **dynamic programming**. Think of a map where we color all the positions where the bird could still be:

1. It keeps all the reachable heights.
2. It splits them by velocity and by the time since the last flap.
3. On each frame, it computes the possible heights after a flap and without a flap.
4. As a pipe approaches, it erases the heights that hit the pipe.
5. At the end, it walks the map backward to recover the flaps that lead to a safe path.

To go fast, the possible heights are stored in a **bitset**. It is a big integer: a bit set to 1 means "this height is possible", a bit set to 0 means "impossible". Bit-shift operations move many heights in a single operation.

The script requires at least 20 frames between two flaps. This is a margin chosen to produce spaced-out actions. It also checks the solution by replaying it frame by frame.

---

## 6. Full Python solver

Copy the program below into solver_cooldown.py. It only uses the standard library. Python 3.10 or newer is recommended for int.bit_count().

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

Run the solver from the folder where the file was saved:

~~~powershell
python .\solver_cooldown.py 676432929 10 20
~~~

The last number is the minimum delay in frames between two flaps. The solver prints JSON. The result of the first sector ends with a check similar to:

~~~json
"verification": [true, 10, 1197, "ok"]
~~~

This means: the replay survives, reaches 10 points, lasts 1197 frames and touches nothing.

---

## 7. Winning replays of the session

The numbers below are those of the session that gave the flag. A new session may give other seeds. In that case, you must solve the seeds of that new session.

### Sector 1

~~~text
round          = 1
seed           = 676432929
target         = 10
wait_seconds   = 180
ticks          = 1197
flaps          = 17,71,98,120,186,207,228,304,325,400,446,467,488,512,584,605,626,692,713,783,804,825,886,907,973,994,1015,1077,1116,1175,1196
~~~

After validation, the server gave sector 2: seed 1220319516, target 20, wait 360 seconds.

### Sector 2

~~~text
round          = 2
seed           = 1220319516
target         = 20
wait_seconds   = 360
ticks          = 2161
flaps          = 21,66,107,131,188,209,290,350,371,392,420,495,542,563,584,611,683,704,780,801,822,881,902,976,997,1018,1075,1096,1163,1222,1243,1303,1324,1381,1402,1464,1485,1547,1568,1589,1648,1669,1743,1764,1785,1848,1869,1934,1955,1976,2038,2059,2080,2139,2160
~~~

After validation, the server gave sector 3: seed 2120797070, target 30, wait 600 seconds.

### Sector 3

~~~text
round          = 3
seed           = 2120797070
target         = 30
wait_seconds   = 600
ticks          = 3125
flaps          = 12,59,97,159,187,208,291,312,333,403,424,490,511,577,598,619,676,735,756,777,806,872,893,914,982,1003,1070,1091,1153,1216,1237,1258,1279,1351,1372,1393,1457,1478,1548,1607,1628,1694,1715,1736,1759,1780,1846,1867,1936,1957,2031,2052,2073,2136,2157,2218,2239,2260,2328,2349,2409,2430,2499,2560,2581,2602,2623,2697,2718,2739,2802,2823,2844,2907,2928,2989,3025,3046,3103,3124
~~~

The final response held the URL-encoded value:

~~~text
flag=CSSCTF%7Bbirdddd%7D
~~~

In a URL, %7B means { and %7D means }. The decoded flag is:

# CSSCTF{birdddd}

---

## 8. Full submission example

Here is the first full replay:

~~~powershell
$Flaps = "17,71,98,120,186,207,228,304,325,400,446,467,488,512,584,605,626,692,713,783,804,825,886,907,973,994,1015,1077,1116,1175,1196"
$Body = "round=1&wait_ms=180000&ticks=1197&score=10&flaps=$Flaps"
curl.exe -i -X POST "$Base/api/complete" -H "Authorization: Bearer $Token" -H "Content-Type: application/x-www-form-urlencoded" --data-raw $Body
~~~

For the following rounds, replace the round number, the time in milliseconds, the number of frames, the score and the flaps. The time in milliseconds is computed as wait_seconds x 1000.

If the server rejects the replay, check in this order:

1. The solver received the seed and the target of the active round.
2. All flap indices were copied and separated by commas.
3. The indices start at zero.
4. ticks is the value printed by the solver.
5. wait_ms is wait_seconds x 1000.
6. The request targets /api/complete and uses the Bearer token of the active session.

---

## 9. CTF summary

1. **Recon**: recognize the ELF and look for the API routes with strings.
2. **Reverse**: recover the pseudo-random generator, the movement, the pipes and the collisions.
3. **Modeling**: transcribe the game rules in Python with integers.
4. **Search**: use dynamic programming and bitsets to compute a safe route.
5. **Verification**: replay the computed actions locally.
6. **Validation**: send the replay to /api/complete, then start again with the next sector's seed.
7. **Flag**: decode the final response and recover CSSCTF{birdddd}.

To remember: a game that seems to need reflexes can become a simulation problem as soon as it is deterministic and you can supply the server with a list of actions.

## The logic behind the challenge

The game looks like it needs reflexes, but it is fully deterministic: the seed fixes the sequence of pipes, and the server validates a round from a plain list of actions (the replay). So it is enough to faithfully reproduce the binary's physics to compute a winning run offline.

The path to the flag is: reverse the pseudo-random generator and the movement and collision rules, model everything with integers, search a safe trajectory with dynamic programming (bitsets), verify the replay locally, then send it to the API, sector after sector, until the flag is recovered.

## Hardening and remediation

On the server side, the weakness is that a round is validated entirely from a client-supplied replay, for a fully deterministic and replayable game. To fix this, the result must be made non-replayable offline: run the simulation server-side from timestamped and signed inputs, rate-limit the actions, bind each round to a unique nonce, and never accept a pre-computed action list as proof of play.


![Flappy Board: exploit run](/assets/img/posts/cssctf/cssctf-flappy-board-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
