---
title: "Un projet demandé, cinq rendus : mon sprint Python de première année"
description: "Le professeur proposait cinq projets et en demandait un. J'ai fait les cinq : audit réseau, surveillance, analyse de captures et devis de fibre optique. Voici comment ils sont construits, et les bugs que j'y ai retrouvés en décembre."
date: 2026-08-01 18:00:00 +0000
last_modified_at: 2026-12-29 21:00:00 +0000
categories: [Projets]
tags: [python, tkinter, nmap, scapy, wireshark, mysql, ids, cyberpyaudit, netsentinel, cyberforge, cybernetaudit, fibersim]
image:
  path: /assets/img/posts/python-sprint/cover.png
  alt: "Captures des cinq applications : CyberPyAudit, NetSentinel, CyberForge, CyberNetAudit et FiberSim"
---

Le professeur a présenté cinq projets. La consigne était simple : en choisir **un**, et le présenter.

J'ai fait les cinq.

Je l'ai même annoncé sur LinkedIn : un sprint Python, cinq applications, quinze jours. Je n'ai pas tenu les quinze jours. Voici ce que j'ai construit, ce qui m'a arrêté, et ce que j'ai découvert cinq mois plus tard en rouvrant mon propre code.

> Cet article est daté de la fin du sprint, le 1er août 2026. Il a été mis à jour le 29 décembre 2026, après l'audit et la correction des cinq projets.
{: .prompt-info }

## En bref

| Élément | Détails |
|:---|:---|
| **Projets** | CyberPyAudit, NetSentinel, CyberForge, CyberNetAudit, FiberSim |
| **Type** | Applications de bureau en Python, avec Tkinter |
| **Cadre** | CSC 242, Algorithmes et Programmation Structurée avec Python II, première année (L1) à IPNet Institute of Technology |
| **Encadrement** | M. SHABAN |
| **Réalisation** | Seul, avec l'assistance de l'IA Claude |
| **Période** | Du 8 juillet au 1er août 2026 |
| **Note** | 18/20 à la présentation |
| **Tests** | 51 tests automatisés, ajoutés en décembre |
| **Code** | Cinq dépôts publics, [liens en fin d'article](#le-code) |
{: .wrap-table }

## Avant les fenêtres, la console

À IPNet, la programmation en première année se fait en deux temps.

Le premier cours, **CSC 241**, part de l'algorithmique et va jusqu'à la programmation structurée en Python : des variables, des boucles, des fonctions, des modules. Pas de fenêtre, pas de souris. En janvier 2026, j'y ai rendu deux programmes en console :

| Programme | Ce qu'il suit | Étapes du menu |
|:---|:---|:---:|
| **CHRONIGUARD** | Un patient, de son enregistrement à son archivage | 10 |
| **PATERSON** | Un étudiant, de son admission à son diplôme | 12 |

Voici l'accueil de CHRONIGUARD :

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

Le code est découpé en modules, un par étape. C'était tout l'objet du cours, et c'est réussi. Mais relisez ces programmes aujourd'hui, et leurs limites sautent aux yeux :

- **Rien ne survit.** Le patient est rangé dans un dictionnaire Python. On ferme le programme, il disparaît.
- **L'archivage n'archive rien.** Il affiche une phrase qui dit que c'est fait.
- **Une lettre suffit à tout arrêter.** `int(input(...))` attend un nombre. Tapez `a`, et le programme plante.

Une base de données, une interface, une gestion des erreurs : c'est exactement ce que le second cours allait apporter.

## Un seul projet demandé

**CSC 242** passe à la programmation orientée objet, puis à Tkinter, la bibliothèque qui permet de créer de vraies applications de bureau en Python. C'est à la fin de ce cours que M. SHABAN nous a donné la liste des cinq projets.

Un seul suffisait. J'ai pris toute la liste : deux outils d'audit réseau, un outil de surveillance, un analyseur de captures et un simulateur de réseau fibre.

Puis je l'ai annoncé publiquement, avec cette affiche :

![Affiche du 15-Day Python Challenge : cinq projets de cybersécurité et de réseau, un tous les trois jours, de l'audit réseau à la simulation de fibre optique urbaine, tous open source sur GitHub](/assets/img/posts/python-sprint/announcement.webp){: w="1448" h="1086" .shadow .rounded-10 }
_L'affiche qui annonçait le sprint : cinq projets, un tous les trois jours_

Ça, c'était le plan. Voici ce qui s'est vraiment passé :

![Chronologie : CyberPyAudit le 8 juillet, NetSentinel le 11, CyberForge le 14, CyberNetAudit le 16, puis FiberSim le 25 juillet et sa version finale le 1er août](/assets/img/posts/python-sprint/sprint-fr.svg){: .shadow .rounded-10 }
_Les dates sont celles de la première version publiée de chaque projet_

Les quatre premiers sont sortis en neuf jours. Puis je suis tombé malade, et tout s'est arrêté.

FiberSim, le cinquième, est arrivé avec une bonne semaine de retard. Le défi des quinze jours était perdu. Les cinq projets, eux, étaient là.

## Un squelette, cinq moteurs

Construire cinq applications aussi vite n'est possible que si l'on ne repart pas de zéro à chaque fois. Toutes suivent le même plan :

![Architecture commune : interface Tkinter, thread de travail, moteur et base de données, puis le détail des cinq applications](/assets/img/posts/python-sprint/architecture-fr.svg){: .shadow .rounded-10 }
_La structure partagée par les cinq applications_

- **L'interface** affiche une page de connexion, un menu latéral et une vue par écran.
- **Le moteur** fait le vrai travail et ne sait rien de l'interface.
- **La base de données** garde les comptes et l'historique. Les mots de passe y sont hachés avec un sel, jamais écrits en clair.

Entre l'interface et le moteur se cache le piège classique de Tkinter. Une fenêtre ne vit que grâce à une boucle qui tourne en permanence. Si un scan de cinq minutes s'exécute dans cette boucle, la fenêtre se fige et Windows affiche « Ne répond pas ».

Le scan part donc dans un **thread** séparé. Mais Tkinter n'aime pas qu'un autre thread touche à ses widgets : le résultat doit revenir dans la boucle principale avec `after`.

```python
thread = threading.Thread(
    target=self._run_scan,
    args=(scan_type, target, ports),
    daemon=True
)
thread.start()
```

C'est sans doute ce que ces projets m'ont appris de plus utile sur les interfaces : **ce qui est long ne doit jamais bloquer ce qui est visible.**

> Les captures qui suivent viennent des vraies applications, dans leur version corrigée. Les données sont des données de démonstration, et les adresses IP publiques appartiennent aux plages réservées à la documentation.
{: .prompt-info }

## 1. CyberPyAudit : savoir ce qu'il y a sur le réseau

Avant de protéger un réseau, il faut savoir ce qu'il contient. CyberPyAudit pose une interface sur **Nmap** et propose trois analyses :

| Analyse | Question posée | Options Nmap |
|:---|:---|:---|
| **Host Discovery** | Quelles machines répondent ? | `-sn` |
| **OS Fingerprinting** | Quel système font-elles tourner ? | `-O` |
| **Audit Services & Vulnérabilités** | Quels services, et lesquels sont vulnérables ? | `-sV --script vuln` |
{: .wrap-table }

L'identification du système mérite une explication. Nmap envoie des paquets un peu particuliers et observe la façon dont la machine répond. Chaque système a ses petites manies, et elles le trahissent.

![CyberPyAudit : la console affiche que 127.0.0.1 est identifié comme Microsoft Windows 11 24H2](/assets/img/posts/python-sprint/cyberpyaudit-os.png){: w="1280" h="800" .shadow .rounded-10 }
_Mon propre PC, démasqué par CyberPyAudit_

Chaque scan est enregistré dans MySQL et peut être exporté en rapport PDF.

## 2. NetSentinel : surveiller et réagir

CyberPyAudit prend une photo. **NetSentinel**, lui, regarde en continu. Il capture le trafic avec **Scapy**, l'analyse paquet par paquet et peut bloquer une adresse dans le pare-feu Windows. Je l'ai pensé pour une PME qui n'a personne pour surveiller son réseau.

![NetSentinel : écran de surveillance avec les compteurs TCP et UDP et la liste des paquets](/assets/img/posts/python-sprint/netsentinel-surveillance.png){: w="1100" h="650" .shadow .rounded-10 }
_La surveillance en direct, ici avec un trafic simulé_

Trois règles tournent en permanence :

| Menace | Ce qui la trahit |
|:---|:---|
| **Scan de ports** | Une même adresse frappe à beaucoup de portes différentes en quelques secondes |
| **Force brute** | Une même adresse insiste sur la même porte : SSH, RDP, FTP, MySQL |
| **Exfiltration** | Un volume anormal de données part du réseau vers Internet |

Le scan de ports et la force brute reposent sur une **fenêtre glissante**. On garde les événements récents, on jette les anciens, on compte ce qui reste :

```python
historique.append((maintenant, info["port_destination"]))

while historique and maintenant - historique[0][0] > self.fenetre_scan:
    historique.popleft()

ports_distincts = {port for (_, port) in historique}
```

L'ensemble (`set`) élimine les doublons. Contacter mille fois le port 443, c'est naviguer. Contacter quinze ports différents en dix secondes, c'est chercher une entrée.

![NetSentinel : trois alertes, un scan de ports et deux tentatives de force brute](/assets/img/posts/python-sprint/netsentinel-alertes.png){: w="1100" h="650" .shadow .rounded-10 }
_Un scan et deux tentatives de force brute, sur les ports 22 et 3389_

Reste la question la plus délicate : **et si l'outil se trompe de cible ?** Un pare-feu qui bloque la passerelle coupe Internet à toute l'entreprise. NetSentinel tient donc une liste blanche, vérifiée avant tout blocage. Elle contient d'office la machine elle-même et la passerelle.

![NetSentinel : liste noire avec deux adresses bloquées en mode passif et les adresses protégées en bas](/assets/img/posts/python-sprint/netsentinel-liste-noire.png){: w="1100" h="650" .shadow .rounded-10 }
_Deux adresses en liste noire, en mode passif : le blocage est noté, le pare-feu n'est pas touché_

Un blocage expire aussi tout seul. Une erreur ne dure donc pas éternellement.

## 3. CyberForge : enquêter après coup

Parfois, l'incident est passé et il ne reste qu'une capture. **CyberForge** lit un export texte de **Wireshark** et y cherche ce qui cloche. C'est le seul des cinq à utiliser SQLite : aucun serveur à installer, la base est un simple fichier.

Il applique cinq règles : inondation de paquets, scan de ports, paquets trop volumineux, protocoles bavards (ICMP, ARP, DNS) et accès répétés à des ports sensibles.

![CyberForge : quatre alertes, dont un scan de 100 ports et 51 tentatives sur le port 22](/assets/img/posts/python-sprint/cyberforge-alertes.png){: w="1280" h="800" .shadow .rounded-10 }
_1 330 paquets importés, quatre alertes_

Pour une capture de démonstration, j'ai glissé un scan de 100 ports et 50 connexions SSH au milieu d'un trafic banal. CyberForge annonce 51 tentatives sur le port 22, et il a raison : le scan est passé par là lui aussi.

Retenez bien cet exemple. Il revient plus bas, et l'histoire est moins glorieuse.

## 4. CyberNetAudit : refaire, en mieux

Le quatrième projet ressemble au premier : un audit réseau avec Nmap. J'en ai profité pour reprendre CyberPyAudit et l'enrichir. **CyberNetAudit** permet de choisir les ports à analyser, affiche une progression plus détaillée et exporte aussi en **JSON**, un format que d'autres outils de sécurité savent relire.

![CyberNetAudit : deux services détectés sur la machine locale et une vulnérabilité signalée par http-slowloris-check](/assets/img/posts/python-sprint/cybernetaudit-resultats.png){: w="1280" h="800" .shadow .rounded-10 }
_Un vrai scan de vulnérabilités, sur un serveur web et une base MySQL lancés pour l'occasion_

L'alerte de cette capture est réelle. Slowloris consiste à ouvrir beaucoup de connexions et à les faire durer, sans jamais finir ses requêtes, jusqu'à ce que le serveur n'ait plus de place. Le serveur de test de Python n'a aucune défense contre ça. Une bonne raison de ne jamais l'utiliser en production.

## 5. FiberSim : changer de métier

Le dernier n'a rien à voir avec les autres. **FiberSim** répond à une question d'opérateur télécom : combien coûterait la fibre et la 5G dans ce quartier ?

On saisit la surface et la densité de population. L'application en déduit le matériel, puis le prix. Prenons 2 km² à 7 500 habitants par km² :

| Besoin | Règle | Résultat |
|:---|:---|---:|
| **Population** | surface x densité | 15 000 habitants |
| **Antennes** | une pour 2 500 habitants | 6 |
| **Câble optique** | 1 200 m par km² | 2 400 m |
| **Boîtiers abonnés (ONT)** | 35 % de la population | 5 250 |
| **Équipements centraux (OLT)** | un pour 2 048 abonnés | 3 |

Chaque besoin est ensuite croisé avec un inventaire Excel. FiberSim retient le modèle le moins cher dont le stock suffit, et prévient quand il n'y en a pas assez.

![FiberSim : devis de douze lignes, une ligne en rouge signale une rupture de stock, total TTC de 522 427,30 euros](/assets/img/posts/python-sprint/fibersim-devis.png){: w="1200" h="750" .shadow .rounded-10 }
_522 427,30 € TTC, et une rupture : il manque 250 boîtiers abonnés_

Le devis s'exporte en CSV ou en PDF. Les ratios sont des hypothèses de calcul, pas une étude de terrain : ils donnent un ordre de grandeur, pas une facture.

## La présentation

J'ai présenté mon travail et obtenu **18 sur 20**.

Les applications s'ouvraient, les menus répondaient, la note était bonne. L'histoire aurait pu s'arrêter là.

## Cinq mois plus tard, l'autopsie

En décembre, avant d'écrire cet article, j'ai fait relire tout le code avec l'aide de Claude, dans l'idée de vérifier chaque promesse des README. Résultat : **les cinq projets avaient au moins un bug qui cassait une fonction annoncée, ou l'installation elle-même.**

| Projet | Ce qui était annoncé | Ce qui se passait vraiment |
|:---|:---|:---|
| **CyberForge** | Détecter les scans de ports | Zéro alerte, même sur 100 ports |
| **NetSentinel** | Débloquer une adresse automatiquement | Une adresse bloquée une seconde fois l'était pour toujours |
| **NetSentinel** | Signaler les fuites de données | Un simple téléchargement de 50 Mo déclenchait l'alerte |
| **CyberPyAudit, CyberNetAudit** | Lister les vulnérabilités | « NOT VULNERABLE » était compté comme une faille |
| **CyberPyAudit, CyberNetAudit** | Scanner la cible saisie | Le champ acceptait aussi des options Nmap |
| **FiberSim** | Calculer le bon prix | Avec deux modèles d'antenne, 51 000 € devenaient 102 000 € |
| **FiberSim** | Fonctionner sans base de données | L'application restait bloquée à la connexion |
{: .wrap-table }

Trois de ces bugs méritent qu'on s'y arrête.

### Le détecteur qui ne détectait rien

C'est le plus trompeur des trois. CyberForge cherchait les ports dans la colonne de l'adresse, sous la forme `192.168.1.1:443`. Or Wireshark ne les écrit pas là. Il les met dans la dernière colonne, `Info` :

```text
No.   Time       Source         Destination    Protocol  Length  Info
1     0.000000   203.0.113.45   192.168.1.10   TCP       60      44321 → 22 [SYN]
```

Chaque paquet était donc lu, affiché, enregistré, **sans son port**. La règle de détection, elle, était juste. Elle attendait simplement une information qui n'arrivait jamais. Aucune erreur, aucun message : juste un écran « aucune alerte », parfaitement rassurant.

Un outil de sécurité qui plante, on le répare. Un outil de sécurité qui se tait, on lui fait confiance. C'est bien pire.

### Le déblocage qui n'arrivait jamais

Dans NetSentinel, une adresse ne peut apparaître qu'une fois dans la table des blocages. Quand elle est débloquée, sa ligne reste, marquée inactive. Au blocage suivant, le programme ajoutait la règle au pare-feu, puis tentait d'insérer une seconde ligne. La base refusait.

L'adresse se retrouvait bloquée dans Windows et invisible dans l'application. Impossible, depuis l'application, de débloquer ce qu'elle n'affichait plus. La correction réactive la ligne existante :

```sql
INSERT INTO blocked_ips (ip, raison, mode, expires_at, active)
VALUES (%s, %s, %s, %s, TRUE)
ON DUPLICATE KEY UPDATE
    raison = VALUES(raison), mode = VALUES(mode),
    expires_at = VALUES(expires_at), active = TRUE,
    blocked_at = CURRENT_TIMESTAMP
```

Et si l'enregistrement échoue malgré tout, la règle du pare-feu est retirée aussitôt. Les deux doivent toujours raconter la même histoire.

### La faille dans l'outil d'audit

Dans les deux outils d'audit, la cible saisie partait telle quelle vers Nmap. Il suffisait d'y écrire une option au lieu d'une adresse pour que Nmap l'exécute. Or cet outil se lance souvent en administrateur.

Un programme censé trouver des failles en contenait une. La réponse est une liste de ce qui est permis, plutôt qu'une liste de ce qui est interdit :

```python
RE_CIBLE = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.:*,/-]*")
```

Une adresse commence par une lettre, un chiffre ou un tiret bas. Une option commence par un tiret. Ce premier caractère suffit à les séparer.

### Après les corrections

Les bugs trouvés sont corrigés et publiés, avec 51 tests automatisés qui rejouent les cas les plus parlants. J'ai aussi remis NetSentinel face à un vrai réseau, sur mon PC : 28 624 paquets lus en vingt secondes, sans une erreur.

## Ce que ces projets ne sont pas

> Ces applications sont des projets d'étudiant. Elles ne remplacent ni un pare-feu d'entreprise, ni un véritable système de détection d'intrusion. N'analysez que des réseaux qui vous appartiennent ou pour lesquels vous avez une autorisation écrite.
{: .prompt-warning }

- **Des seuils, pas de l'intelligence.** Un attaquant patient, qui teste un port par minute, passe sous le radar.
- **CyberForge ne voit pas tout.** Sur les lignes HTTP ou TLS, Wireshark n'affiche pas les ports : seules les lignes TCP et UDP alimentent ces règles.
- **NetSentinel n'a pas de rôle administrateur.** Toute personne qui ouvre l'application peut créer un compte et bloquer une adresse.
- **CyberPyAudit est dépassé.** CyberNetAudit fait presque tout ce qu'il fait, et mieux.

## Ce que j'en garde

- **Faire plus que demandé, oui, mais finir.** Cinq projets impressionnent. Un test de dix lignes sur CyberForge m'aurait appris plus que le cinquième projet.
- **Une bonne note n'est pas un test.** 18 sur 20, et un détecteur muet. Les deux étaient vrais en même temps.
- **Tester avec de vraies données.** Un seul export Wireshark aurait suffi à voir le problème.
- **Se méfier du silence.** « Aucune alerte » peut vouloir dire « tout va bien » ou « je suis aveugle ». Un bon outil doit permettre de faire la différence.
- **Relire son code plus tard.** En juillet, le but était de livrer. En décembre, de trouver ce qui casse. On ne voit pas les mêmes choses.

En janvier, mon programme plantait si l'on tapait une lettre. En août, j'avais cinq applications avec une interface, une base de données et un moteur. Entre les deux, il y a une première année.

## Le code

| Projet | Rôle | Dépôt |
|:---|:---|:---|
| **CyberPyAudit** | Audit réseau et rapport PDF | [Voir sur GitHub](https://github.com/elpidio-alex/CyberPyAudit) |
| **NetSentinel** | Surveillance, détection et blocage | [Voir sur GitHub](https://github.com/elpidio-alex/NetSentinel) |
| **CyberForge** | Analyse de captures Wireshark | [Voir sur GitHub](https://github.com/elpidio-alex/CyberForge) |
| **CyberNetAudit** | Audit réseau, ports au choix et export JSON | [Voir sur GitHub](https://github.com/elpidio-alex/CyberNetAudit) |
| **FiberSim** | Dimensionnement et devis fibre / 5G | [Voir sur GitHub](https://github.com/elpidio-alex/FiberSim) |
{: .wrap-table }

## Merci

Merci à **M. SHABAN**, qui nous a menés de l'algorithme sur papier à la fenêtre qui s'ouvre, et qui a proposé ces cinq projets. Il n'en demandait qu'un.
