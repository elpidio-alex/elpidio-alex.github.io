---
title: "NCTF 2026 : adzogbo (boot2root Active Directory)"
description: "Un domaine Active Directory attaqué mot de passe faible après mot de passe faible. Non résolu : le dernier compte a résisté."
date: 2026-11-30 13:40:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, active-directory]
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Boot2Root / Active Directory (200 pts) |
| **Flag** | `NCTF{...}` |
| **Statut** | Non résolu (bloqué sur le mot de passe de `j.olympio` ; instance expirée) |
| **Résolu par** | **5KY11D01** |

---

![adzogbo : aperçu](/assets/img/posts/nctf/nctf-adzogbo-01-brief.svg){: .shadow .rounded-10 }


### Write-up de adzogbo

Un contrôleur de domaine Active Directory Samba (`ADZOGBO.LOCAL`, `10.100.28.100`) exposé via le VPN WireGuard de l'équipe, avec LDAP et SMB. Le chemin est une casse de mots de passe faibles étape par étape jusqu'au compte qui détient l'accès confidentiel. Un foothold et trois comptes sont tombés ; `j.olympio` a résisté avant l'expiration de l'instance.

> Write-up honnête : le chemin prévu est confirmé jusqu'au compte final.
{: .prompt-warning }

#### Reconnaissance et foothold

Un scan complet confirme un contrôleur de domaine (LDAP/SMB/Kerberos, pas de SSH/WinRM/web). Le SMB anonyme expose un partage `public` dont le `welcome.txt` liste les logins (`a.mensah`, `k.eyadema`, `d.agbeko`, `svc-backup`, `j.olympio`). La lecture LDAP anonyme fuit un mot de passe dans une description :

```
sAMAccountName: svc-backup
description: Backup service account - Temp pwd: Backup2026!
```

Authentifié en `svc-backup` (via LDAPS, le bind authentifié en clair étant refusé), c'est un simple Domain User : aucun partage, SPN, AS-REP, DCSync ou ACL déléguée exploitable (tout vérifié).

#### Brute-force Kerberos

Le verrouillage de compte est désactivé (`lockoutThreshold = 0`), un indice clair. Le brute-force Kerberos AS-REQ (bien plus rapide que SMB) avec une liste ciblée `[Mot][Année ou 123]!` casse trois comptes :

```
[+] VALID: a.mensah:Welcome123!
[+] VALID: k.eyadema:Winter2025!
[+] VALID: d.agbeko:Spring2026!
```

Deux pièges à noter : le `getKerberosTGT` d'impacket n'est pas thread-safe (utiliser le multiprocessing), et un `/tmp` tmpfs plein bloquait les écritures jusqu'à nettoyage.

#### La cible et le mur

Sonder les partages cachés révèle `Confidential`, qui renvoie `ACCESS_DENIED` (il existe) à chaque compte cassé. LDAP montre que `j.olympio` (Junior Olympio) est le « Project manager - Confidential access », donc seul lui peut lire le partage du flag. Son mot de passe n'est pas saisonnier, pas basé sur Junior/Project/Confidential, et pas dans le haut de rockyou sous le schéma `[Mot][chiffres]!`. Le DC a commencé à throttler les requêtes Kerberos, puis l'instance a expiré. Pour terminer sur une instance fraîche : un dictionnaire hybride plus profond contre `j.olympio` avec un outil rapide comme `kerbrute`, puis lire `\\DC\Confidential` une fois le mot de passe tombé.

#### La logique et les failles

Des mauvaises configurations AD réalistes enchaînées. (1) **Lecture LDAP anonyme** plus **mot de passe en clair dans une description de compte** (`svc-backup`) : le point d'entrée. (2) Une **politique de mots de passe faible et prévisible** (`[Mot][Année ou 123]!`) avec **verrouillage désactivé** fait du brute-force le chemin voulu ; trois comptes tombent immédiatement. (3) Un **partage SMB sensible** (`Confidential`) protégé uniquement par le mot de passe faible d'un seul utilisateur, donc la confidentialité repose entièrement sur un secret devinable. Aucune escalade technique (DCSync, Kerberoast, AS-REP, abus d'ACL) n'existe ; le chemin est la casse de mots de passe.

#### Comment corriger toutes les failles

- **Désactiver le bind LDAP anonyme** et ne jamais stocker de mot de passe dans une description ; auditer et purger les champs `description`/`info`/`comment`.
- **Imposer une vraie politique de mots de passe** (longueur, complexité, interdire les schémas `Saison+Année+!` et les mots de passe compromis) et forcer le changement des mots de passe « temporaires ».
- **Activer le verrouillage de compte** (et le smart lockout) et surveiller les pics d'échecs Kerberos/SMB.
- **Comptes de service :** utiliser des gMSA (mots de passe gérés longs) et le moindre privilège, pas un mot de passe trivial.
- **Le partage `Confidential` :** ne pas faire reposer la confidentialité sur un seul mot de passe utilisateur faible ; chiffrer les données sensibles, restreindre par groupe, journaliser les accès, et sortir ces données du DC.


![adzogbo : exécution](/assets/img/posts/nctf/nctf-adzogbo-02-run.svg){: .shadow .rounded-10 }

---

*Challenge par **5KY11D01***
