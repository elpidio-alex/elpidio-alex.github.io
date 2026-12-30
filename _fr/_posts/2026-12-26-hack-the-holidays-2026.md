---
title: "Hack The Holidays CTF 2026 : 47e sur 1071, en plein congé de Noël"
description: "Trois heures de CTF web en solo au lendemain de Noël : 1071 participants, 14 challenges résolus et une 47e place, dans une catégorie qui n'est pas ma tasse de thé."
date: 2026-12-26 18:00:00 +0000
categories: [Réalisations, Compétitions CTF]
tags: [hack-the-holidays, web, owasp, peshawar-pentesters]
pin: true
pin_order: 3
image:
  path: /assets/img/certifications/hack-the-holidays-ctf-2026.jpg
  alt: Certificat de participation au Hack The Holidays CTF 2026 décerné à Elpidio Alexis AMOUSSOU
---

Le 26 décembre, au lendemain de Noël, j'ai passé trois heures devant des applications web à casser. On était en congé, il y avait la fête, mais je ne voulais pas perdre la main. Et j'ai choisi le terrain où je suis le moins à l'aise : un CTF 100 % web, en solo, contre plus de mille joueurs.

J'ai terminé **47e sur 1071 participants**, avec 14 challenges résolus.

## En bref

| Élément | Détails |
|:---|:---|
| **Événement** | [Hack The Holidays CTF 2026](https://peshawarpentesters.org/) |
| **Organisateur** | Peshawar Pentesters |
| **Date** | 26 décembre 2026, de 15:00 à 18:00 UTC (3 heures) |
| **Format** | CTF en ligne, individuel |
| **Plateforme** | WebVerse Labs |
| **Domaines** | Sécurité web, API et côté serveur : une trentaine de challenges |
| **Participants** | 1071 |
| **Mon pseudo** | 0xR3v3ng3r |
| **Résultat** | **47e**, 3125 points, 14 challenges résolus (4 Easy, 5 Medium, 5 Hard) |

## Pourquoi un CTF pendant les fêtes

D'abord pour m'entraîner. Les congés de Noël sont faits pour souffler, mais en sécurité, quelques semaines sans pratiquer se sentent vite. Trois heures, c'était un bon compromis : assez long pour travailler sérieusement, assez court pour ne pas manquer la fête.

Ensuite, parce que je connaissais la maison. Hack The Holidays est organisé par Peshawar Pentesters, la même équipe que [HackTheWeb CTF 2026](/fr/posts/hacktheweb-2026/), auquel j'avais participé trois semaines plus tôt sur la même plateforme.

Enfin, parce que le web n'est pas trop ma tasse de thé. Je suis plus habitué à la stéganographie, à l'exploitation de binaires, au reverse engineering et à la cryptographie. Dans un CTF classique, quand un challenge web me résiste, je peux toujours aller voir ailleurs. Ici, il n'y avait pas d'ailleurs. C'est justement ce que je voulais essayer.

## Les trois heures

### Commencer par les Easy

Ma stratégie était simple : prendre d'abord les challenges Easy, pour engranger des points et entrer dans le rythme, puis monter en difficulté. Au bout d'une heure, j'en avais résolu trois ou quatre.

Je m'étais dit que ça irait plus vite. Mais même un challenge Easy demande du temps : il faut comprendre l'application, trouver l'entrée qui compte, tester des pistes qui ne mènent nulle part, puis écrire l'exploit.

### Pendant ce temps, en haut du classement

Dix minutes après le début, j'ai regardé le classement. **TheGreen** et **laxama**, un joueur pakistanais, avaient déjà 8 challenges résolus chacun.

Huit. En dix minutes. On venait à peine de commencer, et je me suis demandé comment c'était possible.

TheGreen était déjà en tête de HackTheWeb au début du mois. Il a remporté celui-ci aussi. laxama, de son côté, a fini 11e. C'est une bonne leçon sur ce format : un départ fulgurant ne garantit pas le podium, parce que trois heures laissent le temps à beaucoup de monde de revenir.

### Medium, puis Hard

Après les Easy, je suis passé aux Medium, puis aux Hard. Les failles ne sont plus les mêmes : il ne suffit plus de repérer un paramètre suspect, il faut comprendre comment l'application a été construite, et souvent contourner une protection déjà en place.

J'ai fini par résoudre cinq challenges Medium et cinq Hard. Pour quelqu'un qui n'est pas dans son élément, c'est la partie dont je suis le plus content.

### Entre la 20e et la 80e place

Le classement a bougé sans arrêt. Pendant tout le CTF, j'ai basculé entre la 20e et la 70e place, et je suis même descendu à la 80e à un moment. Le mécanisme est toujours le même : on résout un challenge et on remonte, on bloque sur le suivant, et pendant ce temps les autres avancent.

Alors j'ai continué à résoudre, un challenge après l'autre. Mon dernier flag est tombé à 17:40, vingt minutes avant la fin.

## Le résultat

![Tête du classement de Hack The Holidays CTF 2026 : TheGreen premier avec 7325 points, 0x3xPl01t3r deuxième, Forester troisième](/assets/img/posts/hack-the-holidays-2026/leaderboard-top.png){: w="1396" h="908" .shadow .rounded-10 }
_Le haut du classement juste après la fin : TheGreen premier, avec 29 challenges résolus_

![Classement de Hack The Holidays CTF 2026 : 0xR3v3ng3r, Togo, 47e avec 3125 points et 14 challenges résolus](/assets/img/posts/hack-the-holidays-2026/leaderboard-rank-47.png){: w="1396" h="908" .shadow .rounded-10 }
_Ma ligne, tout en bas : 47e, Togo, 3125 points_

| | Points | Challenges résolus |
|:---|:---|:---|
| **1er** (TheGreen) | 7325 | 29 |
| **25e** (J4v) | 5025 | 21 |
| **47e** (0xR3v3ng3r) | 3125 | 14 |

Une 47e place sur 1071, c'est dans les 5 % de tête. À HackTheWeb, le classement publié s'arrêtait au Top 25 et je n'y étais pas, donc je n'avais pas de rang à donner. Cette fois, j'en ai un, et il me donne un point de comparaison pour la suite.

L'écart avec le haut du tableau reste net. TheGreen a résolu deux fois plus de challenges que moi dans le même temps. Il me manquait 1900 points pour entrer dans le Top 25.

## Les 14 challenges

J'ai rédigé un write-up pour chacun des challenges que j'ai résolus, avec la démarche, l'exploit complet et la façon de corriger la faille.

### Easy

* [Menace Comics (injection SQL)](/fr/posts/hack-the-holidays-menace-comics/) : un paramètre de pagination qui renvoie le résultat de n'importe quelle sous-requête SQLite.
* [Tockerry (injection SSI)](/fr/posts/hack-the-holidays-tockerry/) : une page `.shtml` qui exécute les directives glissées dans le nom de l'auteur.
* [DoubleFigure (contrôle d'accès défaillant)](/fr/posts/hack-the-holidays-doublefigure/) : un coffre réservé aux membres, protégé par un simple cookie posé à l'inscription.
* [RelationWho (type juggling PHP)](/fr/posts/hack-the-holidays-relationwho/) : une page de connexion contournée en envoyant autre chose qu'une chaîne comme mot de passe.

### Medium

* [Topout (IDOR)](/fr/posts/hack-the-holidays-topout/) : la décharge signée de n'importe quel membre, à partir de son email encodé en base64.
* [Mealrun (injection NoSQL)](/fr/posts/hack-the-holidays-mealrun/) : des codes promo internes que seul le navigateur prenait la peine de cacher.
* [Opened (RCE via `open()` en Ruby)](/fr/posts/hack-the-holidays-opened/) : un import d'avatar par URL transformé en exécution de commandes.
* [Expensed (injection HTML vers LFI)](/fr/posts/hack-the-holidays-expensed/) : une facture PDF qui embarque un fichier du serveur.
* [Castiron (IDOR via GraphQL)](/fr/posts/hack-the-holidays-castiron/) : un épisode de podcast non publié, accessible par son identifiant.

### Hard

* [Rostrum (XSS stocké)](/fr/posts/hack-the-holidays-rostrum/) : une proposition de conférence piégée, lue par le comité de programme.
* [Clearclaim (XXE via XInclude)](/fr/posts/hack-the-holidays-clearclaim/) : l'XXE classique est bloquée, mais XInclude a été oublié.
* [Rosterly (désérialisation Java)](/fr/posts/hack-the-holidays-rosterly/) : un cookie contenant un objet Java non signé, où il suffit de changer l'email.
* [Tangent (XSS stocké)](/fr/posts/hack-the-holidays-tangent/) : DOMPurify fait son travail, puis la vue de modération défait la protection.
* [Scribe (SSTI Handlebars)](/fr/posts/hack-the-holidays-scribe/) : un moteur de template annoncé sans danger, jusqu'à l'exécution de code et l'élévation de privilèges.

Ils sont tous rangés dans [Writeups > Hack The Holidays CTF 2026](/fr/categories/hack-the-holidays-ctf-2026/).

## Ce que je retiens

* **Sortir de sa zone de confort, ça paie.** Le web n'est pas ma spécialité, et c'est pourtant là que j'ai appris le plus de choses nouvelles en trois heures.
* **Ce que le client envoie ne prouve rien.** Un cookie à l'inscription, un email en base64, un filtre côté navigateur, un objet Java non signé : quatre challenges, et à chaque fois un serveur qui fait confiance à ce qu'on lui donne.
* **Une protection partielle reste une porte ouverte.** Clearclaim bloquait l'XXE classique et Tangent utilisait DOMPurify. Dans les deux cas, la faille était juste à côté de la protection.
* **La vitesse se travaille.** Voir quelqu'un résoudre 8 challenges en dix minutes montre la marge qu'il me reste. Reconnaître une faille plus vite, c'est d'abord en avoir déjà vu beaucoup.
* **Commencer par le plus simple aide à tenir.** Les premiers flags mettent des points au tableau et donnent le rythme avant les challenges qui prennent du temps.

C'était une bonne expérience, et une bonne façon d'occuper trois heures de vacances.

## Remerciements

Merci à **Peshawar Pentesters** d'avoir organisé un deuxième CTF ce mois-ci, et de l'avoir fait pendant les fêtes.

Merci à **WebVerse Labs**, qui a hébergé les challenges, et aux autres sponsors de l'événement : TryHackMe, APIsec University, APIsec University Pakistan, CYBRIXEN, CyberDefenders, HackingHub, Apidog et CodeCrafters.

Et merci à tous les autres joueurs. Bravo à TheGreen, 0x3xPl01t3r et Forester pour le podium, et à laxama pour ce départ que je ne suis pas près d'oublier.
