---
title: "ESIG TECH ARENA 2026: Third Place, and a Lot of Firsts"
description: "A few weeks after winning IPNET CYBER BATTLE, Chibrax2000 came back to defend a reputation. We finished third, and did two things for the very first time under pressure."
date: 2026-09-26 20:00:00 +0000
categories: [Achievements, Academic, CTF Competitions]
tags: [esig-tech-arena, esig, chibrax2000, teamwork, togo, ctf]
image:
  path: /assets/img/posts/esig-tech-arena-2026/event/finalists-board.webp
  alt: The ESIG TECH ARENA 2026 finalists board, with Chibrax2000 among the top five teams
---

A few weeks after winning IPNET CYBER BATTLE 2026 with Chibrax2000, we entered another competition. This time we did not arrive as outsiders. We arrived as the team that had just won, and that changes everything: now there was a reputation to defend.

This is the story of the ESIG TECH ARENA 2026 CTF, as I lived it with my team. It is a story about two things I had never done in my life, both of which landed on us in the final, under a clock: reading a backend written in Go, and bypassing an antivirus. It is also the story of a flag we found in the last five minutes, after we had already given up.

We finished third. Here is how it went.

## At a Glance

| Attribute | Details |
|:---|:---|
| **Event** | ESIG TECH ARENA 2026, CTF track |
| **Organizer** | ESIG TechSphere, a club of ESIG Global Success, Togo |
| **Dates** | Online qualifier in mid-September, on-site finals on September 25 to 26, 2026 |
| **Format** | A Jeopardy qualifier online, then an on-site final over three live rounds |
| **Finalists** | The top 5 teams of the qualifier |
| **My team** | Chibrax2000 (four players) |
| **Result** | **3rd place in the final, 4052 points** |

ESIG TECH ARENA is organized by ESIG TechSphere, a club of the ESIG Global Success school. The 2026 edition was split into two tracks: a hackathon for developers and networking profiles, and a Capture The Flag for the security players. We came for the CTF.

![The participation certificate and the Challenger badge of the ESIG TECH ARENA 2026](/assets/img/posts/esig-tech-arena-2026/event/attestation-badge.jpg){: w="1020" h="768" .shadow .rounded-10 .w-75 }
_The participation certificate and the Challenger badge of the event_

## The Same Rivals, Again

There is something you learn quickly on the Togolese CTF scene: it is often the same handful of teams at the top, and only the order changes. The top three of IPNET CYBER BATTLE met again in this arena. The team that finished second there, then known as n0_m3Rcy, came back under a new name, Smile 0_0, and this time they would take first place. Another familiar rival, Cyber_Rangers, was there too.

So we did not come as underdogs. We came with the mindset of a winning team, with something to prove. That mindset is the thread that runs through this whole story.

## A Team of Four

For IPNET we were three. For ESIG TECH ARENA we were four. The core stayed the same: me, **5KY11D01**, the captain, with **Fendi** and **Dooom**. For this event we were joined by a fourth player, **Reset**, a friend of ours who already holds a degree in cybersecurity.

The split of work was the same as always. Dooom is our web and console specialist: anything browser, back-end and terminal goes to him. I lean toward reverse engineering, binary exploitation and cryptography. But I try to touch everything, so for the code review Dooom and I worked side by side, talking through every flaw.

## The Qualifier: Qualifying Fourth

The CTF opened online, in a Jeopardy format: a board of independent challenges, each worth points. Web, crypto, reverse, pwn and more. The rule was strict, and the organizers repeated it often: no AI. Teams caught solving with AI lost points, and a second attempt meant disqualification.

For most of the qualifier, the top of the board was the usual fight between three teams: us, Cyber_Rangers and Smile 0_0. We traded places. At one point in the middle of the night, we dropped to fourth while Cyber_Rangers went on a run.

![The qualifier scoreboard during the night, with Chibrax2000 fighting for a top spot](/assets/img/posts/esig-tech-arena-2026/event/qualifier-scoreboard.png){: w="1600" h="900" .shadow .rounded-10 }
_The online qualifier scoreboard, in the middle of the night_

Only the top five teams would reach the on-site final. When the points were tallied and the AI-flagged scores removed, the finalists were set. We qualified in **fourth place**.

![The ESIG TECH ARENA 2026 finalists board, top five teams](/assets/img/posts/esig-tech-arena-2026/event/finalists-board.webp){: w="1280" h="721" .shadow .rounded-10 }
_The five finalists, with Chibrax2000 in fourth_

## The Final: On Site, and Heavily Watched

The final was a different animal. On site, over the weekend, and strictly proctored: the organizers had promised it would be watched closely, with no room for AI, and they kept that promise.

![Chibrax2000 at work during the final](/assets/img/posts/esig-tech-arena-2026/event/team-at-work.jpg){: w="1080" h="720" .shadow .rounded-10 }
_Our team at work during the final. I did not take many photos that day, and I am not in this one_

The final was scored over three live rounds: Jeopardy, Code Review and AV Bypass. We started with Jeopardy, ate, and kept solving while the board stayed open. As in the qualifier, the top of the table was the same close fight. Here is how the three rounds went for us:

| Round | Our rank | Note |
|:---|:---|:---|
| Jeopardy | 4th | The usual close pack at the top |
| Code Review | **1st** (tied) | My best round of the day |
| AV Bypass | 2nd | A flag found in the last five minutes |

![The Jeopardy and Code Review rankings of the final](/assets/img/posts/esig-tech-arena-2026/event/finals-jeopardy-codereview.jpg){: w="1157" h="715" .shadow .rounded-10 }
_The final rankings for the Jeopardy and Code Review rounds_

## Code Review: A Language I Had Never Seen

The code review here was not the usual "one screen per team" format. A single large piece of code was projected in front of everyone. Every team read it, hunted for the vulnerabilities, and then went up to the jury one by one to present what they had found. There were points for spotting a flaw, points for explaining how to patch it, and bonus points for naming the exact CVE or CWE behind it.

We went through several languages: JavaScript, Python, Java, C, C#. It went well. In the Java code I managed to name the CVE behind a SQL injection in a database component, and we gave several CWE identifiers for the other flaws, including SQL injection in Python. Those names are where the points pile up, and they are a big part of why we topped this round.

Then the jury projected code in **Go**.

Here is the honest truth: it was the first time in my life I had even heard the language called Go, and the first time I had ever seen Go code. I had no idea what it looked like. And there we were with five minutes to read it, understand it, find the flaws and say how to patch them.

So I did the only thing left to do. I read a language I had never seen, followed the logic of the back end written in it, found the vulnerabilities in that Go back end, and explained how to patch them. Five minutes, a language I did not know, and it worked.

That is the thing about a winning mindset: when it comes down to the moment where you simply have to do it, you do it. We finished the code review in **first place**, tied on points.

## AV Bypass: The Last Five Minutes

Then came the round I will remember the longest: AV Bypass.

The goal was blunt. On a Windows 10 machine, with Windows Defender on and no EDR, get a remote shell, remote code execution on the target, without Defender flagging the file. We connected to the same network, shared the payload through a port, and the jury ran it on the target.

Here is the second honest truth of the day: I had never bypassed an antivirus in my life. I had just finished my first year. I did not even really know what AV bypass meant. So I stepped back and let Dooom lead, because he had a feel for it.

Thirty minutes in, Cyber_Rangers cracked it first and validated the round. They already had a way to get the shell; all they were missing was a way to keep Defender from flagging their file. They got their flag first, which is why they took the top score of the round.

We kept going for three hours. We could get the shell, but Defender kept flagging it. Every time. In the end we had enough. Dooom deleted everything, closed his laptop, and we all walked out of the room to get some air. As far as we were concerned, AV Bypass was lost.

Then someone said there were five minutes left.

And I remembered something. We had been testing the payloads on our own laptops, not on the jury machine, a `.bat` file we kept refining. The very last file we had tried, I had downloaded onto my own PC. So I told Dooom, whose real name is Yves: the last file we used, let us just try it, you never know, nothing ventured, nothing gained. He said he had already wiped everything from his machine.

So I opened my own PC, found that last file I had saved, sent it back to him over WhatsApp, and we handed it in. The jury launched it on the target. Defender stayed quiet. The shell popped.

We lost it completely. I jumped straight into Yves' arms. We had already given up, and we only tried one last thing to see what would happen. It flagged, the shell came through, the jury walked the directory and found the flag. As the second team to solve it, we took **second place** in the round.

![The AV Bypass round ranking of the final](/assets/img/posts/esig-tech-arena-2026/event/finals-av-bypass.jpg){: w="1191" h="390" .shadow .rounded-10 }
_The final ranking for the AV Bypass round_

> Nothing ventured, nothing gained. We had closed the laptops and left the room. One last try, with a file saved on the wrong machine, is what put us on the board.
{: .prompt-tip }

## The OSINT Challenge

One of the challenges was pure OSINT, a trail to follow rather than a binary to break. The chain went like this:

1. Go to the ESIG TECH ARENA page on LinkedIn, open the first post, and read the last comment. It held a string encoded in Base64.
2. Decode the Base64. It gave the link to a site hosted on Netlify.
3. The site itself looked down. Instead of browsing it, fetch it with `wget`, which pulls down the site files directly.
4. Among those files was an image.
5. Run `steghide` on the image to extract what was hidden inside, and read the flag.

It is a good reminder that OSINT is not only about a profile picture. The clue can hop from a social network to a comment, to an encoding, to a dead site, to a file, to the bytes hidden inside it.

## The Podium

When the three rounds were tallied, the final podium was set.

| Rank | Team | Points |
|:---|:---|:---|
| 1st | Smile 0_0 | 4498 |
| 2nd | Cyber_Rangers | 4132 |
| **3rd** | **Chibrax2000** | **4052** |

![The final podium of the ESIG TECH ARENA 2026 CTF](/assets/img/posts/esig-tech-arena-2026/event/finals-podium.jpg){: w="1222" h="356" .shadow .rounded-10 }
_The final podium: Smile 0_0, Cyber_Rangers and Chibrax2000_

We finished third, eighty points behind second and a few hundred behind first. Smile 0_0, the team that had been second to us at IPNET CYBER BATTLE, came out on top this time. On this scene, the order really does keep changing.

We did not defend the title. But we walked away having done two things for the first time, in a final, with the clock running: reading Go and bypassing an antivirus. Given where I was, a first-year student a few months into security, I will take that.

## The Challenge Write-ups

I wrote up the challenges from this event in detail, in both English and French. The whole team is credited, each challenge crediting the teammate who solved it:

- [Web warm-up](/posts/esig-web-warmup/): robots.txt is not an access control.
- [pwn-bof (ret2win)](/posts/esig-pwn-bof/): a no-canary, no-PIE buffer overflow straight into a win function.
- [web-idor](/posts/esig-web-idor/): invoice enumeration with no ownership check.
- [web-jwt](/posts/esig-web-jwt/): cracking a weak HS256 secret with hashcat, then forging an admin token.
- [web-sqli](/posts/esig-web-sqli/): a classic authentication bypass with a SQL comment.
- [Transfers Desk](/posts/esig-transfers-desk/): IDOR plus a race condition on a dual-approval endpoint.
- [VaultDesk](/posts/esig-vaultdesk/): JWT trust confusion between microservices across the sub and uid claims.
- [P0n3y_P4r4mThi3f](/posts/esig-poney-paramthief/): a leaked .bak file exposing a hardcoded JSONP callback.
- [Crypto warm-up](/posts/esig-crypto-warmup/): nested Base64 is encoding, not encryption.
- [Crypto AES](/posts/esig-crypto-aes/): an AES key derived from the MD5 of a dictionary word, in ECB mode.
- [Crypto vivinaaaa](/posts/esig-crypto-vivinaaaa/): a Franklin-Reiter related-message attack on RSA with e=3.
- [Z3r0 for Str1pp&d](/posts/esig-zero-for-stripped/): a flag sitting in a stripped binary's strings.
- [Nested Dolls](/posts/esig-nested-dolls/): a bytecode VM hiding an XTEA check, reversed opcode by opcode.
- [All&filles](/posts/esig-all-filles/): a four-stage license checker solved by inverting a XOR-and-add equation.

## What I Take Away

- **When you have to do it, you do it.** Go and AV bypass both landed on me for the first time, in a final, under a clock. A winning mindset is what gets you to try anyway.
- **Never close the laptop too early.** We had given up on AV Bypass and left the room. One last try, five minutes before the end, is what scored.
- **Keep your own files.** The flag came through because the last payload was still saved on my PC, not on the machine we had wiped.
- **The order keeps changing.** The same top teams meet again and again. We won one; we came third in the next. That is the scene, and it is what makes it worth playing.

Thank you to Fendi, Dooom and Reset, and to ESIG TechSphere for the event. Thank you also to Smile 0_0 and Cyber_Rangers, who shared the podium with us. On this scene we are rivals one weekend and friends the next.

_Photos: the author and ESIG TechSphere_
