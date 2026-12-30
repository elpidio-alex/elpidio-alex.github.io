---
title: "IPNET Cyberclub: hidden hidden hideden (Steganography)"
description: "A flag in two parts: one in a JPEG's metadata, the other hidden with steghide."
date: 2026-03-14 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{gg_f1rst_part_y0u_just_f1nd_th3_n3xt_5432}` |
| **Solved By** | **5KY11D01** |

---

### hidden hidden hideden write-up

**hidden hidden hideden** presents a JPEG image, and the flag comes in two parts.

The `file` command confirms the JPEG and reveals a **comment** field in the metadata, which holds the first part of the flag:

```bash
file "hidden hidden hideden.jpg"
```

![The comment field in the file output](/assets/img/posts/ipnet-cyberclub/hidden-hidden-hideden/5409e2c8-83e5-490e-8ab0-11f4be4882ab.png)
{: .shadow .rounded-10 }

The second part remains. We assume a file hidden by `steghide` and brute force the passphrase with `stegseek` and the `rockyou.txt` wordlist (from the massive 2009 RockYou leak, very effective for dictionary attacks):

```bash
stegseek --crack "hidden hidden hideden.jpg" --wordlist /home/elpidio/Bureau/rockyou.txt
```

![Brute forcing the passphrase with stegseek](/assets/img/posts/ipnet-cyberclub/hidden-hidden-hideden/capture_dcran_2026-03-14_134627.png)
{: .shadow .rounded-10 }

The passphrase is `badminton`; the hidden `flag.txt` is extracted to `hidden hidden hideden.jpg.out`. We read it:

```bash
cat "hidden hidden hideden.jpg.out"
```

![Reading the extracted file](/assets/img/posts/ipnet-cyberclub/hidden-hidden-hideden/capture_dcran_2026-03-14_134959.png)
{: .shadow .rounded-10 }

We get the second part, hence the complete flag.

**Flag:** `IPNET{gg_f1rst_part_y0u_just_f1nd_th3_n3xt_5432}`

## How to defend against it

The first part sat in a `comment` field that `file` prints directly: far too exposed. And `badminton` is a trivial passphrase, cracked in seconds by dictionary. Use a long, random passphrase and, better still, encrypt the secret instead of leaving it in clear text in the metadata.

---

*Challenge solved by **5KY11D01***
