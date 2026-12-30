---
title: "PyKids at PyCon Togo 2026: Teaching Scratch, Learned at Midnight"
description: "I led the PyKids workshop for children at PyCon Togo 2026. I knew Python. I had never opened Scratch in my life."
date: 2026-08-28 20:00:00 +0000
categories: [Achievements, Community]
tags: [pykids, pycon-togo, oozons, teaching, scratch, python, community, togo]
pin: true
pin_order: 2
image:
  path: /assets/img/posts/pykids-pycon-togo-2026/cover.jpg
  alt: "Leading the PyKids workshop in front of the children at PyCon Togo 2026"
---

At midnight the day before, I did not know what Scratch was.

The next morning, I had to teach it to a room full of children, at PyCon Togo 2026.

## At a Glance

| Item | Details |
|:---|:---|
| **Event** | PyKids, the children's workshop of PyCon Togo 2026 |
| **Organizers** | Python Togo, in partnership with the Oozons community |
| **Venue** | UniPod, Lomé, Togo |
| **Date** | Friday 28 August 2026 |
| **Planned length** | 3 hours |
| **Audience** | Between 15 and 20 children and teenagers, from the last year of primary school up |
| **Program** | Scratch, then Python |
| **Oozons team** | Loukouman KERIM, Teddy ASSIH and me |
| **My role** | Lead trainer |
{: .wrap-table }

## The Invitation

PyCon Togo is the conference of Togo's Python community. In 2026, it opened with a day of workshops, one of them just for the youngest: **PyKids**. To run it, Python Togo invited the Oozons community.

I had just come out of two weeks of [training at Lycée Avédji](/posts/oozons-avedji-2026/) with Oozons. I was asked to lead the workshop.

![PyKids poster in French: free introduction to programming, Scratch, Python, Django and AI](/assets/img/posts/pykids-pycon-togo-2026/poster.jpg){: w="1000" h="1000" .shadow .rounded-10 .w-75 }
_The workshop poster. Django and AI were announced, but we focused on Scratch and Python_

## Midnight, and an Unknown Tool

Python did not worry me: I had been immersed in it for months, with [five applications](/posts/python-sprint/) finished at the start of the month.

Scratch was another story. I had never used it. Never. I did not even know what it was about.

> Scratch is a visual programming language designed for children. You do not type code: you snap colored blocks together, like a puzzle, to make characters move and talk.
{: .prompt-info }

So at midnight, the day before, I got to work. I found a YouTube video almost three hours long and watched it at 2.5x speed. I tried a few small things. I decided what I would do with the children. Then I generated the slides with Claude, and off we went.

## The First Bug of the Day: An HDMI Cable

When we arrived, we had the laptops, the slides and the children. Only one thing was missing: an HDMI cable for the projector.

We had to find one. We did, and the workshop could begin.

![Speaking in front of the projection screen, facing the seated children](/assets/img/posts/pykids-pycon-togo-2026/opening.jpg){: w="1400" h="933" .shadow .rounded-10 }
_Here we go_

## Scratch: The Cat and the Bat

Our project was a small game where you move a cat, which has to go and talk to a bat. And their conversation had to make sense.

Put like that, it sounds simple. But try it: if both characters speak at once, nobody understands anything. While one is talking, the other has to stay quiet. And it has to stay quiet for exactly as long as the first one needs to finish its sentence.

Here is the idea, with a sample dialogue:

| Time | The cat | The bat |
|:---|:---|:---|
| 0 to 2 s | says "Hello!" for 2 seconds | waits 2 seconds |
| 2 to 5 s | waits 3 seconds | says "Hello, who are you?" for 3 seconds |
| 5 to 7 s | says "I am a cat!" for 2 seconds | waits 2 seconds |
{: .wrap-table }

I did not give them the solution. I led them to it: how long does the cat speak? And what is the bat doing in the meantime?

![Leaning over the participants to follow their work](/assets/img/posts/pykids-pycon-togo-2026/helping.jpg){: w="1400" h="933" .shadow .rounded-10 }
_From table to table, while everyone works it out_

That was where I wanted to take them: **everything depends on the person who writes the program.** The computer guesses nothing. Everyone has their own algorithm, everyone thinks in their own way, and two different programs can both be right. The developer controls everything, so you may as well aim for the cleanest result you can.

## What About Python?

Then we moved on to Python. The ideas are the same, only the writing changes:

![Slide in French comparing Scratch and Python: moving, speaking, storing a value](/assets/img/posts/pykids-pycon-togo-2026/slide-scratch-python.webp){: w="1400" h="788" .shadow .rounded-10 }
_The slide that bridges the two languages, in French_

```python
print("Bonjour, PyCon Togo !")
```

In Scratch, the cat says hello in a speech bubble. In Python, it is the console. In both cases, the child is the one who gave the order.

<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:1rem;margin:1rem 0 .5rem;">
  <img src="/assets/img/posts/pykids-pycon-togo-2026/explaining.jpg" alt="Explaining, standing in front of the screen" loading="lazy" style="width:100%;aspect-ratio:4/5;object-fit:cover;border-radius:10px;box-shadow:0 2px 8px rgba(0,0,0,.18);">
  <img src="/assets/img/posts/pykids-pycon-togo-2026/support.jpg" alt="Trainers helping participants on their laptops" loading="lazy" style="width:100%;aspect-ratio:4/5;object-fit:cover;border-radius:10px;box-shadow:0 2px 8px rgba(0,0,0,.18);">
  <img src="/assets/img/posts/pykids-pycon-togo-2026/room.jpg" alt="The room during the workshop, with several mentors between the tables" loading="lazy" style="width:100%;aspect-ratio:4/5;object-fit:cover;border-radius:10px;box-shadow:0 2px 8px rgba(0,0,0,.18);">
</div>
<p style="text-align:center;font-size:.8rem;opacity:.75;">Explaining, helping, moving around: a workshop morning</p>

## "Is There Money in Computing?"

A child asked me that. Straight to the point.

I was a first-year student. I was not going to recite a salary scale. But I said yes, and I talked about my own field, cybersecurity: as I see it, it is not about to disappear. With AI, new vulnerabilities are published every day, and there will always be a need for people to find and fix them.

## What I Take Away

What struck me most was who was sitting in that room. Middle school students. A girl who had just earned her primary school certificate. Pupils in their last year of primary school, learning to program.

I wrote my first lines of HTML in October 2025, when I got to university. Before that, I did not have a computer. They are starting at nine, ten or eleven.

- **Knowing is not enough, you have to know how to explain.** I learned as much as the children that day, maybe more.
- **You can teach what you have just learned.** I had discovered Scratch's pitfalls a few hours earlier. I knew exactly where they would get stuck.
- **Always keep an HDMI cable in your bag.**

Thank you to Loukouman and Teddy, without whom the workshop would not have worked. Thank you to the Oozons community for their trust, to Python Togo for the organization, and to every child for their questions.

My PyCon Togo 2026 certificate is in the gallery on the [Achievements](/achievements/) page.

[See the LinkedIn post, in French](https://www.linkedin.com/posts/elpidio-alexis-amoussou_pycontogo2026-pycontogo2026-pycontogo2026-activity-7500115225531265024-FV2v)
