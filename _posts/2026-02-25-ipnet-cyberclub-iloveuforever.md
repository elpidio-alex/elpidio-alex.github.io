---
title: "IPNET Cyberclub: Iloveuforever (Steganography)"
description: "No wordlist works: the steghide passphrase was sitting in the image's readable strings."
date: 2026-02-25 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{easyyy_right_??}` |
| **Solved By** | **5KY11D01** |

---

### Iloveuforever write-up

**Iloveuforever** is delivered as a zip archive. We extract it:

```bash
unzip iloveuforever.zip
```

![Extracting the archive](/assets/img/posts/ipnet-cyberclub/iloveuforever/003df8da-b2ed-4858-a576-df5799a14ff4.png)
{: .shadow .rounded-10 }

The file `iloveuforever.jpg` comes out. We confirm the type:

```bash
file iloveuforever.jpg
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/iloveuforever/c6e5aa20-992b-4806-a3b3-e3f48c0160f2.png)
{: .shadow .rounded-10 }

`stegseek --seed` confirms that a file was hidden with `steghide`:

```bash
stegseek --seed iloveuforever.jpg
```

![Checking with stegseek --seed](/assets/img/posts/ipnet-cyberclub/iloveuforever/capture_dcran_2026-02-25_233544.png)
{: .shadow .rounded-10 }

rockyou yields nothing; we then run through the other native Kali wordlists (`dnsmap`, `fasttrack`, `john.lst`, `nmap.lst`, `sqlmap`, `wifite`), all without success:

```bash
stegseek iloveuforever.jpg /usr/share/wordlists/rockyou.txt
```

![The classic wordlists fail](/assets/img/posts/ipnet-cyberclub/iloveuforever/b989b165-da5e-4e28-bce7-17441f533962.png)
{: .shadow .rounded-10 }

So the passphrase is not in a dictionary: maybe it is hidden elsewhere in the file. We first look at the metadata with `exiftool` (nothing unusual):

```bash
exiftool iloveuforever.jpg
```

![Metadata with exiftool](/assets/img/posts/ipnet-cyberclub/iloveuforever/76c82b59-1bbe-4584-85e7-ec2b898cd52d.png)
{: .shadow .rounded-10 }

Then we extract the readable strings with `strings`:

```bash
strings iloveuforever.jpg
```

![strings output](/assets/img/posts/ipnet-cyberclub/iloveuforever/capture_dcran_2026-02-25_235435.png)
{: .shadow .rounded-10 }

One line stands out among an image's strings: `iloveuforevermyvalentine`.

![The suspicious string](/assets/img/posts/ipnet-cyberclub/iloveuforever/capture_dcran_2026-02-25_235615.png)
{: .shadow .rounded-10 }

We try it as the passphrase with `steghide`:

```bash
steghide extract -sf iloveuforever.jpg
```

![Extraction with steghide](/assets/img/posts/ipnet-cyberclub/iloveuforever/1efbb105-82f5-4991-bf08-48a5ed28ecf2.png)
{: .shadow .rounded-10 }

It was indeed the passphrase; `steghide` extracts `flag.txt`. We read it:

```bash
cat flag.txt
```

![Reading the flag](/assets/img/posts/ipnet-cyberclub/iloveuforever/e81c966d-7424-4167-97fd-e95f1b64ed64.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{easyyy_right_??}`

## How to defend against it

The passphrase had been inserted in clear text among the file's readable strings (via an `echo`), so `strings` reveals it. Never leave the passphrase inside the file; and if you must, at least encrypt it, even if that only slows an analyst down.

---

*Challenge solved by **5KY11D01***
