---
title: "SecureNav : chiffrer les requêtes que HTTPS laisse voir"
description: "Une vidéo affirmait qu'on ne peut pas cacher les requêtes HTTP. Nous en avons fait notre projet de première année : une extension Chrome et un middleware Python qui chiffrent les appels à une API, en plus de HTTPS."
date: 2026-07-31 18:00:00 +0000
last_modified_at: 2026-12-28 23:00:00 +0000
categories: [Projets]
tags: [securenav, crypto, chrome-extension, python, aes-gcm, rsa]
image:
  path: /assets/img/posts/securenav/cover.png
  alt: "SecureNav : une extension Chrome et un middleware Python, séparés par un proxy qui ne peut rien lire"
---

Les requêtes HTTP, il est impossible de les cacher.

C'est, en substance, ce que j'ai entendu dans une vidéo TikTok de ZMB Stack, au milieu d'un test d'intrusion sur une plateforme web. J'aurais pu faire défiler. À la place, une question m'est restée dans la tête : **et pourquoi pas ?** Pourquoi ne pourrait-on pas chiffrer les requêtes entre une application et son serveur, au point que celui qui les intercepte n'y comprenne rien ?

Cette question est devenue SecureNav, notre projet de première année à IPNet. Voici son histoire complète : l'idée, les deux mois passés sur l'architecture, une première version qui avait l'air de marcher mais qui était trouée, et celle qui tient aujourd'hui devant un proxy.

> Cet article est daté de la fin du projet, le 31 juillet 2026. Il a été mis à jour le 28 décembre 2026 avec la version 2.1.
{: .prompt-info }

## En bref

| Élément | Détails |
|:---|:---|
| **Projet** | SecureNav, version 2.1 |
| **But** | Chiffrer les appels d'une application web à son API, en plus de HTTPS |
| **Composants** | Extension Chrome (Manifest V3) et middleware Python |
| **Cryptographie** | AES-256-GCM, RSA-OAEP, HKDF-SHA256 |
| **Cadre** | IPNet Institute of Technology, projet PPE 300, 2025-2026 |
| **Équipe** | AMOUSSOU Elpidio Alexis, KALETI Ariel, KWAMI Timothée Komi |
| **Encadrement** | Daniel BATANA, avec les conseils de M. AHOUNDA |
| **Tests** | 101 côté serveur, 28 dans un vrai navigateur Chromium |
| **Code** | [github.com/elpidio-alex/SecureNav](https://github.com/elpidio-alex/SecureNav) |

## Le problème : HTTPS s'arrête parfois en chemin

Quand le cadenas s'affiche dans le navigateur, on se dit que personne ne peut lire l'échange. C'est vrai sur le trajet. Mais dans beaucoup de réseaux, ce trajet a une étape.

Un proxy d'inspection, par exemple, reçoit la connexion chiffrée, l'ouvre, regarde ce qu'elle contient, puis la referme avant de l'envoyer au serveur. Un répartiteur de charge peut faire la même chose. À cet endroit précis, tout est en clair :

- le contenu envoyé et reçu ;
- l'adresse complète, avec ses paramètres ;
- les en-têtes, donc les jetons d'accès ;
- les cookies, donc les sessions.

Celui qui contrôle cet équipement, ou qui l'a compromis, n'a rien à casser. Il lui suffit de lire. Nous pensions surtout aux PME qui hébergent leurs applications de gestion sur un serveur local et y font passer toute leur activité.

L'idée de SecureNav tient en une phrase : **chiffrer une deuxième fois, dans le navigateur, et ne déchiffrer que juste devant l'application.**

## D'où vient l'idée

Au départ, nous ne devions pas du tout faire ça.

En première année à IPNet, chaque groupe choisit un projet pour l'année. Le nôtre s'appelait « développement d'un chiffreur de fichiers avec signature numérique » : AES et RSA combinés pour le chiffrement, du hachage pour la signature. Nous avions même un petit programme qui chiffrait des fichiers, et il marchait.

Mais nous voulions un projet à présenter à la JPOPE, la journée portes ouvertes de l'école. Nous en avons parlé avec notre encadreur, puis avec M. AHOUNDA, un autre encadreur d'IPNet. C'est au fil de ces discussions que l'idée de chiffrer des requêtes plutôt que des fichiers a pris forme. Elle rejoignait la question que cette vidéo m'avait laissée.

Les briques restaient les mêmes : AES, RSA, un chiffrement hybride. Le terrain, lui, changeait complètement.

## Deux mois pour un schéma

Le projet se validait par étapes. La première, la maîtrise des protocoles, est passée. La deuxième, l'architecture, nous a retenus environ deux mois, entre les cours et les examens. Nous avons dû la présenter à peu près quatre fois.

Le reproche était toujours le même : notre schéma n'expliquait pas le fonctionnement. Nous dessinions une **architecture réseau**, avec des machines, des ports et des flèches. On voyait où étaient les choses, mais pas l'essentiel : **comment les clés s'échangent.**

Sur le moment, c'était frustrant. Avec le recul, c'était la bonne question. Dans un système de chiffrement, les machines sont un détail. Tout se joue dans trois réponses : qui crée la clé, qui la reçoit, et qui peut la voir passer.

![Schéma de la version 1 : zone client avec Chrome, service worker et proxy local, zone serveur avec middleware, backend et clés](/assets/img/posts/securenav/v1-architecture.png){: .shadow .rounded-10 }
_L'architecture de la version 1, telle qu'elle figure dans notre premier manuel de déploiement_

Voici le schéma que j'aurais aimé savoir dessiner à l'époque. Il ne montre que l'échange de clés :

![Diagramme de séquence : la clé publique est vérifiée, l'extension chiffre un secret avec RSA, le middleware l'ouvre et répond avec une seconde clé](/assets/img/posts/securenav/echange-cles-fr.svg){: .shadow .rounded-10 }
_Le parcours complet d'un appel dans la version actuelle_

## La version 1 : ça marche, donc c'est bon ?

Une fois l'architecture validée, nous sommes passés au code, puis à un petit déploiement sur deux machines virtuelles : un Windows Server pour le serveur, un Windows pour le poste de l'employé. Nous avons mis un petit site sur le serveur et envoyé des requêtes.

![Terminal Windows Server : les trois tâches SecureNavBackend, SecureNavHTTP et SecureNavMiddleware sont en cours d'exécution](/assets/img/posts/securenav/v1-serveur-taches.png){: .shadow .rounded-10 }
_Côté serveur : les trois composants démarrent avec Windows_

![Menu de l'extension SecureNav 1.0 affichant l'état ACTIF](/assets/img/posts/securenav/v1-extension-active.png){: .shadow .rounded-10 }
_Côté poste : l'extension est active_

Ensuite sont venus le manuel de déploiement, les tests devant l'enseignante, puis la présentation, qui s'est bien passée. Le projet était validé.

Pourtant, regardez bien cette capture. Elle vient de notre manuel, à l'étape « test du pipeline complet » :

![Page de test de la version 1 : la réponse affichée contient ciphertext, encrypted_key, iv et le mode symmetric](/assets/img/posts/securenav/v1-test-cle-visible.png){: .shadow .rounded-10 }
_Le test de la version 1, juste après un clic sur « Tester le chiffrement »_

Il y a deux problèmes sur cette image.

**Le premier saute aux yeux.** La page affiche du texte chiffré. L'extension chiffrait bien la requête, mais ne déchiffrait jamais la réponse : l'application recevait un paquet qu'elle ne pouvait pas lire.

**Le second est bien plus grave.** Le champ `encrypted_key` porte mal son nom. En mode `symmetric`, le serveur y mettait la clé AES **en clair**, à côté du message qu'elle protège. C'est une porte blindée avec la clé scotchée dessus. Notre propre code le disait, en commentaire :

```python
return {
    'encrypted_key': handler.get_key(),  # clé AES en clair
    'iv':            iv,
    'ciphertext':    ciphertext
}
```

Nous avions remarqué que la réponse restait chiffrée. Mais l'étape était déjà validée, et je ne suis pas allé plus loin. C'est exactement comme ça qu'une faille survit : pas parce que personne ne la voit, mais parce que tout le reste a l'air de marcher.

## L'autopsie

En décembre, j'ai rouvert le projet pour l'analyser comme si c'était celui d'un autre. La liste était longue.

| Faille de la version 1 | Conséquence | Correction |
|:---|:---|:---|
| Clé AES envoyée avec la réponse | Toute réponse lisible par celui qui l'intercepte | Une clé par sens, et celle de la réponse ne circule jamais |
| Réponses jamais déchiffrées | Application inutilisable | L'extension déchiffre et rend une réponse normale |
| Retour au clair en cas d'erreur | Il suffisait de provoquer une panne pour tout lire | L'appel échoue, et le serveur refuse le clair |
| AES-CBC sans authentification | Une trame modifiée pouvait passer | AES-GCM : le moindre octet changé est détecté |
| Aucune protection contre le rejeu | Une requête copiée était acceptée une seconde fois | Horodatage authentifié et identifiant à usage unique |
| Clé privée du serveur présente sur le poste client | Un poste volé suffisait à tout déchiffrer | Elle ne quitte plus le serveur |
| Dossier du projet servi sur le port 5500 | La clé privée se téléchargeait sans mot de passe | Seule la page de test est servie, et l'ancienne clé est abandonnée |
| Transport en HTTP simple | La clé publique pouvait être remplacée en route | HTTPS obligatoire et empreinte de clé épinglée |
| Extension active sur tous les sites | Risque de casser n'importe quel site | Seule l'API déclarée est concernée |
{: .wrap-table }

La faille que je préfère raconter est celle du retour au clair, parce qu'elle part d'une bonne intention. Si le chiffrement échouait, l'extension renvoyait la requête normalement, pour ne pas gêner l'utilisateur :

```javascript
} catch (error) {
  console.error('[SecureNav] ERREUR CHIFFREMENT :', error.message, error);
  return originalFetch(input, init);   // la requête part en clair
}
```

Un attaquant n'avait donc pas besoin de casser AES. Il lui suffisait de faire échouer le chiffrement. **Une sécurité qui s'efface en cas de problème n'est pas une sécurité.**

## La version 2 : tout reprendre par les clés

J'ai réécrit le protocole. L'ensemble du code, de la version 1 à la version 2.1, a été écrit avec l'assistance de l'IA Claude.

![Architecture de SecureNav 2.1 : page web, extension Chrome, proxy qui ne voit que des trames chiffrées, middleware Python et API](/assets/img/posts/securenav/architecture-fr.svg){: .shadow .rounded-10 }
_L'architecture actuelle_

### Un secret par appel

À chaque appel, l'extension tire 32 octets au hasard. Ce secret ne chiffre rien directement. Il passe dans HKDF, qui en tire des clés séparées : une pour la requête, une pour la réponse.

```javascript
const secret = crypto.getRandomValues(new Uint8Array(32));
const material = await subtle.importKey('raw', secret, 'HKDF', false, ['deriveKey']);
const [requestKey, responseKey, encrypted] = await Promise.all([
  deriveKey(material, 'request', 'encrypt'),
  deriveKey(material, 'response', 'decrypt'),
  subtle.encrypt({ name: 'RSA-OAEP' }, publicKey, secret)
]);
```

Seul le secret voyage, chiffré avec la clé publique RSA du serveur. Le middleware l'ouvre avec sa clé privée, refait le même calcul et obtient les deux mêmes clés. La clé de la réponse n'a donc **jamais** besoin de circuler. Le trou de la version 1 n'est pas rebouché : il n'a plus de raison d'exister.

### Pourquoi deux algorithmes

| Algorithme | Force | Limite | Rôle ici |
|:---|:---|:---|:---|
| **RSA** | On peut chiffrer sans partager de secret au préalable | Lent, et limité à de petits messages | Transporter 32 octets |
| **AES-GCM** | Très rapide, et détecte toute modification | Les deux côtés doivent avoir la même clé | Chiffrer les données |
{: .wrap-table }

C'est le chiffrement hybride : RSA transporte la clé, AES transporte les données. C'est aussi ce que faisait notre chiffreur de fichiers du début. L'idée n'a pas été perdue.

### Ce qui circule vraiment

Voici une vraie trame, capturée pendant un essai et découpée champ par champ :

![Découpage d'une trame : marqueur SNV2, identifiant de clé, horodatage, longueur, secret chiffré, IV et requête chiffrée](/assets/img/posts/securenav/trame-fr.svg){: .shadow .rounded-10 }
_Les 551 octets d'un appel à l'API_

Le début reste lisible, car le serveur doit savoir quelle clé utiliser et de quand date la requête. Mais AES-GCM l'authentifie : on peut le lire, pas le modifier. La méthode, l'URL, les en-têtes, les cookies de l'API et le corps sont tous dans la partie illisible.

### Le rejeu

Chiffrer ne suffit pas. Imaginez une requête « virer 50 000 FCFA », parfaitement chiffrée. Un attaquant ne peut pas la lire, mais il peut la copier et la renvoyer dix fois.

Le serveur vérifie donc l'horodatage, puis enregistre un identifiant tiré du secret. S'il le revoit, il refuse :

```python
if replay_id in self._seen:
    raise ProtocolError("replayed_request")
```

L'ordre compte : l'identifiant n'est enregistré qu'**après** la vérification de la trame. Sinon, n'importe qui pourrait remplir cette mémoire avec des trames bidon.

### La faille que j'avais laissée passer

La version 2.0 semblait terminée. En la relisant d'un œil hostile, un détail ressortait : les cookies passaient encore hors du tunnel, protégés par HTTPS seulement.

Or la clé publique du serveur est, par définition, publique. Un proxy qui lit un cookie de session peut fabriquer **sa propre** requête, la chiffrer correctement et se faire passer pour l'utilisateur. L'essai l'a confirmé : une requête forgée avec le cookie d'un autre était acceptée.

Dans la version 2.1, les cookies de l'API voyagent dans la trame chiffrée. L'extension les garde en mémoire, et les pages n'y ont pas accès. La leçon est nette : le meilleur chiffrement du monde ne vaut rien si le badge d'accès passe à côté.

## La preuve

Une promesse de sécurité ne vaut que si on essaie de la casser. J'ai donc placé, entre le navigateur et le serveur, un proxy qui déchiffre HTTPS, exactement celui contre lequel SecureNav a été conçu. Puis j'ai envoyé « Bonjour SecureNav ».

![En haut, la requête lisible envoyée par la page. En bas, la même requête vue par le proxy : des octets illisibles](/assets/img/posts/securenav/preuve-fr.svg){: .shadow .rounded-10 }
_La même requête, vue des deux côtés_

| Recherché dans les 11 038 octets lus par le proxy | Trouvé |
|:---|:---:|
| Le message « Bonjour SecureNav » | Non |
| Le cookie de session | Non |
| Le chemin `/api/test` | Non |
| Le paramètre `source=page` | Non |

Pendant ce temps, dans le navigateur, l'application fonctionne normalement :

![Page de test de la version 2 : la réponse du serveur est lisible et contient le message Bonjour SecureNav](/assets/img/posts/securenav/v2-page.png){: .shadow .rounded-10 }
_La page reçoit enfin une réponse lisible_

![Menu de l'extension SecureNav 2.1 : protection active, empreinte de la clé, clé vérifiée par épinglage](/assets/img/posts/securenav/v2-extension.png){: .shadow .rounded-10 }
_L'empreinte commence par `35a5e650cb8b9784` : c'est l'identifiant de clé qu'on retrouve dans la trame plus haut_

Et si l'on tente d'appeler l'API directement, sans l'extension, le serveur répond par une erreur 426 : `encryption_required`.

Ces contrôles sont automatisés : 101 tests côté serveur et 28 dans un vrai Chromium, relancés par GitHub à chaque envoi de code. Ils couvrent le rejeu, la modification d'une trame, le faux serveur, l'appel en clair et le changement de clé en cours d'utilisation.

## Alors, la vidéo avait-elle tort ?

Oui et non, et c'est ce que ce projet m'a appris de plus intéressant.

**Non**, parce que l'utilisateur assis devant son navigateur pourra toujours voir ses propres requêtes. Il lui suffit de se placer avant le chiffrement. Si une application compte sur le secret de ses requêtes pour se protéger de ses utilisateurs, elle a déjà perdu. Sur ce point, la phrase est juste.

**Oui**, parce que sur le trajet, face à celui qui ne contrôle ni le poste ni le serveur, une requête peut devenir illisible, même après l'ouverture de HTTPS. C'est ce que fait SecureNav.

La vraie question n'est donc pas « peut-on cacher une requête ? », mais « **la cacher à qui ?** ».

## Ce que SecureNav ne fait pas

> SecureNav est un projet académique. Avant tout usage avec des données sensibles, il devrait être audité par un tiers indépendant.
{: .prompt-warning }

- **Il n'arrête pas un proxy actif.** Un équipement capable de modifier la page web peut y glisser son propre script et lire les données avant leur chiffrement. SecureNav protège de celui qui observe, pas de celui qui réécrit.
- **Il ne chiffre que les appels à l'API.** Les pages, les images et les scripts passent par HTTPS ordinaire.
- **Il ne protège pas un poste compromis.** Un logiciel espion voit ce que voit l'utilisateur.
- **Il n'offre pas de confidentialité persistante.** Si la clé privée est volée un jour, d'anciens échanges enregistrés pourraient être déchiffrés.
- **Il lui manque des essais réels.** La version 2.1 a été testée sur une seule machine. L'installation en service Windows, AWS KMS et le déploiement par stratégie de groupe restent à éprouver en conditions réelles.

## Un bon projet, mais pas un produit

SecureNav n'a finalement pas été présenté à la JPOPE. Nous y cherchions un projet pour lequel une entreprise accepterait de payer. Or, au Togo, nous ne voyions aucune PME acheter SecureNav, pour une raison simple : la plupart ne sauraient pas à quoi il sert.

C'est une leçon qu'aucun cours de cryptographie ne donne. On peut résoudre un vrai problème et rester invisible, parce que ceux qui l'ont ne savent pas qu'ils l'ont. De cette réflexion est né un autre projet, [LockFile, que je raconte dans l'article suivant](/fr/posts/lockfile/).

SecureNav, lui, s'arrête ici. C'était un projet scolaire, et il est terminé.

## Ce que j'en garde

- **Dessiner les clés avant les machines.** Il nous a fallu environ quatre présentations pour le comprendre, mais je ne l'oublierai plus.
- **« Ça marche » et « c'est sûr » sont deux phrases différentes.** La version 1 fonctionnait assez pour être validée.
- **Échouer franchement.** Un système de sécurité qui a un problème doit s'arrêter, pas continuer sans protection.
- **Relire son travail comme un attaquant.** Les pires failles étaient dans mon propre code, parfois signalées par un commentaire.
- **Écrire ses limites.** Un outil de sécurité qui prétend tout couvrir est plus dangereux que pas d'outil du tout.

## Aller plus loin

![Trois pages du manuel de déploiement : couverture, architecture et installation du serveur](/assets/img/posts/securenav/manuel-apercu.png){: .shadow .rounded-10 }
_Le manuel de déploiement de la version 2.1_

| Document | Contenu | Lien |
|:---|:---|:---|
| **Architecture** | Schéma de déploiement et parcours d'une requête, 2 pages | [Télécharger le PDF](/assets/docs/securenav/architecture-securenav-2.1.pdf) |
| **Manuel de déploiement** | Installation, configuration, dépannage et exploitation, 14 pages | [Télécharger le PDF](/assets/docs/securenav/manuel-deploiement-securenav-2.1.pdf) |
| **Code source** | Extension, middleware, tests et documentation | [Voir sur GitHub](https://github.com/elpidio-alex/SecureNav) |
{: .wrap-table }

## Merci

SecureNav est un projet de groupe. J'ai porté l'architecture et le code ; **KALETI Ariel** et **KWAMI Timothée Komi** ont contribué aux documents du projet, comme la nomenclature et la facture pro forma. Merci à eux.

Merci à **Daniel BATANA**, notre encadreur, et à **M. AHOUNDA**, dont les discussions ont fait naître l'idée. Merci enfin à ceux qui nous ont renvoyés, encore et encore, à notre schéma : ils avaient raison.
