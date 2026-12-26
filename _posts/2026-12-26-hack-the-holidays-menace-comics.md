---
title: "Hack The Holidays CTF 2026: Menace Comics (Web, SQL Injection)"
date: 2026-12-26 20:00:00 +0000
categories: [Writeups, Hack The Holidays CTF 2026]
hidden: true
tags: [ctf, hacktheholidays, web, sqli, sql-injection, sqlite]
---

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | [Hack The Holidays CTF 2026](https://peshawarpentesters.org/) |
| **Category** | Web / SQL injection (SQLite numeric oracle) |
| **Difficulty** | Easy (250 pts) |
| **Platform** | WebVerse Labs |
| **Flag** | `WEBVERSE{3d8388ee4956099b7adc7ef29ca7ef9c}` |
| **Solved By** | **0xR3v3ng3r** |

---

### SQL injection through a numeric oracle in the catalog

**Overview.** Menace Comics is an online comics catalog. The home page lists items with an identifier like `MNC-<number>` and accepts a pagination parameter `?start=<N>`. As soon as a numeric parameter is injected into a database query, we think SQL injection, here against a SQLite backend.

**Reconnaissance.** Playing with `start`, we see it controls which item appears first (a kind of OFFSET). Passing not a number but an expression, we observe the server evaluates it:

![The numeric oracle via start](/assets/img/posts/hack-the-holidays-2026/menace-comics/fig1_oracle.png){: .shadow .rounded-10 }

```
?start=1       -> first item: MNC-2
?start=1+1     -> first item: MNC-3      (so 1+1 was computed = 2)
?start=(SELECT 3) -> MNC-4
```

In other words, the value rendered in `MNC-<n>` depends on the SQL result of our expression: `n = <expr> + 1`. This is a numeric oracle: the server returns, in clear, the result of any scalar subquery. It is a SQL injection (SQLite), exploitable by direct extraction (almost in-band).

**The vulnerability: `start` injected without parameterization.** The `start` parameter is concatenated into the query (something like `... LIMIT 1 OFFSET <start>` or `... WHERE id > <start>`), with no prepared statement. So we can put a subquery there and read its result through the displayed identifier. Since SQLite exposes `sqlite_master`, we first map the database:

```sql
?start=(SELECT count(*) FROM sqlite_master WHERE type='table')
?start=(SELECT ... name ... FROM sqlite_master ... LIMIT 1 OFFSET i)
```

We find a `staff_notes` table (internal notes) with a `note` column. That is the target.

**Exploitation: character-by-character extraction.** The oracle returns only a number. To read a string (the `note` content), we convert it into numbers with SQLite functions: `length(expr)` for the string length, `unicode(substr(expr, pos, 1))` for the character code at position `pos`. We rebuild the note character by character:

```sql
?start=(length((SELECT note FROM staff_notes LIMIT 1)))
?start=(unicode(substr((SELECT note FROM staff_notes LIMIT 1), POS, 1)))
```

Parallelizing the positions makes extraction fast. The internal note contains the flag.

![Flag extraction from staff_notes](/assets/img/posts/hack-the-holidays-2026/menace-comics/fig2_flag.png){: .shadow .rounded-10 }

**Flag:** `WEBVERSE{3d8388ee4956099b7adc7ef29ca7ef9c}`

### Final exploit (A to Z)

`exploit.py` uses the `MNC-<n>` oracle as a read primitive: it confirms the injection (`1+1`), counts the `staff_notes` rows, then exfiltrates the `note` column character by character (via `length`/`unicode`/`substr`) and extracts the flag.

```bash
python exploit.py https://<instance>.mystery-challenges.webverselabs-pro.com
```

### Analysis

**The attack path, end to end.** The catalog's `start` parameter is injected without parameterization into a SQLite query, and the value rendered in the `MNC-<n>` identifier reflects the result of the supplied expression: we therefore have an oracle returning the result of any scalar subquery. We map the database via `sqlite_master`, spot the `staff_notes` table, then exfiltrate its `note` column character by character using `length()`, `substr()` and `unicode()`. The internal note contains the flag.

**The logic behind the challenge.** This is a SQL injection (CWE-89), the king of web vulnerabilities. The interesting point is the exfiltration channel: there is no error message or direct text output, but a numeric identifier computed from our input. That is enough to build an oracle: anything that can be reduced to a number (length, a character code, a boolean comparison) can be read. The challenge shows an injection need not return data "in clear" to be catastrophic: a simple numeric reflection turns the database into an open book. Storing a secret in a table (`staff_notes`) reachable by the same connection worsens the impact.

**How to fix it.** The fix is the absolute standard: prepared / parameterized queries (bound placeholders) for every user input, including "numeric" parameters like `start`, plus type validation (force `start` to be a bounded positive integer) and rejection of any non-conforming value. Never concatenate input into a SQL query. As defense in depth: limit the database account's rights (read-only on only the needed tables, no access to internal tables like `staff_notes` from the catalog context), do not expose values computed from untrusted input, and do not store secrets in clear in front-queryable tables. A WAF can help but does not replace parameterization.

---

*Challenge solved by **0xR3v3ng3r***
