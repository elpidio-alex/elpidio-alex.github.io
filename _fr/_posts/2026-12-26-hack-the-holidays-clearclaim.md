---
title: "Hack The Holidays CTF 2026 : Clearclaim (Web, XXE via XInclude)"
date: 2026-12-26 21:30:00 +0000
categories: [Writeups, Hack The Holidays CTF 2026]
hidden: true
tags: [ctf, hacktheholidays, web, xxe, xinclude]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | [Hack The Holidays CTF 2026](https://peshawarpentesters.org/) |
| **Catégorie** | Web / XML External Entity (XXE) |
| **Difficulté** | Hard (350 pts) |
| **Plateforme** | WebVerse Labs |
| **Flag** | `WEBVERSE{69ab10efc52c3b1046f077c50a565c8c}` |
| **Résolu par** | **0xR3v3ng3r** |

---

### XXE via XInclude, en contournant « entités externes désactivées »

**Présentation.** Clearclaim est une chambre de compensation pour cabinets dentaires : on téléverse un fichier de réclamation, le serveur le valide et le route. Un mot saute aux yeux : le fichier de réclamation est au format XML. Dès qu'un serveur parse du XML fourni par l'utilisateur, le premier réflexe est XXE (XML External Entity).

**Reconnaissance.** On se connecte à la demo practice et on trouve la fonction d'upload. La validation passe par :

```
POST /api/claims/validate     (multipart, champ "claim" = le fichier XML)
```

Le serveur parse le XML et renvoie un rapport de validation qui réaffiche certains champs (provider, subscriber, remarks). Ce reflet est important : si on arrive à faire injecter le contenu d'un fichier dans un champ affiché, on pourra l'exfiltrer directement dans la réponse.

**Première tentative : XXE classique (et pourquoi elle échoue).** Le payload XXE manuel classique déclare une entité externe et l'utilise dans un champ :

```xml
<?xml version="1.0"?>
<!DOCTYPE claim [ <!ENTITY xxe SYSTEM "file:///flag.txt"> ]>
<claim> ... <remarks>&xxe;</remarks> ... </claim>
```

Ici, ça ne fonctionne pas : le parseur a les entités externes désactivées (bonne pratique partielle contre XXE). L'entité `&xxe;` n'est pas résolue. Beaucoup s'arrêteraient là en concluant « pas de XXE ».

![XXE classique bloqué](/assets/img/posts/hack-the-holidays-2026/clearclaim/fig1_blocked.png){: .shadow .rounded-10 }

**La vulnérabilité : XInclude reste actif.** Désactiver les entités externes ne suffit pas, car un parseur XML offre une autre fonctionnalité d'inclusion de ressources : XInclude. C'est un mécanisme distinct (espace de noms `http://www.w3.org/2001/XInclude`) qui inclut un fichier sans passer par une entité ni un `DOCTYPE`. Si le parseur a XInclude activé (souvent le cas par défaut dans certaines configs, ex. libxml2 / Java), on peut lire un fichier local :

```xml
<claim xmlns:xi="http://www.w3.org/2001/XInclude">
  ...
  <remarks>
    <xi:include href="file:///flag.txt" parse="text"/>
  </remarks>
</claim>
```

`parse="text"` inclut le fichier en tant que texte brut (et non comme du XML à parser), indispensable pour un fichier qui n'est pas du XML, et le contenu de `/flag.txt` est inséré dans `<remarks>`, qui est réaffiché dans le rapport de validation. C'est une variante de XXE (CWE-611) qui contourne la contre-mesure « entités externes désactivées ».

**Capture du flag.** On soumet la réclamation contenant le `xi:include` pointant sur `file:///flag.txt`. Le rapport de validation renvoie le contenu du fichier dans le champ `remarks` :

![Flag exfiltré via XInclude](/assets/img/posts/hack-the-holidays-2026/clearclaim/fig2_flag.png){: .shadow .rounded-10 }

**Flag :** `WEBVERSE{69ab10efc52c3b1046f077c50a565c8c}`

### Exploit final (script A vers Z)

`exploit.py` construit une réclamation valide contenant un `xi:include` vers `file:///flag.txt` (et teste quelques chemins), l'envoie à `/api/claims/validate`, et extrait le flag du rapport.

```bash
python exploit.py https://<instance>.mystery-challenges.webverselabs-pro.com
```

### Analyse

**Le chemin d'attaque de A à Z.** Le portail accepte un fichier XML de réclamation et en réaffiche certains champs dans son rapport de validation. Le parseur bloque les entités externes, ce qui neutralise le payload XXE classique, mais il laisse XInclude actif. On construit donc une réclamation qui inclut, via `<xi:include href="file:///flag.txt" parse="text"/>`, le contenu du fichier flag dans un champ réaffiché (`remarks`). Le serveur lit le fichier, l'insère dans le document, puis renvoie ce champ dans le rapport : le flag apparaît directement dans la réponse.

**La logique derrière le challenge.** La vulnérabilité est une injection XML / XXE (CWE-611), mais le challenge est pédagogique car il montre qu'une contre-mesure incomplète donne un faux sentiment de sécurité. Beaucoup de développeurs « corrigent » XXE en désactivant uniquement les entités externes (`DOCTYPE`/`ENTITY`), en oubliant que le même parseur expose d'autres surfaces d'attaque, ici XInclude, qui permettent exactement la même chose (lecture de fichiers locaux, voire SSRF via `href="http://..."`). Le réflexe « j'ai bloqué les entités, donc je suis protégé contre XXE » est donc faux. La faille est aggravée par le fait que le serveur réaffiche le contenu parsé, transformant une lecture de fichier en exfiltration directe (in-band).

**Comment corriger les failles.** Il faut durcir le parseur XML de façon complète, pas partielle : désactiver le chargement des DTD, les entités générales et de paramètre, et le traitement XInclude (`setXIncludeAware(false)`), et plus largement désactiver la résolution de toute ressource externe (`ACCESS_EXTERNAL_DTD` / `ACCESS_EXTERNAL_SCHEMA` à chaîne vide en Java, `resolve_entities=False` / `no_network=True` avec lxml, etc.). La meilleure approche reste un parseur configuré « secure processing » par défaut, et la validation du document contre un schéma strict n'autorisant que les éléments métier attendus. Enfin, ne jamais réafficher tel quel le contenu parsé d'un document utilisateur, ce qui ferme le canal d'exfiltration in-band même si une inclusion passait malgré tout.

---

*Challenge résolu par **0xR3v3ng3r***
