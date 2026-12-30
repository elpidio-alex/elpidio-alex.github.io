---
title: "IPNET Cyberclub: A Mail To You (Steganography)"
description: "An e-mail that looks like spam hides a message: spammimic decodes it."
date: 2026-03-10 12:00:00 +0000
categories: [Writeups, IPNET Cyberclub]
hidden: true
tags: [ctf, ipnet-cyberclub, stegano]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET Cyberclub |
| **Category** | Steganography |
| **Flag** | `IPNET{g00d_w4y_to_encode_4_m41l_m3ss4g3}` |
| **Solved By** | **5KY11D01** |

---

### A Mail To You write-up

**A Mail To You** is a steganography challenge from the club. We are shown an email that could easily pass for spam, and that is the hint: the message is hidden inside that spam.

Some tools encode a message into a fake junk email whose structure and wording imitate real spam. The same tool performs the reverse operation and recovers the hidden message. The online tool `spammimic` does exactly that.

Link: [spammimic - decode](https://www.spammimic.com/decode.shtml)

We copy the email body, paste it into the field, and click `decode`. We get:

```text
Elle est super cette option pour envoyer mon message codé, elle code mon message en se servant de messages spams ! Ah oui, j'oubliais, En2eavor te passe un message : IPNET{g00d_w4y_to_encode_4_m41l_m3ss4g3}
```

The decoded message contains the flag.

**Flag:** `IPNET{g00d_w4y_to_encode_4_m41l_m3ss4g3}`

## How to defend against it

This challenge relies on hiding the channel, not on real encryption: anyone who knows `spammimic` recovers the message. To protect real information, encrypt it with a strong algorithm and a key that does not travel with the message. Steganography can then act as an extra layer, but never as the only protection.

---

*Challenge solved by **5KY11D01***
