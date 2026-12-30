---
title: "IPNET Cyberclub: Intelligent dois-tu (Steganography)"
description: "A QR code hidden in the bit planes of a PNG, revealed with StegSolve."
date: 2026-03-15 12:30:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{qr_c0d3_is_v3rry_us3full_625465}` |
| **Solved By** | **5KY11D01** |

---

### Intelligent dois-tu write-up

**Intelligent dois-tu** presents a PNG image, `intelligent_dois_tu_!.png`.

The `file` command confirms the PNG:

```bash
file "intelligent_dois_tu_!.png"
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/intelligent-dois-tu/capture_dcran_2026-03-15_185839.png)
{: .shadow .rounded-10 }

The file is heavy (about 4.5 MB). An online forensic analysis ([Forensically](https://29a.ch/photo-forensics/)) already hints at a QR code hidden in the image. To bring it out cleanly, we open the image in **StegSolve** and scroll through the bit planes:

![QR code revealed in StegSolve](/assets/img/posts/ipnet-cyberclub/intelligent-dois-tu/image.png)
{: .shadow .rounded-10 }

The QR code appears. We scan it to obtain the flag:

![The flag after reading the QR code](/assets/img/posts/ipnet-cyberclub/intelligent-dois-tu/6cd2f22a-b5a3-44d0-9535-8dea68b6b2d0.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{qr_c0d3_is_v3rry_us3full_625465}`

## How to defend against it

The QR code encodes the information, it does not encrypt it: once revealed, it is read in a single scan. The content of the QR code should be encrypted before being hidden, so that a mere scan is not enough.

---

*Challenge solved by **5KY11D01***
