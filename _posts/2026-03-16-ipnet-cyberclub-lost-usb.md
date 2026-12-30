---
title: "IPNET Cyberclub: LOST USB (Steganography and Forensics)"
description: "Exploring the forensic image of a USB stick with FTK Imager to find what it was hiding."
date: 2026-03-16 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano, forensics]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography and Forensics |
| **Flag** | `NCTF{nEVER_Forg3t_AI_isnotapasswordMANAGER_wwwL}` |
| **Solved By** | **5KY11D01** |

---

### LOST USB write-up

**LOST USB** blends forensics and steganography. The brief sets a scene: a man died in unexplained circumstances and, during the search of his home, a USB key was found in his hand. Perhaps he had something to reveal. We are given a forensic image of the key, `USB.ad1`.

We start by checking the file type:

```bash
file USB.ad1
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/lost-usb/image.png)
{: .shadow .rounded-10 }

Nothing directly usable. We extract the readable strings with `strings`:

```bash
strings USB.ad1
```

![strings output](/assets/img/posts/ipnet-cyberclub/lost-usb/image_1.png)
{: .shadow .rounded-10 }

Near the end, one line stands out: it mentions `TheLastQuantumSearch.zip`.

![Mention of a zip archive](/assets/img/posts/ipnet-cyberclub/lost-usb/image_2.png)
{: .shadow .rounded-10 }

Rather than digging blindly, we mount the forensic image with **FTK Imager**, the reference tool for browsing digital evidence in read-only mode. It only exists for Windows, but we run it on Kali through **Wine**:

```bash
sudo apt install -y wine
sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install wine32:i386 -y
wine --version
```

![Checking the Wine version](/assets/img/posts/ipnet-cyberclub/lost-usb/image_3.png)
{: .shadow .rounded-10 }

Once FTK Imager is installed, we mount `USB.ad1` and browse the tree:

![The key's tree in FTK Imager](/assets/img/posts/ipnet-cyberclub/lost-usb/image_4.png)
{: .shadow .rounded-10 }

Inside we find the encrypted archive `TheLastQuantumSearch.zip`, a few decoy files, and a `my day` folder. The archive asks for a password. We crack it with **John the Ripper**: first convert the zip to a hash, then apply `rockyou.txt`:

```bash
zip2john TheLastQuantumSearch.zip > hash
```

![Converting the zip to a hash](/assets/img/posts/ipnet-cyberclub/lost-usb/image_5.png)
{: .shadow .rounded-10 }

```bash
john hash --wordlist=/usr/share/wordlists/rockyou.txt
```

![Cracking the password with John](/assets/img/posts/ipnet-cyberclub/lost-usb/image_6.png)
{: .shadow .rounded-10 }

The password is `volleyball`. We extract the archive and find a text file inside:

![File extracted from the archive](/assets/img/posts/ipnet-cyberclub/lost-usb/image_7.png)
{: .shadow .rounded-10 }

A hint links the victim's initials (G. R. O. K.) to the name **GROK**: the file's content is in fact the identifier of a shared conversation with the Grok AI. We open the conversation, whose ending contains an encrypted text:

![End of the Grok conversation](/assets/img/posts/ipnet-cyberclub/lost-usb/image_8.png)
{: .shadow .rounded-10 }

We run that text through CyberChef (recipe brute-force mode) and pull out the only readable sentence of the batch:

![Decoding in CyberChef](/assets/img/posts/ipnet-cyberclub/lost-usb/image_9.png)
{: .shadow .rounded-10 }

We return to the `my day` folder, so far untouched. We compare the file sizes:

```bash
ls -la
```

![File sizes in the my day folder](/assets/img/posts/ipnet-cyberclub/lost-usb/image_10.png)
{: .shadow .rounded-10 }

Every file weighs between 740 and 820 bytes, except `Day_72.txt`, which exceeds 1300. We open it:

```bash
cat Day_72.txt
```

![Contents of Day_72.txt](/assets/img/posts/ipnet-cyberclub/lost-usb/image_11.png)
{: .shadow .rounded-10 }

The file carries a surplus of trailing whitespace: the signature of **stegsnow**, which hides a message in invisible spaces and tabs. We try extracting without a key (option `-C`), with no result:

```bash
stegsnow -C Day_72.txt
```

![stegsnow extraction without a key](/assets/img/posts/ipnet-cyberclub/lost-usb/image_12.png)
{: .shadow .rounded-10 }

We then reuse the sentence recovered from the Grok conversation as the key:

```bash
stegsnow -C -p 'groK_ai_IS_n0ts4f3_DUde!' Day_72.txt
```

![The flag extracted with stegsnow](/assets/img/posts/ipnet-cyberclub/lost-usb/image_13.png)
{: .shadow .rounded-10 }

The flag finally appears.

**Flag:** `NCTF{nEVER_Forg3t_AI_isnotapasswordMANAGER_wwwL}`

## How to defend against it

This challenge chains several weaknesses: an archive password present in rockyou (`volleyball`), a decryption key left reachable in an online conversation, and a message hidden by mere end-of-line spaces (stegsnow). The lesson is in the flag itself: an AI, or a shared conversation, is not a vault. Secrets must be encrypted with a real key, kept out of public channels, and protected by passwords absent from any wordlist.

---

*Challenge solved by **5KY11D01***
