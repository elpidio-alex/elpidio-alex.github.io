---
title: "ESIG Tech Arena CTF 2026: Crypto warm-up"
description: "Nested Base64 is encoding, not encryption."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, crypto]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | ESIG Tech Arena CTF 2026 |
| **Category** | Cryptography |
| **Team** | Chibrax2000 |
| **Flag** | `ESIGctf{b4s3_64_fun}` |
| **Solved By** | **5KY11D01** |

---

This crypto challenge is introduced as follows:

![The challenge brief](/assets/img/posts/esig-tech-arena-2026/esig-crypto-warmup/image_47.png)
{: .shadow .rounded-10 }

So we unpack the `crypto_warmup.zip` file with `unzip` and find a `message.txt` file inside, which we then read with `cat`:

![The base64 message](/assets/img/posts/esig-tech-arena-2026/esig-crypto-warmup/image_48.png)
{: .shadow .rounded-10 }

We decode this message, which clearly looks like base64, so we echo the text and pipe it into `base64 -d`.

We notice that the result is still base64, and this happens twice in a row.

So we decode it three times in total before reaching the flag:

![The flag after three base64 decodes](/assets/img/posts/esig-tech-arena-2026/esig-crypto-warmup/image_49.png)
{: .shadow .rounded-10 }

The takeaway: base64 is an encoding, not encryption. Nested layers of it only obscure data, they never protect it. Anyone can peel them back in seconds.

### **`ESIGctf{b4s3_64_fun}`**

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
