---
title: "NCTF 2026: MQ (0xdefault) - unsolved"
description: "81 quadratic equations in 57 unknowns over GF(2): the full analysis of an unsolved challenge."
date: 2026-11-30 12:30:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
math: true
tags: [ctf, nctf, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Crypto (MQ) |
| **Status** | **Unsolved** (documented analysis) |
| **Solved By** | **5KY11D01** |

---

![MQ: overview](/assets/img/posts/nctf/nctf-mq-0xdefault-01-brief.svg){: .shadow .rounded-10 }


> This challenge was **not solved**. The write-up documents the analysis and why the instance resisted the approaches I tried, so the reasoning is reusable.
{: .prompt-warning }

### MQ (0xdefault) write-up

A system of **81 quadratic equations in 57 unknowns over GF(2)** (`system.txt`) has a unique solution, which derives the AES-256-GCM key that opens `vault.txt`. The analysis showed:

- the system is **dense and random** (the graph of the products `x_i * x_j` is complete): no exploitable "oil-and-vinegar" structure;
- its **degree of regularity is 8**: a Groebner basis computation (PolyBoRi, Singular, msolve) would blow up the RAM (matrices over roughly 1.6 billion monomials);
- degree-2 SAT solvers (CryptoMiniSat, WDSat) behave here like **brute force** (about 2^57);
- even the reference hybrid solver (**Crossbred**) only brings the enumeration down to about 2^36, at the cost of preprocessing that does not fit in 8 GB.

Conclusion: as it stands, the instance is at roughly 2^40-plus operations, not crackable on a modest machine. The intended solution probably goes through a hint revealing a **structural weakness** of the system, or through raw compute (GPU/cluster) running Crossbred. The decryption pipeline (derive `SHA-256(solution)` then AES-256-GCM) is ready as soon as the 57 bits are known.

```
NCTF{...}  # to be completed once the system is solved
```

#### Why it is interesting anyway

MQ (Multivariate Quadratic) problems sit at the heart of several post-quantum signature schemes. This challenge is a reminder that solving a generic random MQ system is **NP-hard**, and that the practical attacks (Groebner bases, hybrid approaches, SAT) only help when the system has structure or when its parameters are small enough. A dense random instance of this size is, by design, a wall without extra information.


![MQ: exploit run](/assets/img/posts/nctf/nctf-mq-0xdefault-02-run.svg){: .shadow .rounded-10 }

---

*Challenge by **5KY11D01***
