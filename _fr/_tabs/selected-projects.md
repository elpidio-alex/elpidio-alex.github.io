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

D'autres projets seront ajoutés ici au fil des articles.
