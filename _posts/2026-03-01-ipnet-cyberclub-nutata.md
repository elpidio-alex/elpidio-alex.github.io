---
title: "IPNET Cyberclub: Nutata (Steganography)"
description: "An audio file whose flag is written in the spectrogram, visible in Audacity."
date: 2026-03-01 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography (audio) |
| **Flag** | `IPNET{gg_n3t}` |
| **Solved By** | **5KY11D01** |

---

### Nutata write-up

**Nutata** presents an audio file, `nutata.wav`.

The `file` command confirms that it is indeed an audio file:

```bash
file nutata.wav
```

![Output of the file command](/assets/img/posts/ipnet-cyberclub/nutata/image.png)
{: .shadow .rounded-10 }

The audio-forensics reflex: open the file in **Audacity** and inspect its **spectrogram**. A spectrogram is the visual representation of a signal's frequencies over time; it is a classic place to hide a drawing or text. We switch to the spectrogram view:

![The flag in the spectrogram](/assets/img/posts/ipnet-cyberclub/nutata/image_1.png)
{: .shadow .rounded-10 }

The flag is written directly in the spectrum.

**Flag:** `IPNET{gg_n3t}`

## How to defend against it

A message painted into the spectrogram becomes visible as soon as the right view is opened. To protect the information, encrypt it before encoding it into the audio signal.

---

*Challenge solved by **5KY11D01***
