---
title: "NCTF 2026: Breach Investigation (network forensics)"
description: "Tracing an infection through a network capture, from the downloaded script to the exfiltrated data."
date: 2026-11-30 09:00:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, forensics]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Forensics (network) |
| **Flag** | `NCTF{k3yl0gg3r_3xf1ltr4t10n_c00k13s}` |
| **Solved By** | **5KY11D01** |

---

![Breach Investigation: overview](/assets/img/posts/nctf/nctf-forensics-breach-01-brief.svg){: .shadow .rounded-10 }


### Breach Investigation write-up

We are given a network capture, `nctf_breach_investigation.pcapng`. Scenario: a hotel workstation is infected; a script downloaded from a command-and-control (C2) server quietly collects data and exfiltrates it. We have to recover the flag.

#### Tools

- Wireshark (or `tshark` on the command line), Python for decoding.

#### Reconnaissance

1. Open the capture in Wireshark. 288 packets. Start with **Statistics -> Conversations** and **Statistics -> Protocol Hierarchy**: we see HTTP and a lot of DNS.
2. Follow the HTTP streams (`Follow -> HTTP Stream`). We spot:
   - a `GET /keylogger.py`: the victim (`192.168.1.50`) downloads a script from the C2 `nctf-hotel.thm` (`192.168.1.100`);
   - many `GET /collect` requests carrying a header **`Cookie: nctf_data=<base64>`**.
3. The **64 DNS requests** to legitimate domains are a **decoy** (noise meant to hide the real exfiltration, which goes through the HTTP cookies).

#### Understanding the mechanism

The `keylogger.py` script recovered from the capture shows the exfiltration logic: each keystroke is **XORed** with a key, then **base64-encoded**, and sent in the `nctf_data` cookie. The key is the concatenation of two pieces visible in the script: `NCTF2026S3cr3t` + `K3yL0gg3r!` = `NCTF2026S3cr3tK3yL0gg3r!`.

#### Exploitation (reconstruction)

We extract every `nctf_data=` cookie (36 values), base64-decode them, XOR with the key, and reassemble the keystrokes in order.

```python
import base64

key = b"NCTF2026S3cr3tK3yL0gg3r!"
# cookies = list of base64 nctf_data=... values in packet order
cookies = [ ... ]  # extracted from the capture (tshark -Y http.cookie ...)

out = b""
for c in cookies:
    raw = base64.b64decode(c)
    out += bytes(b ^ key[j % len(key)] for j, b in enumerate(raw))
print(out.decode(errors="replace"))
```

Extracting the cookies on the command line:

```bash
tshark -r nctf_breach_investigation.pcapng -Y 'http.cookie' \
  -T fields -e http.cookie | sed -n 's/.*nctf_data=//p'
```

Reassembling the decoded keystrokes reveals the flag typed by the victim.

#### The logic behind the challenge

This challenge models a real "low and slow" exfiltration technique: rather than opening a suspicious connection, the malware reuses a perfectly mundane channel (HTTP requests with cookies) to leak data piece by piece. The flood of DNS requests to legitimate domains is a **decoy**: a hurried analyst wastes time on them while the useful information is elsewhere. The "crypto" used (fixed-key XOR plus base64) provides no real security; it is just **obfuscation**, but it is enough to dodge a plaintext read. The heart of the challenge is methodological: sort the protocols, spot the abnormal channel (the cookie that changes on every request), and recover the key straight from the artifact (the downloaded script).

#### How to defend against it

On the defensive side, watch **behavioral anomalies** rather than signatures alone: a workstation emitting hundreds of high-entropy cookies toward a never-seen domain is detectable by an IDS/NDR and by DLP (Data Loss Prevention) rules. Segment the network (a hotel guest machine should not reach the Internet freely), force outbound traffic through a proxy that logs and inspects HTTP headers, and block DNS/HTTP to uncategorized domains. Finally, the execution of downloaded scripts (`keylogger.py`) should be prevented by application allow-listing and process logging (EDR), so that the C2 download raises an alert before any exfiltration.


![Breach Investigation: exploit run](/assets/img/posts/nctf/nctf-forensics-breach-02-run.svg){: .shadow .rounded-10 }

---

*Challenge solved by **5KY11D01***
