---
layout: page
title: Projets sélectionnés
icon: fas fa-server
order: 5
---

Une sélection de projets que j'ai construits, racontés avec leurs réussites, leurs erreurs et leurs limites.

---

### Sécurité web et cryptographie

#### **[SecureNav](/fr/posts/securenav/)**
> Une extension Chrome et un middleware Python qui chiffrent les appels d'une application web à son API, en plus de HTTPS.

[![Architecture de SecureNav](/assets/img/posts/securenav/architecture-fr.svg){: .shadow .rounded-10 }](/fr/posts/securenav/)

* **Technologies :** `Python` `Flask` `JavaScript` `Chrome Manifest V3` `AES-256-GCM` `RSA-OAEP`
* **Points forts :**
  * Un proxy qui déchiffre HTTPS ne voit ni le contenu, ni l'URL, ni les cookies de l'API.
  * Une clé par sens et par appel, protection contre le rejeu, aucun retour au clair.
  * 101 tests côté serveur et 28 dans un vrai navigateur.
* **Cadre :** projet de groupe de première année, IPNet Institute of Technology
* **Article :** [l'histoire complète du projet](/fr/posts/securenav/)
* **Documents :** [architecture (PDF)](/assets/docs/securenav/architecture-securenav-2.1.pdf), [manuel de déploiement (PDF)](/assets/docs/securenav/manuel-deploiement-securenav-2.1.pdf)
* **Dépôt :** [github.com/elpidio-alex/SecureNav](https://github.com/elpidio-alex/SecureNav)

---

#### **[LockFile](/fr/posts/lockfile/)**
> Un logiciel Windows qui chiffre automatiquement les documents des employés d'une PME : hors de l'entreprise, ils sont illisibles.

[![Architecture de LockFile](/assets/img/posts/lockfile/architecture-fr.svg){: .shadow .rounded-10 }](/fr/posts/lockfile/)

* **Technologies :** `C#` `.NET 8` `WinForms` `Active Directory` `AES-256-GCM` `RSA-3072-OAEP` `TLS mutuel`
* **Points forts :**
  * Chaque nouveau document est chiffré sans action de l'employé, puis s'ouvre par double-clic.
  * Partage avec des collègues choisis, révocation d'un compte, récupération des clés perdues.
  * Le serveur ne reçoit jamais les documents.
  * 204 tests réussis, dont 45 tests d'attaque.
* **Cadre :** projet personnel, né d'un projet de première année à IPNet Institute of Technology
* **Article :** [l'histoire complète du projet, avec la vidéo de présentation](/fr/posts/lockfile/)
* **Documents :** [architecture (PDF)](/assets/docs/lockfile/architecture-lockfile.pdf), [manuel de déploiement (PDF)](/assets/docs/lockfile/manuel-deploiement-lockfile.pdf)
* **Dépôt :** [github.com/elpidio-alex/LockFile](https://github.com/elpidio-alex/LockFile)

---

### Intelligence artificielle

#### **[TogoAI](/fr/posts/togoai/)**
> Un assistant qui répond aux questions sur le Togo à partir de la presse locale, en citant ses sources. En ligne et gratuit.

[![Architecture de TogoAI](/assets/img/posts/togoai/architecture-fr.svg){: .shadow .rounded-10 }](/fr/posts/togoai/)

* **Technologies :** `Python` `FastAPI` `RAG` `Pinecone` `Gemini` `Next.js` `Supabase` `Flutter`
* **Points forts :**
  * Sept médias togolais consultés toutes les heures, une source cliquable derrière chaque réponse.
  * Deux modes : base de connaissances et actualité en direct.
  * Premier mot affiché en 2 à 3 secondes, avec bascule automatique entre modèles et clés.
  * Interface en français, en anglais et en éwé, sur le web et sur Android.
* **Cadre :** projet personnel, développé avec HOVI Eli Yanick
* **Article :** [l'histoire et la construction du projet](/fr/posts/togoai/)
* **Site vitrine :** [www.togoai.site](https://www.togoai.site/fr)
* **Application :** [app.togoai.site](https://app.togoai.site)
* **Dépôt de l'application mobile :** [github.com/elpidio-alex/TogoAI-Mobile](https://github.com/elpidio-alex/TogoAI-Mobile)

---

D'autres projets seront ajoutés ici au fil des articles.
