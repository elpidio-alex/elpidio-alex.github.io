---
title: "IPNET Cyberclub: simple_stegano_practice (Steganography)"
description: "The steghide passphrase was in the comment field of the image's metadata."
date: 2026-03-14 12:10:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{y34h_y0u_4re_4_sm4r7_h4ck3r_!}` |
| **Solved By** | **5KY11D01** |

---

### simple_stegano_practice write-up

**simple_stegano_practice** presents a JPEG image.

The `file` command confirms the JPEG and shows a **comment** field that looks like a passphrase:

```bash
file simple_stegano_practice.jpg
```

![The comment field in the file output](/assets/img/posts/ipnet-cyberclub/simple-stegano-practice/capture_dcran_2026-03-14_140247.png)
{: .shadow .rounded-10 }

We try that comment as the passphrase with `steghide`, the classic tool for hiding a file inside a JPEG:

```bash
steghide extract -sf simple_stegano_practice.jpg
```

![Extraction with steghide](/assets/img/posts/ipnet-cyberclub/simple-stegano-practice/capture_dcran_2026-03-14_140823.png)
{: .shadow .rounded-10 }

`steghide` extracts a `flag.txt` file. We read it:

```bash
cat flag.txt
```

![Reading flag.txt](/assets/img/posts/ipnet-cyberclub/simple-stegano-practice/capture_dcran_2026-03-14_141055.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{y34h_y0u_4re_4_sm4r7_h4ck3r_!}`

## How to defend against it

Leaving the passphrase in the file's `comment` field is like leaving the key in the door: `file` shows it immediately. The passphrase must stay secret and out of the file; ideally, the secret itself is encrypted separately.

---

*Challenge solved by **5KY11D01***
