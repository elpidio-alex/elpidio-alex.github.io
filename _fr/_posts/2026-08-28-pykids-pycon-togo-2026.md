---
title: "PyKids à la PyCon Togo 2026 : enseigner Scratch, appris la veille à minuit"
description: "J'ai animé l'atelier PyKids pour des enfants à la PyCon Togo 2026. Python, je connaissais. Scratch, je ne l'avais jamais ouvert de ma vie."
date: 2026-08-28 20:00:00 +0000
categories: [Réalisations, Communauté]
tags: [pykids, pycon-togo, oozons, teaching, scratch, python, community, togo]
pin: true
pin_order: 2
image:
  path: /assets/img/posts/pykids-pycon-togo-2026/cover.jpg
  alt: "Je présente l'atelier PyKids devant les enfants, à la PyCon Togo 2026"
---

La veille, à minuit, je ne savais pas ce qu'était Scratch.

Le lendemain matin, je devais l'enseigner à une salle d'enfants, à la PyCon Togo 2026.

## En bref

| Élément | Détails |
|:---|:---|
| **Événement** | PyKids, l'atelier pour enfants de la PyCon Togo 2026 |
| **Organisateurs** | Python Togo, en partenariat avec la communauté Oozons |
| **Lieu** | UniPod, Lomé |
| **Date** | Vendredi 28 août 2026 |
| **Durée prévue** | 3 heures |
| **Public** | Entre 15 et 20 enfants et adolescents, dès le CM2 |
| **Au programme** | Scratch, puis Python |
| **Équipe Oozons** | Loukouman KERIM, Teddy ASSIH et moi |
| **Mon rôle** | Formateur principal |
{: .wrap-table }

## L'invitation

La PyCon Togo, c'est la conférence de la communauté Python du Togo. En 2026, elle ouvrait par une journée d'ateliers, dont un réservé aux plus jeunes : **PyKids**. Pour l'animer, Python Togo a invité la communauté Oozons.

Je sortais de deux semaines de [formation au lycée Avédji](/fr/posts/oozons-avedji-2026/) avec Oozons. On m'a confié l'animation de l'atelier.

![Affiche PyKids : initiation gratuite à la programmation, Scratch, Python, Django et IA](/assets/img/posts/pykids-pycon-togo-2026/poster.jpg){: w="1000" h="1000" .shadow .rounded-10 .w-75 }
_L'affiche de l'atelier. Django et l'IA étaient annoncés, mais on s'est concentrés sur Scratch et Python_

## Minuit, et un outil inconnu

Python, j'étais tranquille : je baignais dedans depuis des mois, avec [cinq applications](/fr/posts/python-sprint/) terminées au début du mois.

Scratch, c'était autre chose. Je ne l'avais jamais utilisé. Jamais. Je ne savais même pas de quoi il s'agissait.

> Scratch est un langage de programmation visuel, pensé pour les enfants. On n'écrit pas de code : on emboîte des blocs de couleur, comme un puzzle, pour faire bouger et parler des personnages.
{: .prompt-info }

Alors, la veille à minuit, je m'y suis mis. J'ai trouvé une vidéo YouTube de presque trois heures, et je l'ai regardée en vitesse x2,5. J'ai testé des petits trucs. J'ai choisi ce que j'allais faire avec les enfants. Puis j'ai généré le PowerPoint avec Claude, et on y est allés.

## Le premier bug de la journée : un câble HDMI

Arrivés sur place, on avait les ordinateurs, les diapositives et les enfants. Il manquait une seule chose : un câble HDMI pour projeter.

Il a fallu en trouver un. On l'a trouvé, et l'atelier a pu commencer.

![Je parle devant l'écran de projection, face aux enfants assis](/assets/img/posts/pykids-pycon-togo-2026/opening.jpg){: w="1400" h="933" .shadow .rounded-10 }
_C'est parti_

## Scratch : le chat et la chauve-souris

Notre projet : un petit jeu où l'on déplace un chat, qui doit aller parler à une chauve-souris. Et leur discussion devait être cohérente.

Dit comme ça, c'est simple. Mais essayez : si les deux personnages parlent en même temps, plus personne ne comprend rien. Pendant que l'un parle, l'autre doit se taire. Et il doit se taire exactement le temps que le premier a besoin pour finir sa phrase.

Voici l'idée, avec un exemple de dialogue :

| Temps | Le chat | La chauve-souris |
|:---|:---|:---|
| De 0 à 2 s | dit « Bonjour ! » pendant 2 secondes | attend 2 secondes |
| De 2 à 5 s | attend 3 secondes | dit « Bonjour, qui es-tu ? » pendant 3 secondes |
| De 5 à 7 s | dit « Je suis un chat ! » pendant 2 secondes | attend 2 secondes |
{: .wrap-table }

Je ne leur ai pas donné la solution. Je les ai amenés à la trouver : combien de temps parle le chat ? Et pendant ce temps, que fait la chauve-souris ?

![Je me penche au-dessus des participants pour suivre leur travail](/assets/img/posts/pykids-pycon-togo-2026/helping.jpg){: w="1400" h="933" .shadow .rounded-10 }
_De table en table, pendant que chacun cherche_

C'est là que je voulais les amener : **tout dépend de celui qui programme.** L'ordinateur ne devine rien. Chacun a son algorithme, chacun réfléchit à sa façon, et deux programmes différents peuvent être bons tous les deux. Le développeur a la main sur tout, alors autant viser le plus propre possible.

## Et Python ?

Ensuite, on est passés à Python. Les idées sont les mêmes, seule l'écriture change :

![Diapositive comparant Scratch et Python : bouger, parler, stocker une valeur](/assets/img/posts/pykids-pycon-togo-2026/slide-scratch-python.webp){: w="1400" h="788" .shadow .rounded-10 }
_La diapositive qui fait le pont entre les deux langages_

```python
print("Bonjour, PyCon Togo !")
```

Dans Scratch, le chat dit bonjour dans une bulle. En Python, c'est la console. Mais c'est bien l'enfant qui, dans les deux cas, a donné l'ordre.

<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:1rem;margin:1rem 0 .5rem;">
  <img src="/assets/img/posts/pykids-pycon-togo-2026/explaining.jpg" alt="J'explique, debout devant l'écran" loading="lazy" style="width:100%;aspect-ratio:4/5;object-fit:cover;border-radius:10px;box-shadow:0 2px 8px rgba(0,0,0,.18);">
  <img src="/assets/img/posts/pykids-pycon-togo-2026/support.jpg" alt="Des formateurs aident les participants sur leurs ordinateurs" loading="lazy" style="width:100%;aspect-ratio:4/5;object-fit:cover;border-radius:10px;box-shadow:0 2px 8px rgba(0,0,0,.18);">
  <img src="/assets/img/posts/pykids-pycon-togo-2026/room.jpg" alt="La salle pendant l'atelier, avec plusieurs encadrants entre les tables" loading="lazy" style="width:100%;aspect-ratio:4/5;object-fit:cover;border-radius:10px;box-shadow:0 2px 8px rgba(0,0,0,.18);">
</div>
<p style="text-align:center;font-size:.8rem;opacity:.75;">Expliquer, aider, circuler : une matinée d'atelier</p>

## « Est-ce qu'il y a de l'argent dans l'informatique ? »

C'est un enfant qui m'a posé la question. Directe, sans détour.

J'étais en première année. Je n'allais pas lui réciter une grille de salaires. Mais je lui ai répondu oui, et je lui ai parlé de mon domaine, la cybersécurité : pour moi, il n'est pas près de disparaître. Avec l'IA, de nouvelles failles sont publiées chaque jour, et il faudra toujours des gens pour les trouver et les corriger.

## Ce que je retiens

Ce qui m'a le plus marqué, c'est de voir qui était assis dans cette salle. Des collégiens. Une jeune fille qui venait d'avoir son CEPD. Des élèves de CM2, en train d'apprendre à programmer.

Moi, j'ai écrit mes premières lignes de HTML en octobre 2025, en arrivant à l'université. Avant ça, je n'avais pas d'ordinateur. Eux commencent à neuf, dix ou onze ans.

- **Savoir ne suffit pas, il faut savoir expliquer.** J'ai appris autant que les enfants ce jour-là, peut-être plus.
- **On peut enseigner ce qu'on vient d'apprendre.** Les pièges de Scratch, je les avais découverts quelques heures plus tôt. Je savais exactement où ils allaient bloquer.
- **Toujours avoir un câble HDMI dans son sac.**

Merci à Loukouman et à Teddy, sans qui l'atelier n'aurait pas tourné. Merci à la communauté Oozons pour la confiance, à Python Togo pour l'organisation, et à chaque enfant pour ses questions.

Mon attestation de la PyCon Togo 2026 est dans la galerie de la page [Réalisations](/fr/achievements/).

[Voir le post LinkedIn](https://www.linkedin.com/posts/elpidio-alexis-amoussou_pycontogo2026-pycontogo2026-pycontogo2026-activity-7500115225531265024-FV2v)
