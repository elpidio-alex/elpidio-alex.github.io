---
title: "ESIG Tech Arena CTF 2026: Z3r0 for Str1pp&d"
description: "A flag sitting in a stripped binary's strings."
date: 2026-10-02 12:00:00 +0000
categories: [Writeups, ESIG Tech Arena CTF 2026]
hidden: true
tags: [ctf, esig-tech-arena, reverse]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | ESIG Tech Arena CTF 2026 |
| **Category** | Reverse |
| **Team** | Chibrax2000 |
| **Flag** | `EthACTF{stripped_but_not_broken}` |
| **Solved By** | **5KY11D01** |

---

The challenge comes as a Zip archive named GAN.zip, with the description `Just a simple malware`. We extract the contents with `unzip`. Here is the command output:

![Extracting the archive](/assets/img/posts/esig-tech-arena-2026/esig-zero-for-stripped/image_59.png)
{: .shadow .rounded-10 }

We notice a file named `04_stripped` placed inside a GAN folder.

We move into the GAN folder with `cd`, then inspect the file with `file`. Here is the output:

![Identifying the binary with file](/assets/img/posts/esig-tech-arena-2026/esig-zero-for-stripped/image_60.png)
{: .shadow .rounded-10 }

As with any reverse challenge, the first thing to try is that the flag might sit in the binary in clear text, XORed, or encrypted. In short, let us check the binary.

To do this, we use the `strings` command and pipe its output into `grep`. The final command is:

```bash
 strings 04_stripped | grep CTF
```

Here is the output of that command:

![The flag found with strings and grep](/assets/img/posts/esig-tech-arena-2026/esig-zero-for-stripped/image_61.png)
{: .shadow .rounded-10 }

So the flag was sitting directly in the binary.

Despite the "stripped" label, stripping only removes symbol names, not string literals. A hardcoded flag stays in the `.rodata` section and a single `strings | grep` reveals it. Secrets should never be embedded in a shipped binary in the first place.

### **`EthACTF{stripped_but_not_broken}`**

> *Yonde itadaki arigatogozaimasu: thank you for reading.*

---

*Challenge solved by **5KY11D01***
