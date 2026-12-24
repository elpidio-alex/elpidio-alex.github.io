---
title: "IPNET CYBER BATTLE 2026: From Outsiders to Champions"
description: "Seven months after joining the club, I won a 24-hour team CTF with Chibrax2000. This is how it felt from the inside."
date: 2026-08-23 20:00:00 +0000
categories: [Achievements, Academic]
tags: [cyber-battle, ipnet, chibrax2000, steganography, teamwork, togo]
image:
  path: /assets/img/posts/ipnet-cyber-battle-2026/cover.jpg
  alt: Chibrax2000 with the first prize of IPNET CYBER BATTLE 2026
---

I joined the IPNET CYBER CLUB in January 2026. In August, my team won its annual competition. I had seven months of CTF behind me, not even a full year, and I honestly did not think we could do it.

This is the story of IPNET CYBER BATTLE 2026 as I lived it, from a chair at the morning workshop to the moment our team name was announced.

## At a Glance

| Attribute | Details |
|:---|:---|
| **Event** | IPNET CYBER BATTLE 2026, 3rd edition |
| **Organizer** | IPNET CYBER CLUB, IPNET Institute of Technology, Togo |
| **Dates** | August 22 to 23, 2026 |
| **Format** | 24-hour team CTF with live technical rounds |
| **Field** | 10 teams of 3 players |
| **My team** | Chibrax2000 |
| **Result** | **1st place, 2765 points** |

![Group photo of the participants, organizers and guests](/assets/img/posts/ipnet-cyber-battle-2026/group-photo.jpg){: w="1400" h="734" .shadow .rounded-10 }
_Participants, organizers and guests of the 2026 edition_

## Three Outsiders

Chibrax2000 was made up of Fendi, Dooom and me, 5KY11D01. We were all cybersecurity students: two of us in first year, one in second year.

<div class="row row-cols-1 row-cols-sm-3 g-3 mb-4">
  <div class="col">
    <div class="card h-100">
      <img src="/assets/img/posts/ipnet-cyber-battle-2026/player-fendi.jpg" class="card-img-top" width="500" height="500" alt="Portrait of Fendi">
      <div class="card-body text-center">
        <h5 class="card-title mt-0 mb-1">Fendi</h5>
        <p class="card-text small mb-1">Kodjogan Josias KOUDADZE</p>
        <p class="card-text text-muted small mb-0">First-year student<br>Lockpicking</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100">
      <img src="/assets/img/posts/ipnet-cyber-battle-2026/player-5ky11d01.jpg" class="card-img-top" width="500" height="500" alt="Portrait of 5KY11D01">
      <div class="card-body text-center">
        <h5 class="card-title mt-0 mb-1">5KY11D01</h5>
        <p class="card-text small mb-1">Elpidio Alexis AMOUSSOU (me)</p>
        <p class="card-text text-muted small mb-0">First-year student<br>Arena: Steganography</p>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100">
      <img src="/assets/img/posts/ipnet-cyber-battle-2026/player-dooom.jpg" class="card-img-top" width="500" height="500" alt="Portrait of Dooom">
      <div class="card-body text-center">
        <h5 class="card-title mt-0 mb-1">Dooom</h5>
        <p class="card-text small mb-1">Tchamiye Lidao TCHENDIE</p>
        <p class="card-text text-muted small mb-0">Second-year student<br>Arena: Web</p>
      </div>
    </div>
  </div>
</div>

![The three members of Chibrax2000 in front of the event banner](/assets/img/posts/ipnet-cyber-battle-2026/chibrax2000-team.jpg){: w="1400" h="958" .shadow .rounded-10 }
_Chibrax2000, from left to right: Fendi, me and Dooom_

Before the competition, we saw ourselves as outsiders. Across the room were master's students, graduates and people who had been doing this for years. Our goal was simple: show up and learn as much as possible. Winning was not part of the plan.

## The Morning Workshop

The event opened with a public workshop, with talks on topics such as defensive security careers, responsible hacking and bug bounty.

![Dooom speaking into a microphone during the workshop](/assets/img/posts/ipnet-cyber-battle-2026/workshop-question.jpg){: w="800" h="1200" .shadow .rounded-10 .w-50 }
_My teammate Dooom taking the microphone during the workshop_

![Students listening to a talk during the workshop](/assets/img/posts/ipnet-cyber-battle-2026/workshop-audience.jpg){: w="1400" h="933" .shadow .rounded-10 }
_Listening to the talks with a few friends. I am second from the left, in the beige jacket_

## The Virtuoso Arena

The main CTF ran for the full 24 hours, with several live rounds alongside it. One of them was the Virtuoso Arena. For each selected category, every team sent one specialist. The specialists all faced the same challenge, away from their teammates and without any AI. The first three to solve it earned bonus points for their team.

Dooom represented us in the web category.

![Dooom and other players concentrating on their laptops during the web round](/assets/img/posts/ipnet-cyber-battle-2026/arena-web.jpg){: w="1400" h="1052" .shadow .rounded-10 }
_The web round of the Virtuoso Arena. Dooom is on the right_

I took the steganography seat.

![Two players working on their laptops during the steganography round](/assets/img/posts/ipnet-cyber-battle-2026/arena-steganography-1.jpg){: w="1400" h="933" .shadow .rounded-10 }
_The steganography round. I am on the right_

### A Flag in Two Halves

We received a single file, and the flag was split into two parts.

| Part | Obstacle | Idea |
|:---|:---|:---|
| **First half** | The file was a JPG whose header had been removed, so no tool recognized it as an image | Restore the JPG header, then extract the hidden data with `steghide` |
| **Second half** | An image on the competition website showed birds lined up in a row | Read the birds as a cipher and decode them with [dcode.fr](https://www.dcode.fr/) |

I recovered the first half. It came down to knowing what a JPG file is supposed to look like. Every JPG starts with the same few bytes. Without them, the picture is still there, but software no longer knows how to read it:

```text
FF D8 FF    signature expected at the start of every JPG file
```

Once the header is back, the file opens as a normal image and the usual steganography tools work again:

```bash
steghide extract -sf image.jpg
```

The second half beat everyone. Not a single player in the arena found it. The clue was on the competition website, outside the file we were given.

> Lesson learned: in steganography, the challenge is not always inside the file you are given. Look at everything around it too.
{: .prompt-tip }

![Players at their laptops, with me in the center](/assets/img/posts/ipnet-cyber-battle-2026/arena-steganography-2.jpg){: w="1400" h="933" .shadow .rounded-10 }
_The steganography round again. I am in the center_

## Code Review and Lockpicking

Two other live rounds had nothing to do with the usual CTF board.

**Code Review** was a team effort. We stood in front of the jury with a piece of vulnerable code and three minutes to find the flaws, name them and explain how to fix them, with no computer and no AI. I found the vulnerabilities, and Dooom did the talking for the team.

**Lockpicking** was Fendi's moment. There was no terminal and no command to run, only a real lock to open by hand. Fendi opened it and brought 100 points back to the team.

## The Moment We Believed It

We had come to learn. Then, towards the end, we realized that we could actually win.

The final gap was small:

| Rank | Team | Points |
|:---|:---|:---|
| **1st** | **Chibrax2000** | **2765** |
| 2nd | n0_m3Rcy | 2675 |
| 3rd | Cyber_Rangers | 2575 |

Ninety points separated us from second place after 24 hours.

When they announced that we had won, I could not hold it in. These two photos say it better than I can.

![Laughing with joy after the announcement](/assets/img/posts/ipnet-cyber-battle-2026/victory-reaction-1.jpg){: w="1400" h="931" .shadow .rounded-10 }
_Right after the announcement_

![Clenching both fists in celebration](/assets/img/posts/ipnet-cyber-battle-2026/victory-reaction-2.jpg){: w="1400" h="973" .shadow .rounded-10 }
_I really did not expect it_

By the grace of God, the outsiders had won.

## Lifting the Trophy

We lifted the trophy together, with Essowèréou Charles ASSIMTI, the president of the club, at our side. The organizing committee he led made this edition possible.

![The team lifting the trophy together](/assets/img/posts/ipnet-cyber-battle-2026/trophy-1.jpg){: w="1400" h="1091" .shadow .rounded-10 }
_Lifting the Cyber Battle 2026 trophy_

![The team shouting with joy around the trophy](/assets/img/posts/ipnet-cyber-battle-2026/trophy-2.jpg){: w="1400" h="982" .shadow .rounded-10 }
_Celebrating with the president of the club_

Along with the trophy and the medals, the first prize included:

* A cheque for 100,000 FCFA
* Three annual Hack The Box Pro Labs and VIP+ subscriptions
* The champions' T-shirts

![The team holding the cheque, the trophy and the certificates](/assets/img/posts/ipnet-cyber-battle-2026/prizes-1.jpg){: w="1400" h="933" .shadow .rounded-10 }
_The cheque, the trophy and our certificates_

![The team with two members of the organization, holding the first prize](/assets/img/posts/ipnet-cyber-battle-2026/prizes-2.jpg){: w="1400" h="861" .shadow .rounded-10 }
_With two members of the event staff_

## What I Take Away

* **Experience is not everything.** I had seven months of CTF behind me, and we finished ahead of people who had been at it for years.
* **Coming to learn is a good strategy.** We came for the experience and left with the first prize.
* **A team is more than three individuals.** Fendi opened the lock, Dooom took the web arena and spoke for us, and I handled the steganography and the code review. Each of us brought something the others needed.

Thank you to Fendi and Dooom, to the IPNET CYBER CLUB, and to everyone who kept the event running for 24 hours.

## Further Reading

The facts about the format, the scores and the prizes come from the organizer's own account, which covers the whole event in much more detail: [IPNET CYBER BATTLE 2026: Building a 24-Hour University CTF](https://assimti-charles.tech/posts/ipnet-cyber-battle-2026/), by Essowèréou Charles ASSIMTI.

_Photos: IPNET CYBER BATTLE_
