---
title: "ESIG Tech Arena CTF 2026: P0n3y_P4r4mThi3f"
description: "A leaked .bak file exposing a hardcoded JSONP callback."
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
| **Points** | 300 |
| **Target** | `https://cache-hard.ctf.esig.tg/` |
| **Flag** | `EthACTF{p4r4m_cl04k1ng_c4ch3_p01s0n_h4rd_300pts}` |
| **Solved By** | **5KY11D01** |

---

This challenge was introduced as follows:

```
Notre API de traduction JSONP est rapide. Mais un développeur a oublié de retirer du code de debug. Saurez-vous trouver la faiblesse cachée dans la normalisation des paramètres ?

[ 68 74 74 70 73 3a 2f 2f 77 77 77 2e 79 6f 75 74 75 62 65 2e 63 6f 6d 2f 77 61 74 63 68 3f 76 3d 71 71 6c 48 6d 75 32 5a 4e 49 73 26 6c 69 73 74 3d 52 44 45 4d 74 49 4f 6c 45 69 48 4a 5f 61 49 2d 68 76 63 47 4f 42 4f 39 62 77 26 69 6e 64 65 78 3d 32 ]

[68 74 74 70 73 3a 2f 2f 63 61 63 68 65 2d 68 61 72 64 2e 63 74 66 2e 65 73 69 67 2e 74 67]
```

We will try to decode all of that. We head to the dcode site and use its cipher detector to find out what cipher we are dealing with:

[Identify a cipher](https://www.dcode.fr/identification-chiffrement)

We enter the first, then the second blob, to see which cipher it is:

![The cipher detector on dcode](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_37.png)
{: .shadow .rounded-10 }

We notice that the first one is very likely **ASCII codes**.

![Detection result for the second blob](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_38.png)
{: .shadow .rounded-10 }

And it is the same for the second one, as the screenshot shows.

So we head to the ASCII code decoder here:

[ASCII code](https://www.dcode.fr/code-ascii)

We decode our two blobs one after the other:

![Decoding the first blob](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_39.png)
{: .shadow .rounded-10 }

We notice it is a link to a **YouTube** video, so we go to that link:

[Pony](https://www.youtube.com/watch?v=qqlHmu2ZNIs&list=RDEMtIOlEiHJ_aI-hvcGOBO9bw&index=2)

And we land on... a Werenoi track??? Really?

![The YouTube decoy](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_40.png)
{: .shadow .rounded-10 }

Well, you never know, maybe the flag was placed in the video comments? So we search for words like "Flag, CTF, ..." But nothing.

This lead is just a decoy.

We move on to decoding the second blob:

![Decoding the second blob](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_41.png)
{: .shadow .rounded-10 }

Ah, now we land on a platform, surely the challenge one. So we go there to see what it gives:

[ParamThief - Translation API](https://cache-hard.ctf.esig.tg/)

![The ParamThief landing page](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_42.png)
{: .shadow .rounded-10 }

So this is what the page looks like. We head to the second page with the endpoint they gave us, `/api/translate?cb=myFunc&lang=en`.

![The translate API endpoint](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_43.png)
{: .shadow .rounded-10 }

That is what it looks like. Let us go back to the home page and analyze the source:

![A comment in the page source](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_44.png)
{: .shadow .rounded-10 }

We find a rather interesting comment:

- It tells us that `.bak` files exist somewhere, but not which one.

Now we have to guess the backup file name:

- The page mentions the API: `/api/translate?cb=...`
- The matching source file is therefore probably named `translate.js`
- The most common backup convention is to append `.bak` to the full name
- So we type directly into the address bar:

    ```lisp
    https://cache-hard.ctf.esig.tg/api/translate.js.bak
    ```

- The browser downloads or displays the raw text file (nginx serves it as is, without treating it as code; that is precisely the flaw: the `.bak` extension is filtered nowhere)

![The leaked backup source](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_45.png)
{: .shadow .rounded-10 }

Bingo, here is something interesting:

- **Reading the source**: it reveals a hidden, hardcoded JSONP callback:

    ```
    const ADMIN_CB = 'Adm1n_X9k2_s3cr3t_cb';  // TODO REMOVE !!
    // If cb === ADMIN_CB -> returns the admin data
    ```

- **Direct exploitation**: it is enough to call the real API with that callback; in short, replace the value of **`cb`** with the value of ADMIN_CB in the endpoint given on the challenge front page:

    ```
    https://cache-hard.ctf.esig.tg/api/translate?cb=Adm1n_X9k2_s3cr3t_cb&lang=en
    ```

![The admin response revealing the flag](/assets/img/posts/esig-tech-arena-2026/esig-poney-paramthief/image_46.png)
{: .shadow .rounded-10 }

Two mistakes make this work: a backup file left reachable (`.bak` served as plain text), and a secret callback hardcoded in client-side JavaScript. Backups must stay out of the web root, and access control must never depend on a value shipped to the browser.

### **`EthACTF{p4r4m_cl04k1ng_c4ch3_p01s0n_h4rd_300pts}`**

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
