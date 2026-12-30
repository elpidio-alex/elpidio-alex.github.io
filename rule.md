# Project Guidelines and Rules

This document outlines mandatory rules and stylistic conventions for this project (www.elpidio.site). Any AI assistant working on this repository must read, prioritize, and strictly follow these rules for every task and interaction.

---

## 1. Language Rules

* The site is bilingual. Every post and page exists in English (`_posts/`, `_tabs/`) and in French (`_fr/_posts/`, `_fr/_tabs/`), under the same file name.
* Any change to one version must be made in the other version in the same commit.
* Both versions are written by hand: natural, fluent text in each language, never raw machine translation. French text uses full accents.
* Technical documentation, code comments, and commit messages must be written strictly in English.
* When the user provides drafts, notes, or challenge walk-throughs in French (or any other language), polish it for the French version and translate it into fluent, professional, high-level technical English for the English version.
* Conversational replies to the user can match the language used by the user, but all repository files outside the French version of the site must remain in English.

---

## 2. Strict Character and Symbol Restrictions

* **NO EMOJIS:** Never use emojis anywhere. This applies to markdown content, code comments, commit messages, file names, and conversation responses.
* **NO LONG DASHES:** Never use em-dashes (Unicode U+2014) or en-dashes (Unicode U+2013). Always use standard ASCII hyphens (`-`) or colons (`:`).

---

## 3. Formatting and Readability Standards

* **No Cluttered or Raw LaTeX:** Avoid dense, unrendered LaTeX equations in text blocks that make reading unpleasant.
* **Structured Tables:** Present parameters, conversions, frequencies, and tokens inside clean Markdown tables.
* **Code and Formula Blocks:** Present formulas, state transitions, and exploit logic inside dedicated monospace code blocks (`text`, `python`, `bash`).
* **Step-by-Step Hierarchy:** Break down technical solutions into clear, logical subsections:
  1. Parameters and Signal Structure
  2. Mathematical or Algorithmic Properties
  3. Extraction and Calculations
  4. Final Solution Vector and Flag

---

## 4. CTF Writeups Architecture

* **Post Location:** Store writeup posts in `_posts/`, and their French version in `_fr/_posts/`, with the filename convention `YYYY-MM-DD-event-challenge-name.md`.
* **Front Matter Categories:** Always set categories as `[Writeups, <Event name and year>]` for CTF writeups (example: `[Writeups, CSSCTF 2026]`), and add the event name as a tag (example: `cssctf`).
* **Metadata Table:** Include a structured summary table at the beginning of each writeup (Event, Category, Difficulty, Points, Solves, Connection, Solved By).
* **Author Handle:** Challenge solutions are solved by **5KY11D01** (Elpidio Alexis).
* **Screenshots and Media:** Store all images in `assets/img/posts/<event_name>/` and reference them with responsive classes `{: .shadow .rounded-10 }`.
* **Dynamic Indexing:** Ensure posts are properly listed on the Home page, Categories tab, and the dedicated `_tabs/writeups.md` page.

---

## 5. Git and Deployment Workflow

* **Target Repository:** `https://github.com/elpidio-alex/elpidio-alex.github.io.git`
* **Default Branch:** `main`
* **Commit Practice:** Every completed task or modification must be committed with a descriptive conventional commit message and pushed to `origin/main`.
* **Commit Style:** No emojis and no long dashes in commit messages.
