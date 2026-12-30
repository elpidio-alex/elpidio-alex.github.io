---
title: "NCTF 2026: adzogbo (Active Directory boot2root)"
description: "An Active Directory domain attacked one weak password after another. Unsolved: the last account held out."
date: 2026-11-30 13:40:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, active-directory]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | NCTF 2026 (Togo National CTF) |
| **Category** | Boot2Root / Active Directory (200 pts) |
| **Flag** | `NCTF{...}` |
| **Status** | Unsolved (blocked on the `j.olympio` password; instance expired) |
| **Solved By** | **5KY11D01** |

---

![adzogbo: overview](/assets/img/posts/nctf/nctf-adzogbo-01-brief.svg){: .shadow .rounded-10 }


### adzogbo write-up

A Samba Active Directory domain controller (`ADZOGBO.LOCAL`, `10.100.28.100`) exposed over the team WireGuard VPN, with LDAP and SMB. The path is step-by-step weak-password cracking up to the account that holds the confidential access. A foothold and three accounts fell; `j.olympio` resisted before the instance expired.

> Honest write-up: the intended path is confirmed up to the final account.
{: .prompt-warning }

#### Recon and foothold

A full scan confirms a domain controller (LDAP/SMB/Kerberos, no SSH/WinRM/web). Anonymous SMB exposes a `public` share whose `welcome.txt` lists the logins (`a.mensah`, `k.eyadema`, `d.agbeko`, `svc-backup`, `j.olympio`). Anonymous LDAP read leaks a password in a description:

```
sAMAccountName: svc-backup
description: Backup service account - Temp pwd: Backup2026!
```

Authenticated as `svc-backup` (via LDAPS, since cleartext authenticated bind is refused), it is just a Domain User: no exploitable share, SPN, AS-REP, DCSync, or delegated ACL (all checked).

#### Kerberos brute-force

Account lockout is disabled (`lockoutThreshold = 0`), a clear hint. Kerberos AS-REQ brute-force (far faster than SMB) with a targeted `[Word][Year or 123]!` list cracks three accounts:

```
[+] VALID: a.mensah:Welcome123!
[+] VALID: k.eyadema:Winter2025!
[+] VALID: d.agbeko:Spring2026!
```

Two pitfalls worth noting: impacket's `getKerberosTGT` is not thread-safe (use multiprocessing), and a full `/tmp` tmpfs blocked writes until cleared.

#### The target and the wall

Probing for hidden shares reveals `Confidential`, which returns `ACCESS_DENIED` (it exists) to every cracked account. LDAP shows `j.olympio` (Junior Olympio) is the "Project manager - Confidential access", so only he can read the flag share. His password is not seasonal, not based on Junior/Project/Confidential, and not in the top of rockyou under the `[Word][digits]!` scheme. The DC began throttling Kerberos requests, then the instance expired. To finish on a fresh instance: a deeper hybrid wordlist against `j.olympio` with a fast tool like `kerbrute`, then read `\\DC\Confidential` once the password drops.

#### The logic and the flaws

Realistic AD misconfigurations chained together. (1) **Anonymous LDAP read** plus a **cleartext password in an account description** (`svc-backup`) is the entry point. (2) A **weak, predictable password policy** (`[Word][Year or 123]!`) with **lockout disabled** makes brute-force the intended path; three accounts fall immediately. (3) A **sensitive SMB share** (`Confidential`) protected only by a single user's weak password, so confidentiality rests entirely on a guessable secret. No technical escalation (DCSync, Kerberoast, AS-REP, ACL abuse) exists; the path is password cracking.

#### How to fix every flaw

- **Disable anonymous LDAP bind** and never store passwords in descriptions; audit and purge `description`/`info`/`comment` fields.
- **Enforce a real password policy** (length, complexity, ban `Season+Year+!` schemes and compromised passwords) and force "temporary" passwords to change.
- **Enable account lockout** (and smart lockout) and monitor Kerberos/SMB failure spikes.
- **Service accounts:** use gMSAs (long managed passwords) and least privilege, not a trivial password.
- **The `Confidential` share:** do not rest confidentiality on one weak user password; encrypt sensitive data, restrict by group, log access, and move such data off the DC.


![adzogbo: exploit run](/assets/img/posts/nctf/nctf-adzogbo-02-run.svg){: .shadow .rounded-10 }

---

*Challenge by **5KY11D01***
