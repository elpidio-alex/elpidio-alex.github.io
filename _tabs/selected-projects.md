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

More projects will be added here as their articles are published.
