---
title: "NCTF 2026 : cine-noctambule (JS obfusqué + endpoint caché)"
description: "Un JavaScript obfusqué, un endpoint caché et un faux flag pour les joueurs pressés."
date: 2026-11-30 12:10:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, web]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Web (easy, 100 pts) |
| **Flag** | `NCTF{345b50b51c0d079db4cfbeab}` |
| **Résolu par** | **5KY11D01** |

---

![cine-noctambule : aperçu](/assets/img/posts/nctf/nctf-cine-noctambule-01-brief.svg){: .shadow .rounded-10 }


### Write-up de cine-noctambule

Le site d'un cinéma de quartier cache un secret dans son JavaScript et un endpoint caché à appeler correctement. Un faux flag est planté pour piéger les joueurs pressés.

> L'URL d'instance ci-dessous est propre à chaque joueur et éphémère.
{: .prompt-info }

#### Reconnaissance

Lire le code source de la page d'accueil révèle un commentaire de debug :

```html
<!-- TODO(dev): retirer ce script de debug -->
<script src="/script.js"></script>
```

`script.js` est obfusqué (packé avec un `eval(...)` final).

#### Désobfuscation

Remplacer le `eval(` final par `console.log(` et exécuter sous Node affiche le code d'origine, qui contient deux choses :

```javascript
// 1) un FAUX flag (leurre)
var fake = "NCTF{th1s_1s_n0t_7h3_r34l_fl46}";   // « this is not the real flag »
// 2) un endpoint caché
var xhr = new XMLHttpRequest();
xhr.open("GET", "/keys.php");
```

Le flag affiché est un piège. Le vrai chemin passe par `/keys.php`.

#### Exploitation

Un GET sur `/keys.php` renvoie une chaîne hex ; la décoder :

```bash
curl -s https://hhycddgiet2o7ilk.t.ctf.tg/keys.php
echo "7072306a336374307230305f6d613574337230306d5f6b3379" | xxd -r -p ; echo
# pr0j3ct0r_r00m_ma5t3r_k3y
```

Soumettre cette clé en POST pour « entrer dans la salle de projection » :

```bash
curl -s -X POST -d "key=pr0j3ct0r_r00m_ma5t3r_k3y" https://hhycddgiet2o7ilk.t.ctf.tg/keys.php
# NCTF{345b50b51c0d079db4cfbeab}
```

**Flag :** `NCTF{345b50b51c0d079db4cfbeab}`

#### La logique et les failles

Sécurité par l'obscurité plus un leurre. Un script de debug laissé en production (révélé par un commentaire HTML) est réversible (l'obfuscation ne protège rien, elle ralentit juste le lecteur) et dévoile un endpoint caché `/keys.php`. La faille logique : `/keys.php` donne le secret (la clé hex) à qui le demande, puis accepte ce même secret pour délivrer le flag. Le faux flag piège ceux qui s'arrêtent trop tôt. Tout était accessible côté client, rien n'était réellement protégé.

#### Comment corriger toutes les failles

- **Ne jamais laisser de code de debug en production.** Retirer `script.js` et les commentaires `TODO` ; un secret ne doit jamais transiter par le navigateur de l'utilisateur.
- **Ne pas se fier à l'obfuscation.** Tout ce qui est envoyé au client (JS, clés, endpoints) est lisible ; les secrets restent côté serveur.
- **Revoir la logique de `/keys.php` :** un endpoint ne doit pas donner un secret puis l'accepter comme preuve d'identité. L'accès au flag doit dépendre d'une vraie authentification/autorisation côté serveur, pas d'une clé publiquement récupérable.
- **Supprimer les leurres**, qui n'ajoutent aucune sécurité.


![cine-noctambule : exécution](/assets/img/posts/nctf/nctf-cine-noctambule-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
