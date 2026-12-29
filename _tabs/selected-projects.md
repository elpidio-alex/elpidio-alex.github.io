---
layout: page
title: Selected Projects
icon: fas fa-server
order: 5
---

A selection of projects I have built, told with their successes, their mistakes and their limits.

---

### Web Security & Cryptography

#### **[SecureNav](/posts/securenav/)**
> A Chrome extension and a Python middleware that encrypt a web application's calls to its API, on top of HTTPS.

[![SecureNav architecture](/assets/img/posts/securenav/architecture-en.svg){: .shadow .rounded-10 }](/posts/securenav/)

* **Tech Stack:** `Python` `Flask` `JavaScript` `Chrome Manifest V3` `AES-256-GCM` `RSA-OAEP`
* **Highlights:**
  * A proxy that decrypts HTTPS sees neither the content, nor the URL, nor the API cookies.
  * One key per direction and per call, replay protection, no fallback to clear text.
  * 101 tests on the server side and 28 in a real browser.
* **Context:** first-year group project, IPNet Institute of Technology
* **Article:** [the full story of the project](/posts/securenav/)
* **Documents (in French):** [architecture (PDF)](/assets/docs/securenav/architecture-securenav-2.1.pdf), [deployment manual (PDF)](/assets/docs/securenav/manuel-deploiement-securenav-2.1.pdf)
* **Repository:** [github.com/elpidio-alex/SecureNav](https://github.com/elpidio-alex/SecureNav)

---

#### **[LockFile](/posts/lockfile/)**
> Windows software that automatically encrypts the documents of a small company's employees: outside the company, they are unreadable.

[![LockFile architecture](/assets/img/posts/lockfile/architecture-en.svg){: .shadow .rounded-10 }](/posts/lockfile/)

* **Tech Stack:** `C#` `.NET 8` `WinForms` `Active Directory` `AES-256-GCM` `RSA-3072-OAEP` `Mutual TLS`
* **Highlights:**
  * Every new document is encrypted without any action from the employee, then opens with a double-click.
  * Sharing with chosen colleagues, account revocation, recovery of lost keys.
  * The server never receives the documents.
  * 204 passing tests, including 45 attack tests.
* **Context:** personal project, born from a first-year project at IPNet Institute of Technology
* **Article:** [the full story of the project, with the presentation video](/posts/lockfile/)
* **Documents (in French):** [architecture (PDF)](/assets/docs/lockfile/architecture-lockfile.pdf), [deployment manual (PDF)](/assets/docs/lockfile/manuel-deploiement-lockfile.pdf)
* **Repository:** [github.com/elpidio-alex/LockFile](https://github.com/elpidio-alex/LockFile)

---

### Artificial Intelligence

#### **[TogoAI](/posts/togoai/)**
> An assistant that answers questions about Togo from the local press, citing its sources. Online and free.

[![TogoAI architecture](/assets/img/posts/togoai/architecture-en.svg){: .shadow .rounded-10 }](/posts/togoai/)

* **Tech Stack:** `Python` `FastAPI` `RAG` `Pinecone` `Gemini` `Next.js` `Supabase` `Flutter`
* **Highlights:**
  * Seven Togolese media outlets read every hour, a clickable source behind every answer.
  * Two modes: knowledge base and live news.
  * First word displayed in 2 to 3 seconds, with automatic switching between models and keys.
  * Interface in French, English and Ewe, on the web and on Android.
* **Context:** personal project, developed with HOVI Eli Yanick
* **Article:** [the story and the making of the project](/posts/togoai/)
* **Showcase site:** [www.togoai.site](https://www.togoai.site/en)
* **Application:** [app.togoai.site](https://app.togoai.site)
* **Mobile app repository:** [github.com/elpidio-alex/TogoAI-Mobile](https://github.com/elpidio-alex/TogoAI-Mobile)

---

### Web Applications

#### **[ME² BIO-SCHOOL](/posts/me2-bio-school/)**
> A platform for live biology lessons, built for my former teacher: a simple link, paid access, and a design made for weak connections.

[![ME² BIO-SCHOOL overview](/assets/img/posts/me2-bio-school/architecture-en.svg){: .shadow .rounded-10 }](/posts/me2-bio-school/)

* **Tech Stack:** `React` `TypeScript` `Supabase` `LiveKit` `PWA`
* **Highlights:**
  * Video lessons from the teacher's phone, with written questions and an audio-only mode.
  * Payment by Mixx by Yas or Moov Money, access that closes by itself on the end date.
  * Access checked by the server, one phone at a time per account.
  * Online 13 days after the request.
* **Context:** built for Moniteur Emerite Eli, a biology teacher in Togo
* **Article:** [the story of the project and how it is built](/posts/me2-bio-school/)
* **Website:** [me-bio-school.pages.dev](https://me-bio-school.pages.dev) (in French)

---

### Python Sprint: Five Desktop Applications

#### **[CyberPyAudit, NetSentinel, CyberForge, CyberNetAudit and FiberSim](/posts/python-sprint/)**
> The professor asked for one project out of five. I built all five: four network security tools and a fibre / 5G network simulator.

[![Common architecture of the five applications of the Python sprint](/assets/img/posts/python-sprint/architecture-en.svg){: .shadow .rounded-10 }](/posts/python-sprint/)

* **Tech Stack:** `Python` `Tkinter` `Nmap` `Scapy` `MySQL` `SQLite` `Pandas` `ReportLab`

| Project | What it does | Repository |
|:---|:---|:---|
| **CyberPyAudit** | Finds the machines on a network, their system and their vulnerabilities, then generates a PDF report | [GitHub](https://github.com/elpidio-alex/CyberPyAudit) |
| **NetSentinel** | Captures live traffic, detects scans, brute force and data leaks, and blocks suspicious addresses | [GitHub](https://github.com/elpidio-alex/NetSentinel) |
| **CyberForge** | Analyzes a Wireshark export with five detection rules and ranks alerts by severity | [GitHub](https://github.com/elpidio-alex/CyberForge) |
| **CyberNetAudit** | Builds on CyberPyAudit with port selection, detailed progress and a JSON export | [GitHub](https://github.com/elpidio-alex/CyberNetAudit) |
| **FiberSim** | Works out the equipment and the quote for a fibre / 5G network from the area and the population | [GitHub](https://github.com/elpidio-alex/FiberSim) |
{: .wrap-table }

* **Highlights:**
  * A shared architecture: separate interface, engine and database, with slow work in its own thread.
  * A full code audit in December 2026, with the bugs fixed and told in the article.
  * 51 automated tests across the five projects.
* **Context:** CSC 242 course (Python II), first year, IPNet Institute of Technology. Graded 18/20.
* **Article:** [the story of the sprint and the five projects](/posts/python-sprint/)

---

More projects will be added here as their articles are published.
