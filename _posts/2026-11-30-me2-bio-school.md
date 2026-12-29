---
title: "ME² BIO-SCHOOL: I Had an Idea, My Former Teacher Had Another"
description: "I wrote to my former biology teacher to pitch an app. Fifteen days later, I was finishing a different one: his. Here is how you build live, paid lessons for students who sometimes have very little network."
date: 2026-11-30 18:00:00 +0000
last_modified_at: 2026-12-29 21:00:00 +0000
categories: [Projects]
tags: [me2-bio-school, react, typescript, supabase, livekit, pwa]
image:
  path: /assets/img/posts/me2-bio-school/cover.png
  alt: "Moniteur Emerite Eli's logo and two screens of the ME² BIO-SCHOOL platform"
---

This is not at all the app I set out to build.

I had an idea: gather middle and high school textbooks and past exam papers as PDFs, free to download from a phone. Before writing any code, I wanted an honest opinion from someone who spends all day with students. So I wrote to my former biology teacher, **Moniteur Emerite Eli**.

He liked the idea. Then, as we talked, he asked me a question: would it be possible to make an app for teaching live video lessons, with paid access?

I said yes. And I asked him whether he wanted it for himself.

That was on 15 November 2026. On the 28th, his platform was online.

> This article is dated 30 November 2026, the day the first version was finished. It was updated on 29 December 2026 with the latest improvements. It is published with Moniteur Emerite Eli's agreement.
{: .prompt-info }

## At a Glance

| Item | Details |
|:---|:---|
| **Project** | ME² BIO-SCHOOL |
| **For** | Moniteur Emerite Eli, a biology teacher in Togo |
| **Goal** | Teach live biology lessons to students in Première and Terminale (the last two years of high school), wherever they are |
| **Form** | Installable web app, on Android and iPhone |
| **Site** | React, TypeScript, Vite, Tailwind CSS |
| **Data and video** | Supabase and LiveKit |
| **Built by** | AMOUSSOU Elpidio Alexis, with the assistance of the Claude AI |
| **Address** | [me-bio-school.pages.dev](https://me-bio-school.pages.dev) (in French) |
{: .wrap-table }

## What Had to Be Built

The model was clear: a TikTok live, but in a space of his own, reserved for those who have paid. Translated into technical needs, it looks like this:

| The need | What it requires |
|:---|:---|
| A student in a village must be able to follow | Little data, a mode without video, well-handled dropouts |
| Android or iPhone, no difference | One web app rather than two separate apps |
| Those who have not paid do not get in | A check on the server, not just on the screen |
| Access ends on its own | An end date for each student |
| The teacher runs everything himself | A management area that works on a phone |
| Start without a big budget | Open-source or free tools at first |
{: .wrap-table }

None of these lines is extraordinary. Adding them up is: **live video, paid, over a poor connection.**

## A Link Instead of an App Store

The first decision was to skip the Play Store and the App Store.

ME² BIO-SCHOOL is an **installable web app** (a PWA). The student receives a link, opens it, and can add it to their home screen. It has its own icon, opens full screen, and there is nothing to download from a store. A single codebase serves every phone.

![Three screens: the home page, registration and login](/assets/img/posts/me2-bio-school/accueil-inscription.png){: w="1310" h="870" .shadow .rounded-10 }
_Home, registration and login_

The identifier is the **phone number**, with a password. No email address: many students do not use one, and one more step at registration is already one student lost.

## The Big Picture

![Overview: the phones, the web app, the data and the video](/assets/img/posts/me2-bio-school/architecture-en.svg){: .shadow .rounded-10 }
_A deliberately simplified view: the platform is in operation_

The work is split in three: a lightweight web app, a database that stores accounts and lessons, and a video service.

The teacher's phone sends its picture only once, and the video service relays it to every student. This is essential: if the teacher had to send his video to thirty students himself, his mobile connection would collapse within seconds.

## Holding Up on a Weak Connection

This was the central requirement, so it guided almost every choice.

**Load little.** Opening the app takes about 160 KB of compressed code, less than an ordinary photo. The video module, almost as heavy on its own, is only downloaded when joining a lesson. A student who just comes to read a worksheet never pays for it.

**Offer a choice.** Before joining a live lesson, students pick their quality. **Audio-only** mode cuts the picture completely:

| Mode | Data per hour, estimated |
|:---|---:|
| **Low-data video** | about 100 MB |
| **Audio only** | about 25 MB |

**Adapt along the way.** When the connection gets bad during a lesson, the app itself suggests switching to audio only. You lose the board, you keep the explanation.

**Do not punish a dropout.** If the network fails for a moment, the student is not logged out and returns to the lesson automatically. If the teacher is the one who drops, the room stays open and waits for him.

![Three student screens: home with a live lesson, quality selection, subscription](/assets/img/posts/me2-bio-school/espace-eleve.png){: w="1310" h="870" .shadow .rounded-10 }
_Student side: the current lesson, the quality choice and the subscription (fictional data)_

## Paying by Phone

In Togo, people pay with **Mixx by Yas** or **Moov Money**. A bank card would have been useful to almost nobody.

The process is deliberately simple:

1. The student picks a plan and sends the money from their phone.
2. They declare their payment in the app.
3. The teacher checks that he has received the money, then approves.
4. Access opens at once, for the duration paid. Any remaining days are kept.

On the end date, access closes by itself. Nobody has to keep a list or chase students from a notebook.

![Two teacher screens: the student list and the live preparation](/assets/img/posts/me2-bio-school/espace-moniteur.png){: w="876" h="870" .shadow .rounded-10 }
_Teacher side: students and live preparation (fictional data)_

Approval is manual, and that is a choice. Automatic payment requires a merchant account and paperwork. To start quickly, a human check is enough.

## The Real Lock Is Not on the Screen

Here is the most common mistake in this kind of app: hiding the "Join" button from those who have not paid, and believing it is protected.

A hidden button stops nobody. The app runs on the student's phone, so it is in their hands. The real check has to happen elsewhere, where the user has no control: **on the server.** The screen can be wrong, the answer is still no.

For video, the principle is that of an entry ticket, in one name, issued at the door:

![The ticket principle: the student asks to join, the server checks their access, then issues or refuses a ticket](/assets/img/posts/me2-bio-school/billet-en.svg){: .shadow .rounded-10 }
_No link to pass around: everyone goes through the check_

And what about an account lent to the whole class? **One phone at a time.**

I am stopping there on purpose. The platform is built for real students and real payments: the details of its protections do not belong in an article.

## The Bug No Computer Would Show

Code that passes its tests has not met reality yet.

During a live lesson on a real phone, it was impossible to get back to the top of the screen. The questions area took up almost the full height and kept finger gestures to itself. On a computer, with a mouse, this bug does not exist. That is the whole point of testing on the device people actually hold.

In late December, I also reviewed the security of the whole platform and strengthened what needed it. An app that takes payments is never "finished".

## The Limits

- **You cannot stop someone from filming a screen** with another phone. No platform can.
- **Video has a cost.** A website can live for free for a long time; a live stream has to go through a server that works for every viewer. The more students there are, the more resources it will take.

## What I Take Away

- **Asking for an opinion can change the project.** I was looking for criticism of my idea. I found a real need, from someone who knew exactly what it would be used for.
- **A client does not speak in features.** He talks about the student in a village and the one who has not paid. Translating that is already half the work.
- **Constraints make you better.** Without the weak-connection requirement, the app would have been heavier, for everyone.
- **Simple today beats perfect later.** Manual approval now is worth more than automatic payment in six months.
- **Security belongs where the user has no control.** On the server, never only on the screen.

My original idea, the free textbooks and past papers, is still waiting its turn.

## See the Platform

| To | Address |
|:---|:---|
| **Discover it or sign up** | [me-bio-school.pages.dev](https://me-bio-school.pages.dev) (in French) |

The code is not public, since the platform belongs to a real business.

## Thanks

Thanks to **Moniteur Emerite Eli**, first for his lessons, then for his trust. When you study biology in high school, you rarely imagine that one day you will build your teacher's classroom.
