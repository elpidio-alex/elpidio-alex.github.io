---
title: "IPNET Cyberclub: Steg2grow (Steganography)"
description: "A file hidden in a JPEG with steghide, behind an empty passphrase: stegseek extracts it on the first try."
date: 2026-02-23 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{U_catch_m3_suBMIT_7HEFLAGTOGETURPOINT}` |
| **Solved By** | **5KY11D01** |

---

### Steg2grow write-up

**Steg2grow** presents a JPEG image.

The `file` command confirms the JPEG:

```bash
file steg2grow.jpg
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/steg2grow/cce9c2b4-049a-4429-9dde-22d57703fcc8.png)
{: .shadow .rounded-10 }

`stegseek --seed` confirms that a file was hidden with `steghide`:

```bash
stegseek --seed steg2grow.jpg
```

![Checking with stegseek --seed](/assets/img/posts/ipnet-cyberclub/steg2grow/c274c41e-a7be-44c1-a32d-8007fe29a70f.png)
{: .shadow .rounded-10 }

We run `stegseek` with `rockyou.txt`. The tool extracts the hidden file: the passphrase was actually **empty** (the file was protected with no password):

```bash
stegseek steg2grow.jpg rockyou.txt
```

![Extraction with stegseek](/assets/img/posts/ipnet-cyberclub/steg2grow/d5b434d3-e576-4d1c-8b43-06d8e1bef4b0.png)
{: .shadow .rounded-10 }

The file `flag.txt` is extracted to `steg2grow.jpg.out`. We read it:

```bash
cat steg2grow.jpg.out
```

![Reading the flag](/assets/img/posts/ipnet-cyberclub/steg2grow/1514570e-06ed-4b05-acdc-df7cca2a2575.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{U_catch_m3_suBMIT_7HEFLAGTOGETURPOINT}`

## How to defend against it

The file was hidden with an empty passphrase: any attempt extracts it immediately. Always protect hidden content with a strong passphrase, and ideally encrypt the secret itself.

---

*Challenge solved by **5KY11D01***
