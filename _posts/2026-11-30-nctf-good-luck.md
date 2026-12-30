---
title: "NCTF 2026: Good Luck (keyboard OSINT + steghide brute-force)"
description: "A photo of a backlit keyboard reveals the alphabet of a password. Unsolved: the brute force was stopped before the end."
date: 2026-11-30 13:50:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, forensics]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Forensics / Steganography |
| **Flag** | `NCTF{...}` |
| **Status** | Unsolved (brute-force stopped before completion) |
| **Solved By** | **5KY11D01** |

---

![Good Luck: overview](/assets/img/posts/nctf/nctf-good-luck-01-brief.svg){: .shadow .rounded-10 }


### Good Luck write-up

A photo of a backlit keyboard leaks the character set of an analyst's password. That alphabet brute-forces the passphrase protecting a file hidden in the image (steghide), which unpacks a password-protected zip holding the flag. The trap question ("the password was typed fast, so was it short?") implies no.

> Honest write-up: the approach is fully set up and proven; the length-6 brute-force was stopped before it finished.
{: .prompt-warning }

#### File recon

The file is a 4000x3000 JPEG. Nothing is appended after the `FFD9` marker, no `PK` zip signature, no useful EXIF, so the payload is embedded in the image coefficients (steghide). `stegseek --seed` confirms it:

```
Plain size: 206.0 Byte(s) (compressed)
Encryption Algorithm: rijndael-128
Encryption Mode:      cbc
```

So a passphrase is needed, and it comes from the keyboard keys.

#### Reading the photo (the alphabet)

On this shine-through keyboard, a lit key's legend glows orange; an unlit key is grey. Zooming by quadrants, the lit keys give the password's character set, and the lit `Shift` adds uppercase and shifted symbols. Consistency check: exactly 8 unlit letters and 18 lit, accounting for all 26. Full alphabet (60 characters):

```
1 2 3 4 7 9 0 -      ! @ # $ & ( ) _
q w e u i o p a s d j k l z x c n m
Q W E U I O P A S D J K L Z X C N M
[ ; , .              { : < >
```

#### Brute-force (where it stopped)

Lengths 1 to 5 over the full 60-character alphabet are exhausted with no hit, and rockyou is negative, so the passphrase is at least 6 characters. Length 6 over the full alphabet is `60^6` (about 46.6 billion), roughly 326 GB of wordlist, impossible to store whole. An optimized pipeline (split by first character, `mp64` generating into `/dev/shm`, `stegseek` reading from RAM, double-buffered) was set up; at full speed `stegseek` runs 5-10 M/s, so about 1.5 to 4 hours of CPU. It was stopped before completion.

To finish: run the length-6 pipeline to the end to find the passphrase, then:

```bash
steghide extract -sf Good_Luck.jpg -p "<PASSPHRASE>" -xf hidden.zip
zip2john hidden.zip > hidden.hash
john --wordlist=<wordlist> hidden.hash && john --show hidden.hash
```

The zip then opens to the `NCTF{...}` flag.

#### The logic and the flaws

Not an application flaw but a visual OSINT plus password exercise. An innocent photo leaks information: the lit keys reveal the password's character set, which makes a reduced-alphabet brute-force feasible. The moral (answering the trap): a password typed in seconds is not necessarily short; here it is at least 6 characters over a rich alphabet, a huge search space.

#### Defensive takeaways

- Never leave a photo of your workstation where the keys are legible; reactive backlighting (or key wear) leaks the character set.
- Use long random passphrases (generated, not typed quickly), which keep brute-force infeasible even when the alphabet is known.
- Steghide security must not rest on a weak passphrase; prefer real encryption with a strong key.
- Lock the session: a real screen lock would have prevented exploiting a workstation left powered on.


![Good Luck: exploit run](/assets/img/posts/nctf/nctf-good-luck-02-run.svg){: .shadow .rounded-10 }

---

*Challenge by **5KY11D01***
