---
title: "ESIG Tech Arena CTF 2026: Web warm-up"
description: "Robots.txt is not an access control."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, web]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | ESIG Tech Arena CTF 2026 |
| **Category** | Web |
| **Team** | Chibrax2000 |
| **Target** | `https://chal-8-web-warmup.ctf.esig.tg/` |
| **Flag** | `ESIGctf{r0b0ts_d1sclos3}` |
| **Solved By** | **5KY11D01** |

---

This web challenge pointed us to the site:

[Agence C4ST - Portal](https://chal-8-web-warmup.ctf.esig.tg/)

The landing page showed this straight away:

![Landing page of the C4ST portal](/assets/img/posts/esig-tech-arena-2026/esig-web-warmup/image.png)
{: .shadow .rounded-10 }

Visiting robots.txt, we get:

![Contents of robots.txt](/assets/img/posts/esig-tech-arena-2026/esig-web-warmup/image_1.png)
{: .shadow .rounded-10 }

So we have two endpoints here. We head to the admin endpoint via this URL:

[chal-8-web-warmup.ctf.esig.tg](https://chal-8-web-warmup.ctf.esig.tg/admin-8f2a/)

![The admin page revealing the flag](/assets/img/posts/esig-tech-arena-2026/esig-web-warmup/image_2.png)
{: .shadow .rounded-10 }

The lesson is simple: `robots.txt` is not a security control. Hiding a path there only advertises it. Access control must be enforced on the server, not by asking crawlers politely to stay away.

### **`ESIGctf{r0b0ts_d1sclos3}`**

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
