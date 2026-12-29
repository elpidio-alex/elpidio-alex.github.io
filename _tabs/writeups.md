---
layout: page
title: Writeups
icon: fas fa-flag
order: 6
---

Detailed write-ups, walk-throughs, and technical breakdowns of Capture The Flag (CTF) challenges, vulnerable boxes, and security research.

---

### CTF Competitions & Events

#### **Hack The Holidays CTF 2026**
> Event: [Hack The Holidays CTF 2026](/posts/hack-the-holidays-2026/) &nbsp;|&nbsp; Organizer: **Peshawar Pentesters** &nbsp;|&nbsp; Platform: **WebVerse Labs** &nbsp;|&nbsp; Focus: **Web Application, API & Server-Side Security**

The holiday follow-up to HackTheWeb, same organizer and platform. These are the fourteen web challenges I solved, from SQL injection and IDOR to SSTI, XXE and insecure deserialization.

{% assign hth_posts = site.posts | where_exp: "item", "item.tags contains 'hacktheholidays'" %}

{% if hth_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in hth_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-warning text-dark me-2">HTH</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Hack The Holidays write-ups incoming!**
{: .prompt-tip }
{% endif %}

---

#### **NCTF 2026**
> Event: **NCTF 2026** (Togo National CTF) &nbsp;|&nbsp; Scope: **National** &nbsp;|&nbsp; Focus: **Web, Cloud, Cryptography, Forensics, Pwn**

The Togo national Capture The Flag. These are my write-ups for the challenges I worked on, solved and unsolved alike, across web, cloud, crypto and forensics.

{% assign nctf_posts = site.posts | where_exp: "item", "item.tags contains 'nctf'" %}

{% if nctf_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in nctf_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-dark me-2">NCTF</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **NCTF 2026 write-ups incoming!**
{: .prompt-tip }
{% endif %}

---

#### **IPNET Cyberclub**
> Organizer: **IPNET Cyber Club** &nbsp;|&nbsp; Focus: **Steganography, Forensics, Reverse, Cryptography**

Challenges solved in the weekly sessions of IPNET's cybersecurity club. Training write-ups, not a competition.

{% assign ipnetcc_posts = site.posts | where_exp: "item", "item.tags contains 'ipnet-cyberclub'" %}

{% if ipnetcc_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in ipnetcc_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-secondary me-2">CLUB</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **IPNET Cyberclub write-ups incoming!**
{: .prompt-tip }
{% endif %}

---

#### **HackTheWeb CTF 2026**
> Event: [HackTheWeb CTF 2026](/posts/hacktheweb-2026/) &nbsp;|&nbsp; Organizer: **Peshawar Pentesters** &nbsp;|&nbsp; Platform: **WebVerse Labs** &nbsp;|&nbsp; Focus: **Web Application, API & Server-Side Security**

A free, three-hour, web-only global CTF with participants from 70+ countries. These are the six challenges I solved and had time to write up, from IDOR to SSTI and command injection.

{% assign htw_posts = site.posts | where_exp: "item", "item.tags contains 'hacktheweb'" %}

{% if htw_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in htw_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-danger me-2">HTW</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **HackTheWeb write-ups incoming!**
{: .prompt-tip }
{% endif %}

---

#### **CSSCTF (Cyber Security Sydney CTF)**
> Platform: [ctf.cybersecurity.sydney](https://ctf.cybersecurity.sydney/) &nbsp;|&nbsp; Category: **Jeopardy CTF** &nbsp;|&nbsp; Focus: **Web, Binary Exploitation, Forensics, Cryptography, Reverse Engineering**

An international competitive CTF organized by the Cyber Security Society at the University of Sydney, featuring challenging problem sets ranging from beginner-friendly forensics to hardened binary exploitation and web application flaws.

{% assign cssctf_posts = site.posts | where_exp: "item", "item.tags contains 'cssctf'" %}

{% if cssctf_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in cssctf_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-primary me-2">CSSCTF</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **CSSCTF Write-ups incoming!**  
> Challenge solutions and detailed walk-throughs will be published below.
{: .prompt-tip }
{% endif %}

---

#### **ESIG Tech Arena CTF 2026**
> Event: **ESIG Tech Arena CTF 2026** &nbsp;|&nbsp; Team: **Chibrax2000** &nbsp;|&nbsp; Focus: **Web, Pwn, Cryptography, Reverse**

A CTF I played with my team Chibrax2000. This section gathers the write-ups of all three of us: **5KY11D01**, **Dooom** and **Fendi**. Each one credits the teammate who solved the challenge.

{% assign esig_posts = site.posts | where_exp: "item", "item.tags contains 'esig-tech-arena'" %}

{% if esig_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in esig_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-info text-dark me-2">ESIG</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **ESIG Tech Arena write-ups incoming!**
{: .prompt-tip }
{% endif %}

---

#### **IPNET CYBER BATTLE 2026**
> Event: [IPNET CYBER BATTLE 2026](/posts/ipnet-cyber-battle-2026/) &nbsp;|&nbsp; Organizer: **IPNET CYBER CLUB** &nbsp;|&nbsp; Focus: **Web, Pwn, Reverse, Misc**

The 24-hour university CTF my team Chibrax2000 won. These are the challenge write-ups I had time to finish before the competition platform was closed.

{% assign ipnet_posts = site.posts | where_exp: "item", "item.tags contains 'ipnet-cyber-battle'" %}

{% if ipnet_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in ipnet_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-success me-2">IPNET</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **IPNET CYBER BATTLE write-ups incoming!**
{: .prompt-tip }
{% endif %}

---

### Challenge Categories & Domains

<div class="row row-cols-1 row-cols-md-2 g-3 mb-4">
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-primary"><i class="fas fa-globe me-2"></i>Web Exploitation</h5>
        <p class="card-text text-muted small">SQLi, SSRF, XSS, CSRF, IDOR, Authentication Bypass, and Business Logic flaws.</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-success"><i class="fas fa-terminal me-2"></i>Binary & PWN</h5>
        <p class="card-text text-muted small">Buffer Overflows, ROP chains, format strings, and shellcoding.</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-warning"><i class="fas fa-search me-2"></i>Forensics & DFIR</h5>
        <p class="card-text text-muted small">Memory dump analysis, PCAP packet inspection, disk images, and steganography.</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-info"><i class="fas fa-lock me-2"></i>Cryptography</h5>
        <p class="card-text text-muted small">RSA attacks, AES modes, weak randomness, classical ciphers, and hash cracking.</p>
      </div>
    </div>
  </div>
</div>

---

### All Write-ups

{% assign writeup_posts = site.posts | where_exp: "item", "item.categories contains 'Writeups' or item.tags contains 'writeup' or item.tags contains 'ctf'" %}

{% if writeup_posts.size > 0 %}
<ul class="list-unstyled">
  {% for post in writeup_posts %}
  <li class="d-flex justify-content-between align-items-center py-2 border-bottom">
    <a href="{{ post.url | relative_url }}" class="fw-bold text-decoration-none">
      <i class="fas fa-chevron-right me-2 text-muted small"></i>{{ post.title }}
    </a>
    <span class="text-muted small">{{ post.date | date: "%b %d, %Y" }}</span>
  </li>
  {% endfor %}
</ul>
{% else %}
> Write-up posts will appear here once published.
{: .prompt-info }
{% endif %}
