---
layout: page
title: Writeups
icon: fas fa-flag
order: 6
---

Writeups détaillés, solutions pas à pas et analyses techniques de challenges Capture The Flag (CTF), de machines vulnérables et de recherches en sécurité.

---

### Compétitions et événements CTF

#### **Hack The Holidays CTF 2026**
> Événement : [Hack The Holidays CTF 2026](/fr/posts/hack-the-holidays-2026/) &nbsp;|&nbsp; Organisateur : **Peshawar Pentesters** &nbsp;|&nbsp; Plateforme : **WebVerse Labs** &nbsp;|&nbsp; Domaines : **Sécurité web, API et côté serveur**

La suite de fin d'année de HackTheWeb, même organisateur et même plateforme. Voici les quatorze challenges web que j'ai résolus, de l'injection SQL et l'IDOR jusqu'au SSTI, au XXE et à la désérialisation non sécurisée.

{% assign hth_posts = site.posts | where_exp: "item", "item.tags contains 'hacktheholidays'" %}

{% if hth_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in hth_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-warning text-dark me-2">HTH</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Les writeups Hack The Holidays arrivent !**
{: .prompt-tip }
{% endif %}

---

#### **NCTF 2026**
> Événement : **NCTF 2026** (CTF national du Togo) &nbsp;|&nbsp; Portée : **Nationale** &nbsp;|&nbsp; Domaines : **Web, Cloud, Cryptographie, Forensics, Pwn**

Le Capture The Flag national du Togo. Voici mes write-ups des challenges sur lesquels j'ai travaillé, résolus comme non résolus, en web, cloud, crypto et forensics.

{% assign nctf_posts = site.posts | where_exp: "item", "item.tags contains 'nctf'" %}

{% if nctf_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in nctf_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-dark me-2">NCTF</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Les writeups NCTF 2026 arrivent !**
{: .prompt-tip }
{% endif %}

---

#### **IPNET Cyberclub**
> Organisateur : **IPNET Cyber Club** &nbsp;|&nbsp; Domaines : **Stéganographie, forensics, reverse, cryptographie**

Challenges résolus lors des séances hebdomadaires du club de cybersécurité d'IPNET. Des write-ups d'entraînement, pas une compétition.

{% assign ipnetcc_posts = site.posts | where_exp: "item", "item.tags contains 'ipnet-cyberclub'" %}

{% if ipnetcc_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in ipnetcc_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-secondary me-2">CLUB</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Les writeups IPNET Cyberclub arrivent !**
{: .prompt-tip }
{% endif %}

---

#### **HackTheWeb CTF 2026**
> Événement : [HackTheWeb CTF 2026](/fr/posts/hacktheweb-2026/) &nbsp;|&nbsp; Organisateur : **Peshawar Pentesters** &nbsp;|&nbsp; Plateforme : **WebVerse Labs** &nbsp;|&nbsp; Domaines : **Sécurité des applications web, des API et côté serveur**

Un CTF mondial gratuit, 100 % web, de trois heures, avec des participants de plus de 70 pays. Voici les six challenges que j'ai résolus et eu le temps de rédiger, de l'IDOR au SSTI et à l'injection de commande.

{% assign htw_posts = site.posts | where_exp: "item", "item.tags contains 'hacktheweb'" %}

{% if htw_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in htw_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-danger me-2">HTW</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Les writeups HackTheWeb arrivent !**
{: .prompt-tip }
{% endif %}

---

#### **CSSCTF (Cyber Security Sydney CTF)**
> Plateforme : [ctf.cybersecurity.sydney](https://ctf.cybersecurity.sydney/) &nbsp;|&nbsp; Catégorie : **CTF Jeopardy** &nbsp;|&nbsp; Domaines : **Web, exploitation binaire, forensics, cryptographie, reverse engineering**

Un CTF international organisé par la Cyber Security Society de l'université de Sydney. Ses challenges vont du forensics accessible aux débutants à l'exploitation de binaires durcis et aux failles d'applications web.

{% assign cssctf_posts = site.posts | where_exp: "item", "item.tags contains 'cssctf'" %}

{% if cssctf_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in cssctf_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-primary me-2">CSSCTF</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Les writeups CSSCTF arrivent !**  
> Les solutions détaillées des challenges seront publiées ici.
{: .prompt-tip }
{% endif %}

---

#### **ESIG Tech Arena CTF 2026**
> Événement : **ESIG Tech Arena CTF 2026** &nbsp;|&nbsp; Équipe : **Chibrax2000** &nbsp;|&nbsp; Domaines : **Web, Pwn, cryptographie, reverse**

Un CTF joué avec mon équipe Chibrax2000. Cette section rassemble les write-ups de nous trois : **5KY11D01**, **Dooom** et **Fendi**. Chacun crédite le coéquipier qui a résolu le challenge.

{% assign esig_posts = site.posts | where_exp: "item", "item.tags contains 'esig-tech-arena'" %}

{% if esig_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in esig_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-info text-dark me-2">ESIG</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Les writeups ESIG Tech Arena arrivent !**
{: .prompt-tip }
{% endif %}

---

#### **IPNET CYBER BATTLE 2026**
> Événement : [IPNET CYBER BATTLE 2026](/fr/posts/ipnet-cyber-battle-2026/) &nbsp;|&nbsp; Organisateur : **IPNET CYBER CLUB** &nbsp;|&nbsp; Domaines : **Web, Pwn, Reverse, Misc**

Le CTF universitaire de 24 heures que mon équipe Chibrax2000 a remporté. Voici les writeups des challenges que j'ai eu le temps de finir avant la fermeture de la plateforme de la compétition.

{% assign ipnet_posts = site.posts | where_exp: "item", "item.tags contains 'ipnet-cyber-battle'" %}

{% if ipnet_posts.size > 0 %}
<div class="list-group mb-4">
  {% for post in ipnet_posts %}
  <a href="{{ post.url | relative_url }}" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
    <div>
      <span class="badge bg-success me-2">IPNET</span>
      <strong>{{ post.title }}</strong>
    </div>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </a>
  {% endfor %}
</div>
{% else %}
> **Les writeups de l'IPNET CYBER BATTLE arrivent !**
{: .prompt-tip }
{% endif %}

---

### Catégories et domaines des challenges

<div class="row row-cols-1 row-cols-md-2 g-3 mb-4">
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-primary"><i class="fas fa-globe me-2"></i>Exploitation web</h5>
        <p class="card-text text-muted small">SQLi, SSRF, XSS, CSRF, IDOR, contournement d'authentification et failles de logique métier.</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-success"><i class="fas fa-terminal me-2"></i>Binaire et PWN</h5>
        <p class="card-text text-muted small">Buffer overflows, chaînes ROP, format strings et shellcodes.</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-warning"><i class="fas fa-search me-2"></i>Forensics et DFIR</h5>
        <p class="card-text text-muted small">Analyse de dumps mémoire, inspection de captures PCAP, images disque et stéganographie.</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100 border-secondary">
      <div class="card-body">
        <h5 class="card-title text-info"><i class="fas fa-lock me-2"></i>Cryptographie</h5>
        <p class="card-text text-muted small">Attaques sur RSA, modes AES, aléa faible, chiffrements classiques et cassage de hashs.</p>
      </div>
    </div>
  </div>
</div>

---

### Tous les writeups

{% assign writeup_posts = site.posts | where_exp: "item", "item.categories contains 'Writeups' or item.tags contains 'writeup' or item.tags contains 'ctf'" %}

{% if writeup_posts.size > 0 %}
<ul class="list-unstyled">
  {% for post in writeup_posts %}
  <li class="d-flex justify-content-between align-items-center py-2 border-bottom">
    <a href="{{ post.url | relative_url }}" class="fw-bold text-decoration-none">
      <i class="fas fa-chevron-right me-2 text-muted small"></i>{{ post.title }}
    </a>
    <span class="text-muted small">{{ post.date | date: "%d/%m/%Y" }}</span>
  </li>
  {% endfor %}
</ul>
{% else %}
> Les writeups apparaîtront ici dès leur publication.
{: .prompt-info }
{% endif %}
