---
title: "IPNET Cyberclub: Gnɔŋou (Steganography)"
description: "No steghide this time: a Word document embedded in an image, found with strings and binwalk."
date: 2026-02-28 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{1_w4nt_to_s33_w0m4n_1n_cyber_77654}` |
| **Solved By** | **5KY11D01** |

---

### Gnɔŋou write-up

**Gnɔŋou** is a steganography challenge. We are given an image, `Gnonou.jpg`, and we must recover the information hidden inside it.

First we check the real nature of the file with `file`, which reads the *magic bytes* (the binary signature):

```bash
file Gnonou.jpg
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_192419.png)
{: .shadow .rounded-10 }

It really is a JPEG image. To hide data inside a JPEG, the classic tool is `steghide`, protected by a passphrase. `stegseek` automates the brute force of that passphrase, and its `--seed` option is mainly useful to check whether a file was actually hidden with `steghide`:

```bash
stegseek --seed Gnonou.jpg
```

![Checking with stegseek --seed](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_192708.png)
{: .shadow .rounded-10 }

No seed was found: nothing was hidden through `steghide`. We switch approach with `strings`, which extracts the readable strings from a binary:

```bash
strings Gnonou.jpg
```

![strings output, part 1](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_192954.png)
{: .shadow .rounded-10 }

![strings output, part 2](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_193410.png)
{: .shadow .rounded-10 }

The last line mentions a **.docx** file (a Word document), a sign that another file is embedded. We confirm it and extract it with `binwalk` (the `-e` option automatically extracts detected files):

```bash
binwalk -e Gnonou.jpg
```

![Extraction with binwalk](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_193927.png)
{: .shadow .rounded-10 }

A zip archive is extracted. We list the contents, then enter the extraction folder:

```bash
ls
cd _Gnonou.jpg.extracted
ls
```

![Extraction folder](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_194717.png)
{: .shadow .rounded-10 }

Inside we find the document `woman_in_cyber.docx`. Opened in Word, it shows only a paragraph of Latin text:

![Opening the Word document](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_195024.png)
{: .shadow .rounded-10 }

Selecting all the text (`Ctrl + A`) reveals hidden text (the same color as the background): the flag.

![Hidden text revealed by Ctrl + A](/assets/img/posts/ipnet-cyberclub/gnongou/capture_dcran_2026-02-28_195332.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{1_w4nt_to_s33_w0m4n_1n_cyber_77654}`

## How to defend against it

Two weaknesses stack up here: the text was simply masked by its color (a `Ctrl + A` reveals it), and the document was embedded in the image without encryption (binwalk extracts it in one command). To truly protect the secret, encrypt it with a strong algorithm instead of relying on visual concealment.

---

*Challenge solved by **5KY11D01***
