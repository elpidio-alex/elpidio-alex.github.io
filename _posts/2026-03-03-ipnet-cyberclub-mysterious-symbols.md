---
title: "IPNET Cyberclub: Mysterious symbols (Steganography)"
description: "A QR code that gives a fake flag, an image hidden behind it, and Wingdings symbols to decipher."
date: 2026-03-03 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{4lw4ys_r3m3mb3r_7h1s_t00l_d3c0d3}` |
| **Solved By** | **5KY11D01** |

---

### Mysterious symbols write-up

**Mysterious symbols** presents a QR code to scan.

We read it with `zbarimg`, which decodes barcodes and QR codes from the terminal:

```bash
zbarimg mysterious_symbols.png
```

![Reading the QR code with zbarimg](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image.png)
{: .shadow .rounded-10 }

The QR code contains a message that looks like a flag, but it is explicitly marked *fake flag* (the challenge description confirms it). So we dig further. We inspect the binary with `binwalk -e`, which detects and extracts embedded files:

```bash
binwalk -e mysterious_symbols.png
```

![Extraction with binwalk](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_1.png)
{: .shadow .rounded-10 }

We list the extracted files:

![Extracted files](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_2.png)
{: .shadow .rounded-10 }

We enter the `_mysterious_symbols.png.extracted` folder:

![Contents of the extraction folder](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_3.png)
{: .shadow .rounded-10 }

Among the archives, the extracted `image.png` is what matters. We open it:

![The mysterious symbols](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_4.png)
{: .shadow .rounded-10 }

It shows symbols that look like writing: **glyphs**. On dcode, searching for "glyphs" points to the symbol-cipher tool:

![Searching on dcode](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_5.png)
{: .shadow .rounded-10 }

Comparing the symbols, they match the **Wingdings** font. We enter the symbols in the order shown in the image, then decrypt:

![Wingdings decoding and flag](/assets/img/posts/ipnet-cyberclub/mysterious-symbols/image_6.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{4lw4ys_r3m3mb3r_7h1s_t00l_d3c0d3}`

## How to defend against it

The first QR code was a decoy, and the real message was only a symbol substitution (Wingdings), trivial to recover. To protect a secret, encrypt it for real instead of relying on a symbol alphabet.

---

*Challenge solved by **5KY11D01***
