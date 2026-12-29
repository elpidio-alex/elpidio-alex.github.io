---
title: "ME² BIO-SCHOOL : j'avais une idée, mon ancien prof en avait une autre"
description: "J'ai écrit à mon ancien prof de SVT pour lui présenter une application. Quinze jours plus tard, j'en terminais une autre : la sienne. Voici comment on construit des cours en direct, payants, pour des élèves qui n'ont parfois que très peu de réseau."
date: 2026-11-30 18:00:00 +0000
last_modified_at: 2026-12-29 21:00:00 +0000
categories: [Projets]
tags: [me2-bio-school, react, typescript, supabase, livekit, pwa]
image:
  path: /assets/img/posts/me2-bio-school/cover.png
  alt: "Logo du Moniteur Emerite Eli et deux écrans de la plateforme ME² BIO-SCHOOL"
---

Au départ, ce n'était pas du tout cette application que je voulais créer.

J'avais une idée : réunir les livres et les anciens sujets d'examen du collège et du lycée, en PDF, téléchargeables gratuitement depuis un téléphone. Avant de coder quoi que ce soit, je voulais un avis franc, celui de quelqu'un qui passe ses journées avec des élèves. J'ai donc écrit à mon ancien professeur de SVT, le **Moniteur Emerite Eli**.

L'idée lui a plu. Puis, au fil de la discussion, il m'a posé une question : est-ce qu'on pourrait faire une application pour donner des cours en vidéo, en direct, avec un accès payant ?

Je lui ai répondu que oui. Et je lui ai demandé s'il la voulait pour lui.

C'était le 15 novembre 2026. Le 28, sa plateforme était en ligne.

> Cet article est daté du 30 novembre 2026, jour où la première version a été terminée. Il a été mis à jour le 29 décembre 2026 avec les dernières améliorations. Il est publié avec l'accord du Moniteur Emerite Eli.
{: .prompt-info }

## En bref

| Élément | Détails |
|:---|:---|
| **Projet** | ME² BIO-SCHOOL |
| **Pour qui** | Le Moniteur Emerite Eli, professeur de SVT au Togo |
| **But** | Donner des cours de SVT en direct aux élèves de Première et de Terminale, où qu'ils soient |
| **Forme** | Application web installable, sur Android et iPhone |
| **Site** | React, TypeScript, Vite, Tailwind CSS |
| **Données et vidéo** | Supabase et LiveKit |
| **Réalisation** | AMOUSSOU Elpidio Alexis, avec l'assistance de l'IA Claude |
| **Adresse** | [me-bio-school.pages.dev](https://me-bio-school.pages.dev) |
{: .wrap-table }

## Ce qu'il fallait construire

Le modèle était clair : un live TikTok, mais dans un espace à lui, réservé à ceux qui ont payé. En le traduisant en besoins techniques, on obtient ceci :

| Le besoin | Ce que ça impose |
|:---|:---|
| Un élève au village doit pouvoir suivre | Peu de données, un mode sans image, des coupures bien gérées |
| Android ou iPhone, sans distinction | Une application web plutôt que deux applications séparées |
| Celui qui n'a pas payé n'entre pas | Un contrôle sur le serveur, pas seulement à l'écran |
| L'accès s'arrête tout seul | Une date de fin pour chaque élève |
| Le moniteur gère tout lui-même | Un espace de gestion utilisable au téléphone |
| Commencer sans gros budget | Des outils libres ou gratuits au départ |
{: .wrap-table }

Aucune de ces lignes n'est extraordinaire. C'est leur addition qui l'est : **de la vidéo en direct, payante, sur une mauvaise connexion.**

## Un lien plutôt qu'un magasin d'applications

La première décision a été de ne pas passer par le Play Store ni l'App Store.

ME² BIO-SCHOOL est une **application web installable** (une PWA). L'élève reçoit un lien, l'ouvre, et peut l'ajouter à son écran d'accueil. Elle a son icône, elle s'ouvre en plein écran, et il n'y a rien à télécharger dans un magasin. Une seule version du code sert tous les téléphones.

![Trois écrans : la page d'accueil, l'inscription et la connexion](/assets/img/posts/me2-bio-school/accueil-inscription.png){: w="1310" h="870" .shadow .rounded-10 }
_L'accueil, l'inscription et la connexion_

L'identifiant est le **numéro de téléphone**, avec un mot de passe. Pas d'adresse e-mail : beaucoup d'élèves n'en utilisent pas, et une étape de plus à l'inscription, c'est déjà un élève perdu.

## Vue d'ensemble

![Vue d'ensemble : les téléphones, l'application web, les données et la vidéo](/assets/img/posts/me2-bio-school/architecture-fr.svg){: .shadow .rounded-10 }
_Une vue volontairement simplifiée : la plateforme est en activité_

Le travail se partage en trois : une application web légère, une base de données qui garde les comptes et les cours, et un service de vidéo.

Le téléphone du moniteur n'envoie son image qu'une fois, et le service de vidéo la relaie à chaque élève. C'est essentiel : si le moniteur devait envoyer lui-même sa vidéo à trente élèves, sa connexion mobile s'effondrerait en quelques secondes.

## Tenir sur une petite connexion

C'était l'exigence centrale, alors elle a guidé presque tous les choix.

**Charger peu.** L'ouverture demande environ 160 Ko de code compressé, moins qu'une photo ordinaire. Le module vidéo, presque aussi lourd à lui seul, n'est téléchargé qu'au moment d'entrer dans un cours. Un élève qui vient seulement lire une fiche ne le paie jamais.

**Laisser le choix.** Avant de rejoindre un direct, l'élève choisit sa qualité. Le mode **audio seul** coupe complètement l'image :

| Mode | Données par heure, estimation |
|:---|---:|
| **Vidéo économique** | environ 100 Mo |
| **Audio seul** | environ 25 Mo |

**Adapter en route.** Quand la connexion devient mauvaise pendant le cours, l'application propose elle-même de passer en audio seul. On perd le tableau, on garde l'explication.

**Ne pas punir une coupure.** Si le réseau tombe un instant, l'élève n'est pas déconnecté et revient dans le cours automatiquement. Si c'est le moniteur qui coupe, la salle reste ouverte et l'attend.

![Trois écrans élève : l'accueil avec un cours en direct, le choix de la qualité, l'abonnement](/assets/img/posts/me2-bio-school/espace-eleve.png){: w="1310" h="870" .shadow .rounded-10 }
_Côté élève : le cours du moment, le choix de la qualité et l'abonnement (données fictives)_

## Payer avec son téléphone

Au Togo, on paie avec **Mixx by Yas** ou **Moov Money**. Une carte bancaire n'aurait servi à presque personne.

Le parcours reste volontairement simple :

1. L'élève choisit une formule et envoie l'argent depuis son téléphone.
2. Il déclare son paiement dans l'application.
3. Le moniteur vérifie qu'il a bien reçu l'argent, puis valide.
4. L'accès s'ouvre aussitôt, pour la durée payée. S'il restait des jours, ils sont conservés.

À la date de fin, l'accès se ferme de lui-même. Personne n'a de liste à tenir ni d'élève à relancer dans un cahier.

![Deux écrans moniteur : la liste des élèves et la préparation du direct](/assets/img/posts/me2-bio-school/espace-moniteur.png){: w="876" h="870" .shadow .rounded-10 }
_Côté moniteur : les élèves et la préparation du direct (données fictives)_

La validation est manuelle, et c'est un choix. Un paiement automatique demande un compte marchand et des démarches. Pour démarrer vite, un humain qui vérifie suffit.

## La vraie serrure n'est pas à l'écran

Voici l'erreur la plus courante dans ce genre d'application : cacher le bouton « Rejoindre » à ceux qui n'ont pas payé, et croire que c'est protégé.

Un bouton caché n'arrête personne. L'application tourne sur le téléphone de l'élève, donc elle est entre ses mains. Le vrai contrôle doit se faire ailleurs, là où l'utilisateur n'a pas la main : **sur le serveur.** L'écran peut se tromper, la réponse reste non.

Pour la vidéo, le principe est celui d'un billet d'entrée, à un nom, délivré au moment d'entrer :

![Principe du billet : l'élève demande à entrer, le serveur vérifie son droit d'accès, puis délivre ou refuse un billet](/assets/img/posts/me2-bio-school/billet-fr.svg){: .shadow .rounded-10 }
_Pas de lien à faire circuler : chacun passe par le contrôle_

Et pour le compte qu'on prêterait à toute la classe ? **Un seul téléphone à la fois.**

Je m'arrête là volontairement. La plateforme est faite pour de vrais élèves et de vrais paiements : le détail de ses protections n'a pas sa place dans un article.

## Le bug qu'aucun ordinateur ne montrait

Un code qui passe ses tests n'a pas encore rencontré la réalité.

Pendant un direct sur un vrai téléphone, impossible de remonter en haut de l'écran. La zone des questions occupait presque toute la hauteur et gardait pour elle les gestes du doigt. Sur un ordinateur, avec une souris, ce bug n'existe pas. C'est tout l'intérêt de tester sur l'appareil que les gens ont vraiment en main.

Fin décembre, j'ai aussi relu toute la sécurité de la plateforme et renforcé ce qui devait l'être. Une application qui encaisse de l'argent n'est jamais « finie ».

## Les limites

- **On ne peut pas empêcher quelqu'un de filmer un écran** avec un autre téléphone. Aucune plateforme ne le peut.
- **La vidéo a un coût.** Un site peut vivre longtemps gratuitement ; un direct doit passer par un serveur qui travaille pour chaque spectateur. Plus les élèves seront nombreux, plus il faudra de moyens.

## Ce que j'en garde

- **Demander un avis peut changer le projet.** Je cherchais une critique de mon idée. J'ai trouvé un vrai besoin, chez quelqu'un qui savait exactement à quoi il servirait.
- **Un client ne parle pas en fonctions.** Il parle de l'élève au village et de celui qui n'a pas payé. Le traduire, c'est déjà la moitié du travail.
- **La contrainte rend meilleur.** Sans l'exigence de la petite connexion, l'application aurait été plus lourde, pour tout le monde.
- **Simple aujourd'hui vaut mieux que parfait plus tard.** Une validation à la main, tout de suite, vaut mieux qu'un paiement automatique dans six mois.
- **La sécurité se place là où l'utilisateur n'a pas la main.** Sur le serveur, jamais seulement à l'écran.

Mon idée de départ, les livres et les anciens sujets gratuits, attend toujours son tour.

## Voir la plateforme

| Pour | Adresse |
|:---|:---|
| **Découvrir ou s'inscrire** | [me-bio-school.pages.dev](https://me-bio-school.pages.dev) |

Le code n'est pas public, puisque la plateforme appartient à une activité réelle.

## Merci

Merci au **Moniteur Emerite Eli**, d'abord pour ses cours, ensuite pour sa confiance. On imagine rarement, en apprenant la SVT au lycée, qu'on construira un jour la salle de classe de son professeur.
