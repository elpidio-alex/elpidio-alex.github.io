---
title: "Hack The Holidays CTF 2026: 47th out of 1071, in the middle of the Christmas break"
description: "Three hours of solo web CTF the day after Christmas: 1071 participants, 14 challenges solved and a 47th place, in a category that is not my cup of tea."
date: 2026-12-26 18:00:00 +0000
categories: [Achievements, CTF Competitions]
tags: [hack-the-holidays, web, owasp, peshawar-pentesters]
pin: true
pin_order: 3
image:
  path: /assets/img/certifications/hack-the-holidays-ctf-2026.jpg
  alt: Hack The Holidays CTF 2026 certificate of participation awarded to Elpidio Alexis AMOUSSOU
---

On 26 December, the day after Christmas, I spent three hours breaking web applications. We were on holiday and there was celebrating to do, but I did not want to lose my touch. I also picked the ground where I am least comfortable: a web-only CTF, played solo, against more than a thousand people.

I finished **47th out of 1071 participants**, with 14 challenges solved.

## At a glance

| Item | Details |
|:---|:---|
| **Event** | [Hack The Holidays CTF 2026](https://peshawarpentesters.org/) |
| **Organizer** | Peshawar Pentesters |
| **Date** | 26 December 2026, 15:00 to 18:00 UTC (3 hours) |
| **Format** | Online CTF, individual |
| **Platform** | WebVerse Labs |
| **Scope** | Web, API and server-side security: around thirty challenges |
| **Participants** | 1071 |
| **My handle** | 0xR3v3ng3r |
| **Result** | **47th**, 3125 points, 14 challenges solved (4 Easy, 5 Medium, 5 Hard) |

## Why play a CTF over the holidays

First, to train. The Christmas break is there to rest, but in security a few weeks without practice quickly show. Three hours was a good compromise: long enough to do serious work, short enough not to miss the celebrations.

Second, because I knew the hosts. Hack The Holidays is run by Peshawar Pentesters, the same team behind [HackTheWeb CTF 2026](/posts/hacktheweb-2026/), which I had played three weeks earlier on the same platform.

Finally, because web is not really my cup of tea. I am more used to steganography, binary exploitation, reverse engineering and cryptography. In a regular CTF, when a web challenge resists, I can always go and look elsewhere. Here there was no elsewhere, and that was exactly what I wanted to try.

## The three hours

### Starting with the Easy ones

My plan was simple: take the Easy challenges first, to bank some points and find a rhythm, then move up. After an hour, I had solved three or four of them.

I had expected to go faster. But even an Easy challenge takes time: you have to understand the application, find the input that matters, test leads that go nowhere, and then write the exploit.

### Meanwhile, at the top of the leaderboard

Ten minutes after the start, I looked at the leaderboard. **TheGreen** and **laxama**, a player from Pakistan, already had 8 solves each.

Eight. In ten minutes. We had barely started, and I wondered how that was even possible.

TheGreen had already topped HackTheWeb earlier in the month, and went on to win this one too. laxama ended up 11th. It says a lot about this format: a lightning start does not guarantee the podium, because three hours give plenty of people time to catch up.

### Medium, then Hard

After the Easy challenges I moved on to the Medium ones, then to the Hard ones. The bugs change at that point: spotting a suspicious parameter is no longer enough, you have to understand how the application was built, and often get around a protection that is already there.

I ended up solving five Medium and five Hard challenges. For someone out of their element, that is the part I am happiest with.

### Between 20th and 80th place

The leaderboard never stopped moving. Throughout the CTF I swung between 20th and 70th place, and at one point I even dropped to 80th. It always works the same way: you solve a challenge and climb, you get stuck on the next one, and meanwhile everyone else moves forward.

So I kept solving, one challenge after another. My last flag came in at 17:40, twenty minutes before the end.

## The result

![Top of the Hack The Holidays CTF 2026 leaderboard: TheGreen first with 7325 points, 0x3xPl01t3r second, Forester third](/assets/img/posts/hack-the-holidays-2026/leaderboard-top.png){: w="1396" h="908" .shadow .rounded-10 }
_The top of the leaderboard right after the end: TheGreen first, with 29 challenges solved_

![Hack The Holidays CTF 2026 leaderboard: 0xR3v3ng3r, Togo, 47th with 3125 points and 14 challenges solved](/assets/img/posts/hack-the-holidays-2026/leaderboard-rank-47.png){: w="1396" h="908" .shadow .rounded-10 }
_My row, at the very bottom: 47th, Togo, 3125 points_

| | Points | Challenges solved |
|:---|:---|:---|
| **1st** (TheGreen) | 7325 | 29 |
| **25th** (J4v) | 5025 | 21 |
| **47th** (0xR3v3ng3r) | 3125 | 14 |

47th out of 1071 is within the top 5%. At HackTheWeb, the published leaderboard stopped at the Top 25 and I was not in it, so I had no rank to quote. This time I have one, and it gives me something to measure the next events against.

The gap to the top is still clear. TheGreen solved twice as many challenges as I did in the same time, and I was 1900 points short of the Top 25.

## The 14 challenges

I wrote up every challenge I solved, with the reasoning, the full exploit and how to fix the flaw.

### Easy

* [Menace Comics (SQL injection)](/posts/hack-the-holidays-menace-comics/): a pagination parameter that returns the result of any SQLite subquery.
* [Tockerry (SSI injection)](/posts/hack-the-holidays-tockerry/): an `.shtml` page that executes directives slipped into the author name.
* [DoubleFigure (broken access control)](/posts/hack-the-holidays-doublefigure/): a members-only vault guarded by nothing more than a cookie set at sign-up.
* [RelationWho (PHP type juggling)](/posts/hack-the-holidays-relationwho/): a login bypassed by sending something other than a string as the password.

### Medium

* [Topout (IDOR)](/posts/hack-the-holidays-topout/): any member's signed waiver, fetched from their base64-encoded email.
* [Mealrun (NoSQL injection)](/posts/hack-the-holidays-mealrun/): internal promo codes that only the browser bothered to hide.
* [Opened (RCE via Ruby `open()`)](/posts/hack-the-holidays-opened/): an avatar import by URL turned into command execution.
* [Expensed (HTML injection to LFI)](/posts/hack-the-holidays-expensed/): a PDF invoice that carries a file from the server.
* [Castiron (IDOR via GraphQL)](/posts/hack-the-holidays-castiron/): an unpublished podcast episode, reachable by its id.

### Hard

* [Rostrum (stored XSS)](/posts/hack-the-holidays-rostrum/): a booby-trapped talk proposal, read by the programme committee.
* [Clearclaim (XXE via XInclude)](/posts/hack-the-holidays-clearclaim/): classic XXE is blocked, but XInclude was forgotten.
* [Rosterly (Java deserialization)](/posts/hack-the-holidays-rosterly/): a cookie holding an unsigned Java object, where changing the email is enough.
* [Tangent (stored XSS)](/posts/hack-the-holidays-tangent/): DOMPurify does its job, then the moderation view undoes it.
* [Scribe (Handlebars SSTI)](/posts/hack-the-holidays-scribe/): a template engine advertised as harmless, taken all the way to code execution and privilege escalation.

They are all filed under [Writeups > Hack The Holidays CTF 2026](/categories/hack-the-holidays-ctf-2026/).

## What I take away

* **Leaving your comfort zone pays off.** Web is not my speciality, and yet that is where I picked up the most new things in three hours.
* **What the client sends proves nothing.** A cookie set at sign-up, a base64 email, a filter in the browser, an unsigned Java object: four challenges, and each time a server that trusts whatever it is given.
* **A partial protection is still an open door.** Clearclaim blocked classic XXE and Tangent used DOMPurify. In both cases, the flaw sat right next to the protection.
* **Speed is something you build.** Watching someone solve 8 challenges in ten minutes shows how much room I have left. Recognising a flaw faster starts with having seen many of them before.
* **Starting with the simplest ones helps you last.** The first flags put points on the board and set the rhythm before the challenges that take time.

It was a good experience, and a good way to spend three hours of the holidays.

## Thanks

Thank you to **Peshawar Pentesters** for running a second CTF this month, and for doing it over the holidays.

Thank you to **WebVerse Labs**, who hosted the challenges, and to the other sponsors of the event: TryHackMe, APIsec University, APIsec University Pakistan, CYBRIXEN, CyberDefenders, HackingHub, Apidog and CodeCrafters.

And thank you to all the other players. Congratulations to TheGreen, 0x3xPl01t3r and Forester on the podium, and to laxama for a start I will not forget any time soon.
