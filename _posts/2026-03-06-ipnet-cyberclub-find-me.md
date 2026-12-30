---
title: "IPNET Cyberclub: Find Me (Steganography)"
description: "A PDF that is really a PNG, and a QR code read from the command line with zbarimg."
date: 2026-03-06 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{a_qr_C0d_4lw4ys_h4s_s0m37h1n9_1n_17}` |
| **Solved By** | **5KY11D01** |

---

### Find Me write-up

**Find Me** is a steganography challenge: we receive a file named `Find_Me.pdf` and must find the information hidden inside it.

First we check the real type of the file with `file`:

```bash
file Find_Me.pdf
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_151425.png)
{: .shadow .rounded-10 }

Surprise: it is not a PDF but a **PNG** image. This is exactly why the real type always has to be checked. We rename the file with `mv`:

```bash
mv Find_Me.pdf Find_Me.png
```

![Renaming with mv](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_152150.png)
{: .shadow .rounded-10 }

We open it:

```bash
open Find_Me.png
```

![Opening the image](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_152613.png)
{: .shadow .rounded-10 }

It is a QR code. Instead of scanning it with a phone, we read it from the command line with `zbarimg`, which detects and decodes the barcodes and QR codes in an image:

```bash
zbarimg Find_Me.png
```

![Reading the QR code with zbarimg](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_153122.png)
{: .shadow .rounded-10 }

![The flag in the output](/assets/img/posts/ipnet-cyberclub/find-me/capture_dcran_2026-03-06_153312.png)
{: .shadow .rounded-10 }

In the middle of some Russian text, the flag is hidden.

**Flag:** `IPNET{a_qr_C0d_4lw4ys_h4s_s0m37h1n9_1n_17}`

## How to defend against it

Changing the extension protects nothing: `file` reveals the real type in a single command. And a QR code encodes the information, it does not encrypt it: any reader returns it. For a real secret, encrypt the content before encoding it, and never rely on a mere extension change.

---

*Challenge solved by **5KY11D01***
