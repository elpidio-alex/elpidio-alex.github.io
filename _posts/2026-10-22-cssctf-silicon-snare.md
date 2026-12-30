---
title: "CSSCTF 2026: Silicon Snare (Reverse)"
description: "A logic-gate schematic solved with a SAT solver."
date: 2026-10-22 11:45:00 +0000
categories: [Writeups, CSSCTF 2026]
hidden: true
tags: [ctf, cssctf, reverse, hardware, logic-gates, sat]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [CSSCTF 2026](https://ctf.cybersecurity.sydney/) |
| **Category** | Reverse / Hardware logic |
| **Difficulty** | Medium |
| **Files** | SVG schematic |
| **Flag** | `CSSCTF{01010000010000010101001101010011}` |
| **Solved By** | **5KY11D01** |

---

![Silicon Snare: overview](/assets/img/posts/cssctf/cssctf-silicon-snare-01-brief.svg){: .shadow .rounded-10 }


## Overview

The file is an SVG schematic of a logic circuit: 32 binary inputs `I00` to `I31`, arranged around a central circle called the override, feed a network of logic gates. The goal is to find the input combination that sets the override signal to `1`.

The flag is the sequence of the 32 input bits, read in the order of the schematic (`I00` first, then clockwise up to `I31`). Rather than trying the 2^32 combinations, we transcribe the circuit into boolean equations and let a SAT solver find the assignment that activates the override.

## 1. Understanding the two digits

In this circuit, there are only two possible values:

- `0` means "off" or "false";
- `1` means "on" or "true".

A wire simply carries one of these two digits from one box to another. If the wire splits at a black dot, both paths receive the same digit. A crossing without a black dot does not necessarily mean the two wires touch: you have to follow the drawing and its junctions.

## 2. Learning the box rules

The SVG legend gives four types of components. The letters at the start of their names make them recognizable: `f`, `n`, `m` and `s`.

### Box `f`: AND

The `f` box only gives `1` if **both** inputs are `1`. Think of a door that opens only if two buttons are pressed at the same time.

| Input A | Input B | Output Y |
|---:|---:|---:|
| 0 | 0 | 0 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

Equation: `Y = A AND B`.

### Box `n`: NOT

The `n` box flips the digit: `0` becomes `1`, and `1` becomes `0`. It is like an inverting switch.

| Input A | Output Y |
|---:|---:|
| 0 | 1 |
| 1 | 0 |

Equation: `Y = NOT A`.

### Box `m`: XOR

The `m` box gives `1` when its two inputs are **different**. If they are the same, it gives `0`.

| Input A | Input B | Output Y |
|---:|---:|---:|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

Equation: `Y = A XOR B`.

### Box `s`: two outputs

The `s` box is special: it produces **two outputs at once**. We must keep both, without mixing them.

- `Y0` is `1` if at least one input is `1`: `Y0 = A OR B`.
- `Y1` is `1` only if A is `1` and B is `0`: `Y1 = A AND NOT B`.

| A | B | Y0 (`A OR B`) | Y1 (`A AND NOT B`) |
|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 1 | 0 |

On the drawing, the pointed side marks input `A` and output `Y0`. The flat side marks input `B` and output `Y1`. The order matters when computing this box.

## 3. Reading the drawing like a road map

We can see each wire as a small road and each box as a crossroads that applies a rule. To redo the work without guessing:

1. Start with the 32 inputs around the circle and note their order: `I00`, `I01`, ..., `I31` clockwise.
2. Follow each wire to the first box. The names written on the boxes, such as `m00` or `f03`, serve as labels so they are not confused.
3. For each box, note the names of the signals that come in, the box type, and the name of the signal that comes out.
4. Keep going, box after box, up to the signal that drives the central override.
5. When a wire splits at a black dot, write the same signal name on all its branches: the digit does not change just because the wire splits.
6. For an `s` box, note outputs `Y0` and `Y1` separately. The legend explains which path matches each one.

A note table helps to keep track:

| Box | Type | Signal A | Signal B | Output(s) and rule |
|---|---|---|---|---|
| Example of notation, not a component of the schematic | `m` | `A` | `B` | `Y = A XOR B` |

The example row only shows how to fill in the table: for each real component, you have to read its wires on the schematic. That way, someone else can check the connections one by one instead of relying on a guess.

## 4. Having the puzzle solved

Once the boxes are transcribed, the circuit becomes a sequence of very small mathematical rules. For example, if an AND box receives the signals `x` and `z`, we write `output = x AND z`. We do the same with each box until we get the expression for the central signal.

By hand, one could try settings until the center lights up. But 32 switches give `2^32` possible combinations, more than four billion. It is much more practical to give the rules to a boolean solver (SAT/SMT). This kind of program is a settings finder: we give it the box rules and ask it to find a setting that lights up the center.

The instructions to encode are the following:

```text
Pour chaque boîte f : sortie = A AND B
Pour chaque boîte n : sortie = NOT A
Pour chaque boîte m : sortie = A XOR B
Pour chaque boîte s : Y0 = A OR B
                    Y1 = A AND NOT B

Le signal de l’override central = 1
I00 = 0
```

Full procedure:

1. Create a variable that can be `0` or `1` for each of the inputs `I00` to `I31`.
2. Also create a variable for each box output, keeping the names noted in the table.
3. Add a rule for each box, using the truth tables above.
4. Reuse the same variable everywhere a single wire splits into several branches.
5. Tell the solver that the override signal must be `1`.
6. Tell the solver that `I00` must be `0`.
7. Ask it for a solution, then read the values of `I00` to `I31` in that exact order.
8. To check the result, recompute the box outputs with the 32 found values. The central signal must end at `1`.

Fixing `I00 = 0` matters for this solution: it selects the combination asked for to form the flag. `I00` must not be placed at the end of the string: the schematic says it is the very first bit.

## 5. Result and verification

The obtained values split naturally into four groups of eight bits:

| Inputs | Found bits |
|---|---|
| `I00` to `I07` | `01010000` |
| `I08` to `I15` | `01000001` |
| `I16` to `I23` | `01010011` |
| `I24` to `I31` | `01010011` |

Assembling these groups without spaces gives the 32 bits of the flag:

```text
01010000010000010101001101010011
```

We can do an extra check by reading each group of eight bits as an ASCII character:

| Binary group | Hex value | Letter |
|---|---:|:---:|
| `01010000` | `0x50` | `P` |
| `01000001` | `0x41` | `A` |
| `01010011` | `0x53` | `S` |
| `01010011` | `0x53` | `S` |

The letters spell `PASS`. This is a good check that we kept the right order and split the bits into groups of eight. The challenge, however, asks for **the bits**, not the word `PASS`, inside the braces.

## Flag

```text
CSSCTF{01010000010000010101001101010011}
```

## The logic behind the challenge

The challenge is a hardware reversing problem: understanding a drawn combinational circuit, where each component (`f` = AND, `n` = NOT, `m` = XOR, `s` = two outputs, OR and AND-NOT) applies a simple rule, and where junction dots propagate the same signal onto several wires.

The path to the flag is to transcribe every gate and its connections, translate everything into boolean constraints, force override = 1 (and I00 = 0 to select the right combination), then ask the solver for a solution. The 32 resulting bits, read as ASCII, spell `PASS`, which confirms the order.

## Hardening and remediation

This challenge does not expose a classic software vulnerability: the lesson is that a combinational circuit, however large, is solved instantly once it is modelled correctly. To make it more resistant, an author would add sequential state (flip-flops, feedback) or schematic obfuscation; but any purely combinational logic stays within reach of a SAT solver.

## Phase summary

1. **Recon**: open the SVG, locate the 32 inputs, the override and the component legend.
2. **Transcription**: follow each wire and note the gates, their inputs and outputs.
3. **Modeling**: translate each gate into a boolean constraint.
4. **Solving**: force override = 1 and I00 = 0, run the SAT solver.
5. **Verification**: recompute the circuit, read the 32 bits (ASCII `PASS`) and form the flag.


![Silicon Snare: exploit run](/assets/img/posts/cssctf/cssctf-silicon-snare-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
