---
title: "IPNET Cyberclub: Au moins ça (Steganography)"
description: "A fake PNG, a passphrase found in rockyou, then a flag encoded in Base64."
date: 2026-03-02 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{Jus73_P0ur_T3_d0nn3r_d3s_P01n7_Gr47u17s}` |
| **Solved By** | **5KY11D01** |

---

### Au moins ça write-up

**Au moins ça** provides a file announced as `.png`.

The `file` command actually reveals a **JPEG**, so we rename the file to `.jpeg`:

```bash
file AuMoins_ça.png
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image.png)
{: .shadow .rounded-10 }

For a JPEG, the classic hiding tool is `steghide`. We first confirm that a file is indeed hidden with `stegseek --seed`:

```bash
stegseek --seed AuMoins_ça.jpeg
```

![Checking with stegseek --seed](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_1.png)
{: .shadow .rounded-10 }

A seed is found: there really is a hidden file. We brute force the passphrase with `stegseek` and the `rockyou.txt` wordlist:

```bash
stegseek AuMoins_ça.jpeg /home/elpidio/Bureau/rockyou.txt
```

![Brute forcing the passphrase](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_2.png)
{: .shadow .rounded-10 }

The passphrase is `kenichi`; the file `flag.txt` is extracted to `AuMoins_ça.jpeg.out`. We read it:

```bash
cat AuMoins_ça.jpeg.out
```

![Base64-encoded content](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_3.png)
{: .shadow .rounded-10 }

The content is encoded; the trailing `==` suggests Base64. We confirm the encoding with dcode's identifier:

![Identifying the encoding](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_4.png)
{: .shadow .rounded-10 }

It is indeed Base64; we decode it:

![Base64 decoding and flag](/assets/img/posts/ipnet-cyberclub/au-moins-ca/image_5.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{Jus73_P0ur_T3_d0nn3r_d3s_P01n7_Gr47u17s}`

## How to defend against it

The string was only Base64-encoded (a reversible encoding, not encryption), and the passphrase `kenichi` is in rockyou. Use a strong passphrase and real encryption of the message, instead of a simple encoding that anyone can reverse.

---

*Challenge solved by **5KY11D01***
