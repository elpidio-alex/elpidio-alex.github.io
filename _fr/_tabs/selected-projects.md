---
layout: page
title: Projets sélectionnés
icon: fas fa-server
order: 5
---

Une sélection d'outils de sécurité, de projets de développement et d'expérimentations.

---

### Outils de sécurité et de pentest

#### **ReconAutomator**
> Outil rapide d'énumération de sous-domaines et de cartographie de la surface d'attaque.

* **Technologies :** `Python` `Bash` `Docker`
* **Fonctionnalités :**
  * Sondage DNS automatisé, recherche dans les journaux Certificate Transparency et scans de ports.
  * Rapports en Markdown et en JSON pour le tri en bug bounty.
* **Dépôt :** [github.com/elpidio-alex/recon-automator](https://github.com/elpidio-alex) *(Lien d'exemple)*

---

### Sécurité web et applicative

#### **Vulnerable Lab & CTF Challenge Builder**
> Environnements vulnérables conteneurisés, conçus pour la formation des étudiants et les ateliers de sécurité.

* **Technologies :** `Flask` `Node.js` `SQLite` `Docker-Compose`
* **Sujets abordés :**
  * Labs de contournement d'authentification, SQLi, SSRF et injection de commandes.
  * Conception modulaire avec génération automatique des flags.

---

### Automatisation et infrastructure

#### **Homelab & Active Directory Range**
> Un environnement de lab virtuel automatisé qui simule des topologies réseau d'entreprise pour l'entraînement red team / blue team.

* **Technologies :** `Proxmox` `Vagrant` `Ansible` `Terraform`
* **Points forts :**
  * Contrôleurs de domaine, postes vulnérables et journalisation centralisée dans un SIEM.
