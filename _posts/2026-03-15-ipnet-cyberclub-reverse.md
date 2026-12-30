---
title: "IPNET Cyberclub: reverse (Steganography)"
description: "A text file holds the hexdump of an audio file, and the audio holds Morse code."
date: 2026-03-15 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{M0RS3ISV3RYUS3FUL}` |
| **Solved By** | **5KY11D01** |

---

### reverse write-up

**reverse** is a steganography challenge. We are given a text file, `reverse.txt`, and since steganography is the art of hiding information, the goal is to recover what is concealed inside it.

The first reflex on a stego challenge is to check the real nature of the file, because an extension can lie (a `document.pdf` can actually be an executable). The `file` command reads the *magic bytes* (the binary signature) and reports the true type:

```bash
file reverse.txt
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/reverse/capture_dcran_2026-03-15_175157.png)
{: .shadow .rounded-10 }

It really is a text file. We display it with `cat`:

```bash
cat reverse.txt
```

![Contents of the file](/assets/img/posts/ipnet-cyberclub/reverse/capture_dcran_2026-03-15_175733.png)
{: .shadow .rounded-10 }

The file actually contains the **hexdump** of another file. A hexdump is the hexadecimal representation of a file's raw bytes; the readable characters in the margin often reveal its nature. Here we spot `RIFF....WAVEfmt`, the header of a **.wav** audio file.

Rather than rebuilding the file by hand, we use **CyberChef** and its `From Hexdump` operation to regenerate the binary:

![CyberChef From Hexdump](/assets/img/posts/ipnet-cyberclub/reverse/capture_dcran_2026-03-15_180715.png)
{: .shadow .rounded-10 }

We save the result:

![Saving the reconstructed file](/assets/img/posts/ipnet-cyberclub/reverse/image__1.png)
{: .shadow .rounded-10 }

Played back in **Audacity**, the sound resembles Morse code:

![Playing the audio file in Audacity](/assets/img/posts/ipnet-cyberclub/reverse/image.png)
{: .shadow .rounded-10 }

To confirm and decode it, we feed the audio to an online Morse decoder ([Boxentriq](https://www.boxentriq.com/alphabets/morse-audio-decoder)):

![Boxentriq Morse decoder](/assets/img/posts/ipnet-cyberclub/reverse/image__2.png)
{: .shadow .rounded-10 }

![Morse decoding result](/assets/img/posts/ipnet-cyberclub/reverse/image_1.png)
{: .shadow .rounded-10 }

The decoded text is the body of the flag; the challenge description states the format to wrap it in:

![Flag format in the description](/assets/img/posts/ipnet-cyberclub/reverse/image_2.png)
{: .shadow .rounded-10 }

**Flag:** `IPNET{M0RS3ISV3RYUS3FUL}`

## How to defend against it

The information was not encrypted, only encoded (hexdump, then Morse): every layer comes off with a public tool. To protect a real secret, encrypt it with a strong algorithm and a key that does not travel with the file. You can also split the message and encrypt each fragment separately, so that no single encoding layer reveals the whole.

---

*Challenge solved by **5KY11D01***
