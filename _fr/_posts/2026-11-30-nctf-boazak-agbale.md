---
title: "NCTF 2026 : boazak-agbale (forge par extension de longueur MD5)"
description: "Forger une signature MD5(secret + message) valide sans le secret, par extension de longueur."
date: 2026-11-30 12:20:00 +0000
categories: [Writeups, NCTF 2026]
hidden: true
tags: [ctf, nctf, crypto]
math: true
---

## Résumé du challenge

| Attribut | Détails |
|:---|:---|
| **Événement** | NCTF 2026 (CTF national du Togo) |
| **Catégorie** | Crypto (extension de longueur) |
| **Flag** | `NCTF{f30e4622da5acde270fc4771}` |
| **Résolu par** | **5KY11D01** |

---

![boazak-agbale : aperçu](/assets/img/posts/nctf/nctf-boazak-agbale-01-brief.svg){: .shadow .rounded-10 }


### Write-up de boazak-agbale

Un serveur accepte un message signé comme `user=guest` avec une signature `MD5(secret + message)`. On lui fait accepter `user=admin` sans connaître le secret, via une attaque par extension de longueur. La valeur du flag est propre à chaque joueur.

> La valeur du flag est propre à chaque joueur ; refaire la méthode sur ton instance.
{: .prompt-info }

#### La vulnérabilité

Le MAC est `signature = MD5(secret + message)`. MD5 traite les données par blocs de 64 octets et expose son état interne comme empreinte finale. Si un attaquant connaît une signature valide **et** la longueur du secret, il peut reprendre le calcul et ajouter ses propres données, produisant une signature valide pour :

```text
secret + message + PADDING + données_attaquant
```

où `PADDING` est le remplissage « glue » de MD5. En partant de la signature de `user=guest`, on ajoute `&user=admin` ; beaucoup de serveurs lisent le dernier `user=...`, donc admin gagne.

Le piège spécifique : le serveur fait `bytes.fromhex(msg)`, attendant le message en **hex**. C'est important car le padding contient des octets non imprimables (`0x80`, `0x00`) qui survivent à l'encodage hex mais pas à un encodage URL naïf.

#### Exploitation

La longueur du secret est inconnue, on la brute-force de 0 à 64 avec `hashpumpy` :

```python
import hashpumpy, requests, re
B = "https://<instance>.t.ctf.tg"
known_sig = "fd92543334a3d1b61b24be404ddaadef"   # MD5(secret + "user=guest")
known_msg = b"user=guest"
append    = b"&user=admin"

for secret_len in range(0, 65):
    new_sig, new_msg = hashpumpy.hashpump(known_sig, known_msg, append, secret_len)
    r = requests.get(f"{B}/admin", params={"msg": new_msg.hex(), "sig": new_sig}, timeout=20)
    if "NCTF{" in r.text:
        print(secret_len, re.search(r"NCTF\{[^}]+\}", r.text).group(0)); break
```

Sortie :

```
16 NCTF{f30e4622da5acde270fc4771}
```

À `secret_len = 16`, le serveur renvoie 200 et le flag. Le message forgé est `user=guest` + `\x80\x00...` (padding MD5) + `&user=admin`, envoyé en hex avec la signature recalculée. **Flag :** `NCTF{f30e4622da5acde270fc4771}`

#### La logique et les failles

La faille est un MAC maison de la forme `MD5(secret + message)`, vulnérable à l'extension de longueur : comme MD5 (et SHA-1, SHA-256) expose son état interne comme sortie, un attaquant connaissant une signature valide et la longueur du secret peut prolonger le message et calculer une signature valide sans le secret. Prolonger `user=guest` avec `&user=admin` donne admin. Le décodage hex (`bytes.fromhex`) laisse passer intacts les octets de padding non imprimables.

#### Comment corriger toutes les failles

- **Ne jamais utiliser `hash(secret + message)` comme signature.** Utiliser **HMAC** (`hmac.new(secret, message, hashlib.sha256)`), conçu pour résister à l'extension de longueur.
- **Comparer les signatures en temps constant** (`hmac.compare_digest`) pour éviter les attaques par timing.
- **Canonicaliser et valider les données signées :** parser proprement les paramètres et refuser les clés en double (deux `user=`), pour qu'un `&user=admin` ajouté ne puisse pas écraser la valeur légitime.
- **Abandonner MD5** pour tout usage de sécurité ; préférer SHA-256/SHA-3 via HMAC.


![boazak-agbale : exécution](/assets/img/posts/nctf/nctf-boazak-agbale-02-run.svg){: .shadow .rounded-10 }

---

*Challenge résolu par **5KY11D01***
