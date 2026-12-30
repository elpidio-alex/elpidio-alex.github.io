---
title: "IPNET Cyberclub: l00K_AT_m3 (Steganography)"
description: "When rockyou is not enough: trying Kali's other wordlists to open a JPEG protected by steghide."
date: 2026-02-24 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{ALWAYS_check_THE_ORTHERS_wordlIST}` |
| **Solved By** | **5KY11D01** |

---

### l00K_AT_m3 write-up

**l00K_AT_m3** presents a JPEG image.

The `file` command confirms the JPEG:

```bash
file l00K_AT_m3.jpg
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/1726959f-0d96-4fbf-8166-1a52035a6d7e.png)
{: .shadow .rounded-10 }

`stegseek --seed` confirms that a file was hidden with `steghide`:

```bash
stegseek --seed l00K_AT_m3.jpg
```

![Checking with stegseek --seed](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/ac86bd78-76e0-4ce2-b21d-10927c06c34d.png)
{: .shadow .rounded-10 }

We try the classic `rockyou.txt` wordlist, but no passphrase is found:

```bash
stegseek l00K_AT_m3.jpg /usr/share/wordlists/rockyou.txt
```

![Failure with rockyou](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/d9bb31f9-3820-4aed-ae6b-2574f8a1663f.png)
{: .shadow .rounded-10 }

rockyou is not the only wordlist on Kali. We list the others:

```bash
ls /usr/share/wordlists
```

![Wordlists available on Kali](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/capture_dcran_2026-02-24_104923.png)
{: .shadow .rounded-10 }

We try them one by one. `dnsmap.txt` fails:

```bash
stegseek l00K_AT_m3.jpg /usr/share/wordlists/dnsmap.txt
```

![Failure with dnsmap](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/9218d13b-67c0-4203-bb24-009c2ecb90df.png)
{: .shadow .rounded-10 }

`fasttrack.txt` finds the passphrase `sqlsql` and extracts `flag.txt` to `l00K_AT_m3.jpg.out`:

```bash
stegseek l00K_AT_m3.jpg /usr/share/wordlists/fasttrack.txt
```

![Success with fasttrack](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/8c84b1c5-085e-4d8d-9685-a3fee4dfd336.png)
{: .shadow .rounded-10 }

We read the extracted file:

```bash
cat l00K_AT_m3.jpg.out
```

![Reading the flag](/assets/img/posts/ipnet-cyberclub/l00k-at-m3/f0568873-766c-4a57-bf7a-996d10341956.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{ALWAYS_check_THE_ORTHERS_wordlIST}`

## How to defend against it

The passphrase `sqlsql` is short and sits in a public Kali wordlist: it was enough to try dictionaries beyond rockyou. A long, random passphrase, absent from any wordlist, is the only real protection.

---

*Challenge solved by **5KY11D01***
