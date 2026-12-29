---
title: "One Project Required, Five Delivered: My First-Year Python Sprint"
description: "The professor listed five projects and asked for one. I built all five: network auditing, monitoring, capture analysis and fibre-optic quotes. Here is how they work, and the bugs I found in them in December."
date: 2026-08-01 18:00:00 +0000
last_modified_at: 2026-12-29 21:00:00 +0000
categories: [Projects]
tags: [python, tkinter, nmap, scapy, wireshark, mysql, ids, cyberpyaudit, netsentinel, cyberforge, cybernetaudit, fibersim]
image:
  path: /assets/img/posts/python-sprint/cover.png
  alt: "Screenshots of the five applications: CyberPyAudit, NetSentinel, CyberForge, CyberNetAudit and FiberSim"
---

The professor presented five projects. The instructions were simple: pick **one** and present it.

I built all five.

I even announced it on LinkedIn: a Python sprint, five applications, fifteen days. I did not make the fifteen days. Here is what I built, what stopped me, and what I discovered five months later when I reopened my own code.

> This article is dated from the end of the sprint, 1 August 2026. It was updated on 29 December 2026, after all five projects were audited and fixed.
{: .prompt-info }

## At a Glance

| Item | Details |
|:---|:---|
| **Projects** | CyberPyAudit, NetSentinel, CyberForge, CyberNetAudit, FiberSim |
| **Type** | Desktop applications in Python, with Tkinter |
| **Context** | CSC 242, Algorithms and Structured Programming with Python II, first year at IPNet Institute of Technology |
| **Supervisor** | Mr. SHABAN |
| **Work** | Solo, with the assistance of the Claude AI |
| **Period** | 8 July to 1 August 2026 |
| **Grade** | 18/20 at the presentation |
| **Tests** | 51 automated tests, added in December |
| **Code** | Five public repositories, [linked at the end](#the-code) |
{: .wrap-table }

## Before Windows, the Console

At IPNet, first-year programming comes in two stages.

The first course, **CSC 241**, starts with algorithms and ends with structured programming in Python: variables, loops, functions, modules. No windows, no mouse. In January 2026, I submitted two console programs for it:

| Program | What it follows | Menu steps |
|:---|:---|:---:|
| **CHRONIGUARD** | A patient, from registration to archiving | 10 |
| **PATERSON** | A student, from admission to graduation | 12 |

This is CHRONIGUARD's home screen (the interface is in French):

```text
 -------------------------------------------------------------------
|         Welcome to CHRONIGUARD patients managing system           |
 -------------------------------------------------------------------
------------------------------------------------------
|1- Enregistrer un patient                           |
|2- Prendre les constantes vitales d'un patient      |
|3- Affecter un médécin à un patient                 |
|4- Prendre les symptômes d'un patient               |
|5- Relever les analyses et examens d'un patient     |
|6- Faire le diagnostic d'un patient                 |
|7- Donner un traitement à un patient                |
|8- Facturation patient                              |
|9- Archivage patient                                |
|10- Fin du programme                                |
------------------------------------------------------
Que voulez vous faire ?
```

The code is split into modules, one per step. That was the whole point of the course, and it does it well. But read these programs again today and their limits are obvious:

- **Nothing survives.** The patient is stored in a Python dictionary. Close the program and they are gone.
- **Archiving archives nothing.** It prints a sentence saying that it is done.
- **One letter is enough to stop everything.** `int(input(...))` expects a number. Type `a` and the program crashes.

A database, an interface, error handling: exactly what the second course was about to bring.

## Only One Was Required

**CSC 242** moves on to object-oriented programming, then to Tkinter, the library used to build real desktop applications in Python. At the end of that course, Mr. SHABAN gave us the list of five projects.

One was enough. I took the whole list: two network auditing tools, a monitoring tool, a capture analyzer and a fibre network simulator.

Then I announced it publicly, with this poster:

![Poster of the 15-Day Python Challenge: five cybersecurity and networking projects, one every three days, from network auditing to urban fibre optic simulation, all open source on GitHub](/assets/img/posts/python-sprint/announcement.webp){: w="1448" h="1086" .shadow .rounded-10 }
_The poster that announced the sprint: five projects, one every three days_

That was the plan. This is what really happened:

![Timeline: CyberPyAudit on 8 July, NetSentinel on the 11th, CyberForge on the 14th, CyberNetAudit on the 16th, then FiberSim on 25 July and its final version on 1 August](/assets/img/posts/python-sprint/sprint-en.svg){: .shadow .rounded-10 }
_The dates are those of the first published version of each project_

The first four came out within nine days. Then I fell ill, and everything stopped.

FiberSim, the fifth, arrived a good week late. The fifteen-day challenge was lost. The five projects, however, were there.

## One Skeleton, Five Engines

Building five applications this quickly only works if you do not start from scratch every time. They all follow the same plan:

![Common architecture: Tkinter interface, worker thread, engine and database, then the details of the five applications](/assets/img/posts/python-sprint/architecture-en.svg){: .shadow .rounded-10 }
_The structure shared by the five applications_

- **The interface** shows a login page, a side menu and one view per screen.
- **The engine** does the real work and knows nothing about the interface.
- **The database** keeps accounts and history. Passwords are stored as salted hashes, never in clear text.

Between the interface and the engine lies the classic Tkinter trap. A window only lives thanks to a loop that never stops running. If a five-minute scan runs inside that loop, the window freezes and Windows shows "Not responding".

So the scan goes to a separate **thread**. But Tkinter does not like another thread touching its widgets: the result has to come back to the main loop through `after`.

```python
thread = threading.Thread(
    target=self._run_scan,
    args=(scan_type, target, ports),
    daemon=True
)
thread.start()
```

This is probably the most useful thing these projects taught me about interfaces: **what is slow must never block what is visible.**

> The screenshots below come from the real applications, in their fixed version, with their French interface. The data is demonstration data, and the public IP addresses belong to the ranges reserved for documentation.
{: .prompt-info }

## 1. CyberPyAudit: Knowing What Is on the Network

Before protecting a network, you need to know what is in it. CyberPyAudit puts an interface on top of **Nmap** and offers three scans:

| Scan | Question asked | Nmap options |
|:---|:---|:---|
| **Host Discovery** | Which machines answer? | `-sn` |
| **OS Fingerprinting** | Which system do they run? | `-O` |
| **Services & Vulnerabilities Audit** | Which services, and which ones are vulnerable? | `-sV --script vuln` |
{: .wrap-table }

OS identification deserves an explanation. Nmap sends slightly unusual packets and watches how the machine replies. Every system has its little habits, and they give it away.

![CyberPyAudit: the console shows 127.0.0.1 identified as Microsoft Windows 11 24H2](/assets/img/posts/python-sprint/cyberpyaudit-os.png){: w="1280" h="800" .shadow .rounded-10 }
_My own PC, unmasked by CyberPyAudit_

Each scan is saved in MySQL and can be exported as a PDF report.

## 2. NetSentinel: Watching and Reacting

CyberPyAudit takes a photo. **NetSentinel** keeps watching. It captures traffic with **Scapy**, analyzes it packet by packet and can block an address in the Windows firewall. I designed it for a small company that has nobody to watch its network.

![NetSentinel: monitoring screen with TCP and UDP counters and the packet list](/assets/img/posts/python-sprint/netsentinel-surveillance.png){: w="1100" h="650" .shadow .rounded-10 }
_Live monitoring, here with simulated traffic_

Three rules run at all times:

| Threat | What gives it away |
|:---|:---|
| **Port scan** | One address knocks on many different doors within seconds |
| **Brute force** | One address keeps insisting on the same door: SSH, RDP, FTP, MySQL |
| **Exfiltration** | An abnormal volume of data leaves the network for the Internet |

Port scans and brute force rely on a **sliding window**. Keep recent events, drop old ones, count what is left:

```python
historique.append((maintenant, info["port_destination"]))

while historique and maintenant - historique[0][0] > self.fenetre_scan:
    historique.popleft()

ports_distincts = {port for (_, port) in historique}
```

The `set` removes duplicates. Contacting port 443 a thousand times is browsing. Contacting fifteen different ports in ten seconds is looking for a way in.

![NetSentinel: three alerts, one port scan and two brute-force attempts](/assets/img/posts/python-sprint/netsentinel-alertes.png){: w="1100" h="650" .shadow .rounded-10 }
_One scan and two brute-force attempts, on ports 22 and 3389_

Then comes the trickiest question: **what if the tool picks the wrong target?** A firewall that blocks the gateway cuts the whole company off the Internet. So NetSentinel keeps a whitelist, checked before any block. The machine itself and the gateway are on it by default.

![NetSentinel: blacklist with two addresses blocked in passive mode and the protected addresses at the bottom](/assets/img/posts/python-sprint/netsentinel-liste-noire.png){: w="1100" h="650" .shadow .rounded-10 }
_Two blacklisted addresses, in passive mode: the block is recorded, the firewall is left alone_

A block also expires on its own, so a mistake does not last forever.

## 3. CyberForge: Investigating Afterwards

Sometimes the incident is over and only a capture remains. **CyberForge** reads a text export from **Wireshark** and looks for what is wrong in it. It is the only one of the five to use SQLite: no server to install, the database is a single file.

It applies five rules: packet flooding, port scanning, oversized packets, chatty protocols (ICMP, ARP, DNS) and repeated access to sensitive ports.

![CyberForge: four alerts, including a scan of 100 ports and 51 attempts on port 22](/assets/img/posts/python-sprint/cyberforge-alertes.png){: w="1280" h="800" .shadow .rounded-10 }
_1,330 packets imported, four alerts_

For a demonstration capture, I slipped a 100-port scan and 50 SSH connections into ordinary traffic. CyberForge reports 51 attempts on port 22, and it is right: the scan went through there too.

Remember this example. It comes back below, and the story is less glorious.

## 4. CyberNetAudit: The Same, but Better

The fourth project looks like the first: a network audit with Nmap. I used the opportunity to take CyberPyAudit further. **CyberNetAudit** lets you choose which ports to scan, shows more detailed progress and also exports to **JSON**, a format other security tools can read.

![CyberNetAudit: two services detected on the local machine and a vulnerability reported by http-slowloris-check](/assets/img/posts/python-sprint/cybernetaudit-resultats.png){: w="1280" h="800" .shadow .rounded-10 }
_A real vulnerability scan, against a web server and a MySQL database started for the occasion_

The alert in this screenshot is real. Slowloris opens many connections and keeps them alive, never finishing its requests, until the server has no room left. Python's test server has no defence against it. One more reason never to use it in production.

## 5. FiberSim: A Different Trade

The last one has nothing to do with the others. **FiberSim** answers a telecom operator's question: how much would fibre and 5G cost in this neighbourhood?

You enter the area and the population density. The application works out the equipment, then the price. Take 2 km² at 7,500 inhabitants per km²:

| Need | Rule | Result |
|:---|:---|---:|
| **Population** | area x density | 15,000 inhabitants |
| **Antennas** | one per 2,500 inhabitants | 6 |
| **Optical cable** | 1,200 m per km² | 2,400 m |
| **Subscriber boxes (ONT)** | 35% of the population | 5,250 |
| **Central units (OLT)** | one per 2,048 subscribers | 3 |

Each need is then matched against an Excel inventory. FiberSim picks the cheapest model with enough stock, and warns you when there is not enough.

![FiberSim: twelve-line quote, one red line flags a stock shortage, total including tax of 522,427.30 euros](/assets/img/posts/python-sprint/fibersim-devis.png){: w="1200" h="750" .shadow .rounded-10 }
_€522,427.30 including tax, and one shortage: 250 subscriber boxes are missing_

The quote can be exported to CSV or PDF. The ratios are calculation assumptions, not a field study: they give an order of magnitude, not an invoice.

## The Presentation

I presented my work and was graded **18 out of 20**.

The applications opened, the menus responded, the grade was good. The story could have ended there.

## Five Months Later, the Autopsy

In December, before writing this article, I had all the code reviewed with Claude's help, checking every promise made in the README files. The result: **all five projects had at least one bug that broke an advertised feature, or the installation itself.**

| Project | What was advertised | What actually happened |
|:---|:---|:---|
| **CyberForge** | Detects port scans | Zero alerts, even on 100 ports |
| **NetSentinel** | Unblocks an address automatically | An address blocked a second time stayed blocked forever |
| **NetSentinel** | Reports data leaks | A simple 50 MB download triggered the alert |
| **CyberPyAudit, CyberNetAudit** | List vulnerabilities | "NOT VULNERABLE" was counted as a flaw |
| **CyberPyAudit, CyberNetAudit** | Scan the target entered | The field also accepted Nmap options |
| **FiberSim** | Computes the right price | With two antenna models, €51,000 became €102,000 |
| **FiberSim** | Works without a database | The application stayed stuck at login |
{: .wrap-table }

Three of these bugs deserve a closer look.

### The Detector That Detected Nothing

This is the most misleading of the three. CyberForge looked for ports in the address column, written as `192.168.1.1:443`. But that is not where Wireshark puts them. They are in the last column, `Info`:

```text
No.   Time       Source         Destination    Protocol  Length  Info
1     0.000000   203.0.113.45   192.168.1.10   TCP       60      44321 → 22 [SYN]
```

Every packet was therefore read, displayed and saved **without its port**. The detection rule itself was correct. It was simply waiting for information that never came. No error, no message: just a perfectly reassuring "no alerts" screen.

When a security tool crashes, you fix it. When a security tool stays silent, you trust it. That is much worse.

### The Unblock That Never Came

In NetSentinel, an address can only appear once in the table of blocks. When it is unblocked, its row stays, marked inactive. On the next block, the program added the firewall rule, then tried to insert a second row. The database refused.

The address ended up blocked in Windows and invisible in the application, which could not unblock what it no longer displayed. The fix reactivates the existing row:

```sql
INSERT INTO blocked_ips (ip, raison, mode, expires_at, active)
VALUES (%s, %s, %s, %s, TRUE)
ON DUPLICATE KEY UPDATE
    raison = VALUES(raison), mode = VALUES(mode),
    expires_at = VALUES(expires_at), active = TRUE,
    blocked_at = CURRENT_TIMESTAMP
```

And if saving still fails, the firewall rule is removed at once. The two must always tell the same story.

### The Flaw in the Auditing Tool

In both auditing tools, the target went straight to Nmap exactly as typed. Entering an option instead of an address was enough for Nmap to apply it. And this kind of tool is often run as administrator.

A program meant to find flaws contained one. The answer is a list of what is allowed, rather than a list of what is forbidden:

```python
RE_CIBLE = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.:*,/-]*")
```

A target starts with a letter, a digit or an underscore. An option starts with a hyphen. That first character is enough to tell them apart.

### After the Fixes

The bugs found are fixed and published, with 51 automated tests replaying the most telling cases. I also put NetSentinel back in front of a real network, on my PC: 28,624 packets read in twenty seconds, without a single error.

## What These Projects Are Not

> These applications are student projects. They replace neither a corporate firewall nor a proper intrusion detection system. Only scan networks that you own or for which you have written permission.
{: .prompt-warning }

- **Thresholds, not intelligence.** A patient attacker testing one port per minute flies under the radar.
- **CyberForge does not see everything.** On HTTP or TLS lines, Wireshark does not show the ports: only TCP and UDP lines feed those rules.
- **NetSentinel has no administrator role.** Anyone who opens the application can create an account and block an address.
- **CyberPyAudit is outdated.** CyberNetAudit does almost everything it does, and does it better.

## What I Take Away

- **Do more than required, yes, but finish.** Five projects look impressive. A ten-line test on CyberForge would have taught me more than the fifth project.
- **A good grade is not a test.** 18 out of 20, and a silent detector. Both were true at the same time.
- **Test with real data.** A single Wireshark export would have revealed the problem.
- **Be wary of silence.** "No alerts" can mean "all is well" or "I am blind". A good tool should let you tell the difference.
- **Reread your code later.** In July, the goal was to deliver. In December, it was to find what breaks. You do not see the same things.

In January, my program crashed if you typed a letter. By August, I had five applications with an interface, a database and an engine. Between the two, there is a first year.

## The Code

| Project | Role | Repository |
|:---|:---|:---|
| **CyberPyAudit** | Network audit and PDF report | [View on GitHub](https://github.com/elpidio-alex/CyberPyAudit) |
| **NetSentinel** | Monitoring, detection and blocking | [View on GitHub](https://github.com/elpidio-alex/NetSentinel) |
| **CyberForge** | Wireshark capture analysis | [View on GitHub](https://github.com/elpidio-alex/CyberForge) |
| **CyberNetAudit** | Network audit, port selection and JSON export | [View on GitHub](https://github.com/elpidio-alex/CyberNetAudit) |
| **FiberSim** | Fibre / 5G sizing and quote | [View on GitHub](https://github.com/elpidio-alex/FiberSim) |
{: .wrap-table }

## Thanks

Thanks to **Mr. SHABAN**, who took us from algorithms on paper to a window that opens, and who proposed these five projects. He only asked for one.
