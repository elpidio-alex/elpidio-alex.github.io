---
title: "ESIG TECH ARENA 2026 : troisième place, et beaucoup de premières fois"
description: "Quelques semaines après avoir gagné l'IPNET CYBER BATTLE, Chibrax2000 est revenue défendre une réputation. Nous avons fini troisièmes, et fait deux choses pour la toute première fois, sous pression."
date: 2026-09-26 20:00:00 +0000
categories: [Achievements, Academic, CTF Competitions]
tags: [esig-tech-arena, esig, chibrax2000, teamwork, togo, ctf]
image:
  path: /assets/img/posts/esig-tech-arena-2026/event/finalists-board.webp
  alt: Le tableau des finalistes de l'ESIG TECH ARENA 2026, avec Chibrax2000 dans le top cinq
---

Quelques semaines après avoir gagné l'IPNET CYBER BATTLE 2026 avec Chibrax2000, nous nous sommes inscrits à une autre compétition. Cette fois, nous n'arrivions pas en outsiders. Nous arrivions en équipe qui venait de gagner, et cela change tout : il y avait désormais une réputation à défendre.

Voici l'histoire du CTF de l'ESIG TECH ARENA 2026, tel que je l'ai vécu avec mon équipe. C'est l'histoire de deux choses que je n'avais jamais faites de ma vie, et qui sont toutes les deux tombées sur nous en finale, chrono en main : lire un backend écrit en Go, et contourner un antivirus. C'est aussi l'histoire d'un flag trouvé dans les cinq dernières minutes, alors que nous avions déjà abandonné.

Nous avons fini troisièmes. Voici comment ça s'est passé.

## En bref

| Attribut | Détails |
|:---|:---|
| **Événement** | ESIG TECH ARENA 2026, volet CTF |
| **Organisateur** | ESIG TechSphere, un club d'ESIG Global Success, Togo |
| **Dates** | Qualification en ligne mi-septembre, finale sur site les 25 et 26 septembre 2026 |
| **Format** | Une qualification Jeopardy en ligne, puis une finale sur site en trois épreuves live |
| **Finalistes** | Les 5 meilleures équipes de la qualification |
| **Mon équipe** | Chibrax2000 (quatre joueurs) |
| **Résultat** | **3e place en finale, 4052 points** |

L'ESIG TECH ARENA est organisée par ESIG TechSphere, un club de l'école ESIG Global Success. L'édition 2026 était divisée en deux volets : un hackathon pour les développeurs et les profils réseautage, et un Capture The Flag pour les joueurs de sécurité. Nous sommes venus pour le CTF.

![L'attestation de participation et le badge Challenger de l'ESIG TECH ARENA 2026](/assets/img/posts/esig-tech-arena-2026/event/attestation-badge.jpg){: w="1020" h="768" .shadow .rounded-10 .w-75 }
_L'attestation de participation et le badge Challenger de l'événement_

## Les mêmes rivaux, encore

Il y a une chose que l'on apprend vite sur la scène CTF togolaise : ce sont souvent les mêmes équipes en haut du tableau, et seul l'ordre change. Le trio de tête de l'IPNET CYBER BATTLE s'est retrouvé dans cette arène. L'équipe qui y avait fini deuxième, alors connue sous le nom de n0_m3Rcy, revenait sous un nouveau nom, Smile 0_0, et cette fois elle prendrait la première place. Un autre rival familier, Cyber_Rangers, était là aussi.

Nous n'arrivions donc pas en outsiders. Nous arrivions avec la mentalité d'une équipe qui gagne, avec quelque chose à prouver. Cette mentalité est le fil qui traverse toute cette histoire.

## Une équipe de quatre

Pour l'IPNET, nous étions trois. Pour l'ESIG TECH ARENA, nous étions quatre. Le noyau est resté le même : moi, **5KY11D01**, le capitaine, avec **Fendi** et **Dooom**. Pour cet événement, un quatrième joueur nous a rejoints, **Reset**, un ami déjà diplômé d'une licence en cybersécurité.

La répartition du travail était la même que d'habitude. Dooom est notre spécialiste web et console : tout ce qui touche au navigateur, au backend et au terminal lui revient. De mon côté, je suis plutôt reverse engineering, exploitation binaire et cryptographie. Mais j'essaie de toucher à tout, alors pour le code review, Dooom et moi avons travaillé côte à côte, en discutant de chaque faille.

## La qualification : quatrièmes

Le CTF s'est ouvert en ligne, au format Jeopardy : un tableau de challenges indépendants, chacun valant des points. Web, crypto, reverse, pwn et plus encore. La règle était stricte, et les organisateurs l'ont répétée souvent : pas d'IA. Les équipes prises à résoudre avec de l'IA perdaient des points, et une seconde tentative valait disqualification.

Pendant presque toute la qualification, le haut du tableau était l'habituel bras de fer entre trois équipes : nous, Cyber_Rangers et Smile 0_0. Nous nous échangions les places. À un moment, en pleine nuit, nous sommes descendus à la quatrième place pendant que Cyber_Rangers s'envolait.

![Le scoreboard de la qualification pendant la nuit, avec Chibrax2000 dans la course au sommet](/assets/img/posts/esig-tech-arena-2026/event/qualifier-scoreboard.png){: w="1600" h="900" .shadow .rounded-10 }
_Le scoreboard de la qualification en ligne, en pleine nuit_

Seules les cinq meilleures équipes accéderaient à la finale sur site. Une fois les points comptabilisés et les scores marqués par l'IA retirés, les finalistes étaient connus. Nous nous sommes qualifiés à la **quatrième place**.

![Le tableau des finalistes de l'ESIG TECH ARENA 2026, top cinq](/assets/img/posts/esig-tech-arena-2026/event/finalists-board.webp){: w="1280" h="721" .shadow .rounded-10 }
_Les cinq finalistes, avec Chibrax2000 en quatrième_

## La finale : sur site, et très surveillée

La finale, c'était autre chose. Sur site, le week-end, et strictement surveillée : les organisateurs avaient promis qu'elle serait suivie de près, sans place pour l'IA, et ils ont tenu parole.

![Chibrax2000 au travail pendant la finale](/assets/img/posts/esig-tech-arena-2026/event/team-at-work.jpg){: w="1080" h="720" .shadow .rounded-10 }
_Notre équipe au travail pendant la finale. Je n'ai pas pris beaucoup de photos ce jour-là, et je n'apparais pas sur celle-ci_

La finale se jouait sur trois épreuves live : Jeopardy, Code Review et AV Bypass. Nous avons commencé par le Jeopardy, mangé, puis continué à résoudre tant que le tableau restait ouvert. Comme en qualification, le haut du classement était un mouchoir de poche. Voici comment les trois épreuves se sont passées pour nous :

| Épreuve | Notre rang | Note |
|:---|:---|:---|
| Jeopardy | 4e | Le peloton habituel en tête |
| Code Review | **1er** (ex aequo) | Ma meilleure épreuve de la journée |
| AV Bypass | 2e | Un flag trouvé dans les cinq dernières minutes |

![Les classements Jeopardy et Code Review de la finale](/assets/img/posts/esig-tech-arena-2026/event/finals-jeopardy-codereview.jpg){: w="1157" h="715" .shadow .rounded-10 }
_Les classements de la finale pour les épreuves Jeopardy et Code Review_

## Code Review : un langage que je n'avais jamais vu

Le code review ici n'était pas au format habituel "un écran par équipe". Un grand code unique était projeté devant tout le monde. Chaque équipe le lisait, cherchait les vulnérabilités, puis passait devant le jury une par une pour présenter ce qu'elle avait trouvé. Il y avait des points pour repérer une faille, des points pour expliquer comment la corriger, et des points bonus pour donner le nom exact de la CVE ou de la CWE correspondante.

Nous sommes passés par plusieurs langages : JavaScript, Python, Java, C, C#. Tout allait bien. Dans le code Java, j'ai réussi à nommer la CVE derrière une injection SQL dans un composant de base de données, et nous avons donné plusieurs identifiants CWE pour les autres failles, dont de l'injection SQL en Python. Ce sont ces noms qui font monter les points, et ils expliquent en grande partie pourquoi nous avons dominé cette épreuve.

Puis le jury a projeté du code en **Go**.

Voici la vérité, sans détour : c'était la première fois de ma vie que j'entendais parler du langage Go, et la première fois que je voyais du code Go. Je n'avais aucune idée de ce à quoi il ressemblait. Et nous étions là, avec cinq minutes pour le lire, le comprendre, trouver les failles et dire comment les corriger.

Alors j'ai fait la seule chose qui restait à faire. J'ai lu un langage que je n'avais jamais vu, suivi la logique du backend écrit dedans, trouvé les vulnérabilités de ce backend Go, et expliqué comment les corriger. Cinq minutes, un langage inconnu, et ça a marché.

C'est ça, une mentalité de gagnant : quand arrive le moment où il faut simplement le faire, on le fait. Nous avons terminé le code review à la **première place**, ex aequo aux points.

## AV Bypass : les cinq dernières minutes

Puis est arrivée l'épreuve dont je me souviendrai le plus longtemps : l'AV Bypass.

L'objectif était simple à énoncer. Sur une machine Windows 10, avec Windows Defender activé et sans EDR, obtenir un shell distant, une exécution de code à distance sur la cible, sans que Defender ne signale le fichier. Nous nous connections au même réseau, nous partagions le payload via un port, et le jury le lançait sur la cible.

Voici la deuxième vérité de la journée, sans détour : je n'avais jamais contourné un antivirus de ma vie. Je venais juste de finir ma première année. Je ne savais même pas vraiment ce que voulait dire "AV bypass". Alors je me suis mis en retrait et j'ai laissé Dooom mener, parce qu'il avait une idée de comment faire.

Au bout de trente minutes, Cyber_Rangers l'a craqué en premier et a validé l'épreuve. Ils avaient déjà un moyen d'obtenir le shell ; tout ce qui leur manquait, c'était un moyen d'éviter que Defender ne signale leur fichier. Ils ont eu leur flag en premier, d'où leur meilleur score sur l'épreuve.

Nous avons continué pendant trois heures. Nous arrivions à avoir le shell, mais Defender le signalait à chaque fois. À la fin, nous en avions assez. Dooom a tout supprimé, a fermé son PC, et nous sommes tous sortis de la salle prendre l'air. Pour nous, l'AV Bypass était perdu.

Puis quelqu'un a dit qu'il restait cinq minutes.

Et je me suis souvenu d'une chose. Nous testions les payloads sur nos propres PC, pas sur la machine du jury, un fichier `.bat` que nous affinions sans arrêt. Le tout dernier fichier que nous avions essayé, je l'avais téléchargé sur mon propre PC. Alors j'ai dit à Dooom, qui s'appelle en vrai Yves : le dernier fichier qu'on a utilisé, essayons-le quand même, on ne sait jamais, qui ne tente rien n'a rien. Il m'a répondu qu'il avait déjà tout effacé de sa machine.

Alors j'ai ouvert mon PC, retrouvé ce dernier fichier que j'avais gardé, je le lui ai renvoyé par WhatsApp, et nous l'avons rendu. Le jury l'a lancé sur la cible. Defender est resté silencieux. Le shell est apparu.

On a explosé de joie. J'ai sauté direct dans les bras d'Yves. Nous avions déjà abandonné, et nous n'avons tenté qu'une dernière chose pour voir ce que ça donnerait. Ça a flagué, le shell est passé, le jury s'est baladé dans les répertoires et a trouvé le flag. Deuxième équipe à le résoudre, nous avons pris la **deuxième place** de l'épreuve.

![Le classement de l'épreuve AV Bypass de la finale](/assets/img/posts/esig-tech-arena-2026/event/finals-av-bypass.jpg){: w="1191" h="390" .shadow .rounded-10 }
_Le classement de la finale pour l'épreuve AV Bypass_

> Qui ne tente rien n'a rien. Nous avions fermé les PC et quitté la salle. Une dernière tentative, avec un fichier gardé sur la bonne machine, c'est ce qui nous a remis dans la course.
{: .prompt-tip }

## Le défi OSINT

L'un des challenges était de l'OSINT pur, une piste à suivre plutôt qu'un binaire à casser. La chaîne se déroulait ainsi :

1. Aller sur la page LinkedIn de l'ESIG TECH ARENA, ouvrir le premier post, et lire le dernier commentaire. Il contenait une chaîne encodée en Base64.
2. Décoder le Base64. Il donnait le lien d'un site hébergé sur Netlify.
3. Le site en lui-même semblait hors ligne. Au lieu de le parcourir, le récupérer avec `wget`, qui télécharge directement les fichiers du site.
4. Parmi ces fichiers se trouvait une image.
5. Lancer `steghide` sur l'image pour extraire ce qu'elle cachait, et lire le flag.

C'est un bon rappel que l'OSINT ne se résume pas à une photo de profil. L'indice peut sauter d'un réseau social à un commentaire, à un encodage, à un site hors ligne, à un fichier, jusqu'aux octets cachés à l'intérieur.

## Le podium

Une fois les trois épreuves comptabilisées, le podium final était fixé.

| Rang | Équipe | Points |
|:---|:---|:---|
| 1er | Smile 0_0 | 4498 |
| 2e | Cyber_Rangers | 4132 |
| **3e** | **Chibrax2000** | **4052** |

![Le podium final du CTF de l'ESIG TECH ARENA 2026](/assets/img/posts/esig-tech-arena-2026/event/finals-podium.jpg){: w="1222" h="356" .shadow .rounded-10 }
_Le podium final : Smile 0_0, Cyber_Rangers et Chibrax2000_

Nous avons fini troisièmes, à quatre-vingts points de la deuxième place et quelques centaines de la première. Smile 0_0, l'équipe qui avait fini deuxième derrière nous à l'IPNET CYBER BATTLE, est arrivée en tête cette fois. Sur cette scène, l'ordre change vraiment tout le temps.

Nous n'avons pas défendu le titre. Mais nous sommes repartis en ayant fait deux choses pour la première fois, en finale, chrono en main : lire du Go et contourner un antivirus. Vu d'où je partais, étudiant en première année à quelques mois seulement de sécurité, je prends.

## Les writeups des challenges

J'ai rédigé les solutions des challenges de cet événement en détail, en français et en anglais. Toute l'équipe est créditée, chaque challenge créditant le coéquipier qui l'a résolu :

- [Web warm-up](/fr/posts/esig-web-warmup/) : robots.txt n'est pas un contrôle d'accès.
- [pwn-bof (ret2win)](/fr/posts/esig-pwn-bof/) : un buffer overflow sans canary ni PIE, droit vers une fonction win.
- [web-idor](/fr/posts/esig-web-idor/) : énumération de factures sans vérification de propriété.
- [web-jwt](/fr/posts/esig-web-jwt/) : casser un secret HS256 faible avec hashcat, puis forger un token admin.
- [web-sqli](/fr/posts/esig-web-sqli/) : un contournement d'authentification classique avec un commentaire SQL.
- [Transfers Desk](/fr/posts/esig-transfers-desk/) : IDOR plus une race condition sur un endpoint de double approbation.
- [VaultDesk](/fr/posts/esig-vaultdesk/) : confusion de confiance JWT entre microservices sur les claims sub et uid.
- [P0n3y_P4r4mThi3f](/fr/posts/esig-poney-paramthief/) : un fichier .bak exposé révélant un callback JSONP codé en dur.
- [Crypto warm-up](/fr/posts/esig-crypto-warmup/) : du Base64 imbriqué, c'est de l'encodage, pas du chiffrement.
- [Crypto AES](/fr/posts/esig-crypto-aes/) : une clé AES dérivée du MD5 d'un mot du dictionnaire, en mode ECB.
- [Crypto vivinaaaa](/fr/posts/esig-crypto-vivinaaaa/) : une attaque Franklin-Reiter sur messages liés en RSA avec e=3.
- [Z3r0 for Str1pp&d](/fr/posts/esig-zero-for-stripped/) : un flag présent dans les chaînes d'un binaire stripped.
- [Nested Dolls](/fr/posts/esig-nested-dolls/) : une VM à bytecode cachant une vérification XTEA, reversée opcode par opcode.
- [All&filles](/fr/posts/esig-all-filles/) : un vérificateur de licence en quatre étapes, résolu en inversant une équation XOR et addition.

## Ce que je retiens

- **Quand il faut le faire, on le fait.** Le Go et le bypass d'antivirus me sont tombés dessus pour la première fois, en finale, chrono en main. C'est la mentalité de gagnant qui pousse à tenter quand même.
- **Ne jamais fermer le PC trop tôt.** Nous avions abandonné l'AV Bypass et quitté la salle. Une dernière tentative, à cinq minutes de la fin, c'est ce qui a marqué.
- **Garder ses propres fichiers.** Le flag est passé parce que le dernier payload était encore enregistré sur mon PC, pas sur la machine que nous avions effacée.
- **L'ordre change toujours.** Les mêmes équipes de tête se retrouvent encore et encore. Nous en avons gagné une ; nous avons fini troisièmes à la suivante. C'est ça, cette scène, et c'est ce qui donne envie d'y jouer.

Merci à Fendi, Dooom et Reset, et à ESIG TechSphere pour l'événement. Merci aussi à Smile 0_0 et Cyber_Rangers, qui ont partagé le podium avec nous. Sur cette scène, nous sommes rivaux un week-end et amis le suivant.

_Photos : l'auteur et ESIG TechSphere_
