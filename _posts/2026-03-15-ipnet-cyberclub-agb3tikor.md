---
title: "IPNET Cyberclub: agb3tikor (Steganography)"
description: "A repeating pattern that hides a relief: solving a stereogram with StegSolve."
date: 2026-03-15 12:20:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{wh4t_d0_y0u_kn0wn_4bou7_st3r3ogr4m_?}` |
| **Solved By** | **5KY11D01** |

---

### agb3tikor write-up

**agb3tikor** is a steganography challenge. We receive an image named `agb3tikor.bmp`.

The `file` command confirms the BMP format:

```bash
file agb3tikor.bmp
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_170817.png)
{: .shadow .rounded-10 }

We open the image. It does not look ordinary: it resembles a stack of repeated patterns.

```bash
open agb3tikor.bmp
```

![Opening the image](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_171342.png)
{: .shadow .rounded-10 }

To analyze an image from every angle (bit planes, separated RGB channels, color filters), we use **StegSolve**, a steganography classic:

```bash
java -jar Stegsolve.jar
```

![Launching StegSolve](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_172709.png)
{: .shadow .rounded-10 }

We open `agb3tikor.bmp` and scroll through the planes; above all, its **Stereogram Solver** option reveals the message:

![Solving the stereogram](/assets/img/posts/ipnet-cyberclub/agb3tikor/capture_dcran_2026-03-15_174026.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{wh4t_d0_y0u_kn0wn_4bou7_st3r3ogr4m_?}`

The flag was hidden in a **stereogram**: a slight shift of the pixels inside a repeating pattern encodes a depth map. The text is not written in the image, it is concealed in the structure of the pattern and appears in relief once the stereogram is solved.

## How to defend against it

The stereogram is clever but it is still mere concealment: a public solver breaks it. To protect a real secret, split the message and encrypt each fragment separately, so that no single layer is enough to reveal it.

---

*Challenge solved by **5KY11D01***
