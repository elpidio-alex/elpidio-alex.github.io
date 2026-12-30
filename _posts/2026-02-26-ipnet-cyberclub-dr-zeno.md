---
title: "IPNET Cyberclub: Dr Zeno (Steganography)"
description: "Building a custom wordlist with crunch from a hint, then cracking the steghide passphrase."
date: 2026-02-26 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{dUmps73r_d1v1nG_&&_w0rdl1sT_c4N_H3lp_y0u_t0_r3tri3v3_p4ssssw0r$$D}` |
| **Solved By** | **5KY11D01** |

---

### Dr Zeno write-up

**Dr Zeno** is a steganography challenge delivered as a zip archive.

We extract the archive:

```bash
unzip "Dr. Zeno.zip"
```

![Extracting the archive](/assets/img/posts/ipnet-cyberclub/dr-zeno/186ce282-46dc-43ce-a117-a2200bae125a.png)
{: .shadow .rounded-10 }

The file `Dr Zeno.jpg` comes out. We rename it to avoid the space in the name:

```bash
mv "Dr. Zeno.jpg" zeno.jpg
```

![Renaming the file](/assets/img/posts/ipnet-cyberclub/dr-zeno/758c5398-ed82-4222-96bb-0291d653a5e7.png)
{: .shadow .rounded-10 }

We check the real type:

```bash
file zeno.jpg
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/dr-zeno/0ca3bde6-0106-47f9-b203-75519b6b25fb.png)
{: .shadow .rounded-10 }

It is a JPEG. We confirm that a file is hidden with `steghide` using `stegseek --seed`:

```bash
stegseek --seed zeno.jpg
```

![Checking with stegseek --seed](/assets/img/posts/ipnet-cyberclub/dr-zeno/55b6e0bd-0a42-4069-8d84-b73e8bf8fb22.png)
{: .shadow .rounded-10 }

A seed is found: a file really was hidden. Rather than testing wordlists blindly, the challenge description gives a precise hint about the passphrase:

![Hint from the description](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_002310.png)
{: .shadow .rounded-10 }

So we build a custom wordlist with `crunch`, which generates every 6-to-7 character combination over the given alphabet:

```bash
crunch 6 7 '!#$&-0345_degotz9' -o dump.txt
```

![Generating the wordlist with crunch](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_002922.png)
{: .shadow .rounded-10 }

We run `stegseek` with this targeted dictionary:

```bash
stegseek zeno.jpg dump.txt
```

![Cracking with the custom wordlist](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_003302.png)
{: .shadow .rounded-10 }

The passphrase is `33333-e`; the file `pass.txt` is extracted to `zeno.jpg.out`. We read it:

```bash
cat zeno.jpg.out
```

![Reading the extracted file](/assets/img/posts/ipnet-cyberclub/dr-zeno/capture_dcran_2026-02-26_003537.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{dUmps73r_d1v1nG_&&_w0rdl1sT_c4N_H3lp_y0u_t0_r3tri3v3_p4ssssw0r$$D}`

## How to defend against it

The passphrase, although not trivial, followed a pattern described in the brief, which made it possible to generate a targeted wordlist with crunch. A truly random and long passphrase, outside any guessable pattern, resists this kind of attack far better.

---

*Challenge solved by **5KY11D01***
