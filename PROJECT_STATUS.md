# Project status

Internal progress and handoff notes for this blog. Not published (listed in `_config.yml` `exclude`).
Keep it in English, like the other internal docs. Update it whenever the site's state changes.

Last updated: 2026-12-29.

## What this is

Personal cybersecurity blog of AMOUSSOU Elpidio Alexis (handle `5KY11D01`), built with Jekyll + the
jekyll-theme-chirpy gem. Bilingual: English at the root, French under `/fr/`. Repository is public
(made public by the user for GitHub Pages). See "Hosting and branches" for the deployment state.

The rules that govern all work are in `rule.md` and `CLAUDE.md` (read both first):
- All conversation with the user is in French; repo files outside the French site are in English.
- No emojis and no em/en dashes anywhere (content, commits, file names, chat).
- Every content change is made in both languages, each hand-written, never raw machine translation.
- Commit messages are conventional, English, pushed to `origin/main`.

## How to run and check locally

```bash
bundle exec jekyll serve --livereload --host 127.0.0.1 --port 4000   # local site (restart after _config.yml changes)
bash tools/test.sh                                                    # production build + html-proofer (full check, same as CI)
```

On Windows, html-proofer needs a `libcurl.dll` on the DLL search path (local setup issue, not a content error).

## Current content

Published posts (English in `_posts/`, French in `_fr/_posts/`, same file names):

- `2026-08-23-ipnet-cyber-battle-2026` : main event article, "From Outsiders to Champions".
  Categories `[Achievements, Academic, CTF Competitions]`. Shown on the home feed. Links to the four
  write-ups below.
- `2026-08-29-ipnet-cyber-battle-ekpe-connect` (Web), `-trust-the-process` (Misc), `-suivi-colis` (Pwn),
  `-le-defi-des-evala` (Reverse) : the four IPNET CYBER BATTLE 2026 challenge write-ups.
  Categories `[Writeups, IPNET CYBER BATTLE 2026]`, tag `ipnet-cyber-battle`, `hidden: true`.
- Nine CSSCTF 2026 write-ups, all `2026-10-22-cssctf-*`, categories `[Writeups, CSSCTF 2026]`, tag
  `cssctf`, `hidden: true`: `the-false-timeline` (Forensics), `chimera-vault` (Cryptography),
  `echoes-of-the-relay` (Forensics), `ghost-frequency` (Forensics), `severed-symmetry` (Cryptography),
  `silicon-snare` (Reverse), `maintenance-log` (Pwn), `flappy-board` (Reverse), `prince-walk` (Reverse).
  `maintenance-log` and `prince-walk` are published without their flag (not kept), as the user chose.
  Generated from the user's French drafts (`Sidney CSS CTF.zip`): hand-written FR, professional-English EN,
  emojis, long dashes and personal paths removed.
- `2026-10-13-cssctf-2026` : CSSCTF event article (training for Togo's national CTF, 82nd of 799 on
  CTFtime). Categories `[Achievements, CTF Competitions]`, on the home feed. Its tag is `css-ctf`, not
  `cssctf`, so that it is not listed among the write-ups.
- Six HackTheWeb CTF 2026 write-ups, all `2026-12-10-hacktheweb-*`, categories `[Writeups, HackTheWeb CTF 2026]`,
  tag `hacktheweb`, `hidden: true`: `helper` (IDOR), `boxed` (SQLi), `mapped` (GraphQL), `baketake` (SSTI),
  `gurgamer` (command injection), `furfable` (IDOR). Web-only CTF by Peshawar Pentesters on the WebVerse Labs
  platform; author handle for this event is `0xR3v3ng3r` (the user's choice), flags kept. The user solved 15+
  of 30 challenges; only these 6 were written up. No exact rank: the organizers published only the Top 25,
  which does not include the user's handle.
- `2026-12-05-hacktheweb-2026` : HackTheWeb event article. Categories `[Achievements, CTF Competitions]`, on
  the home feed. Its tag is `hack-the-web`, not `hacktheweb`, so it is not listed among the write-ups. Cover
  image reuses the certificate `assets/img/certifications/hacktheweb-ctf-2026.jpg`. Mentions the follow-up
  Hack The Holidays CTF 2026 (26 December 2026).
- **IPNET Cyberclub** : 16 write-ups from the IPNET cybersecurity club's training sessions (not a competition),
  tag `ipnet-cyberclub`, category `[Writeups, IPNET Cyberclub]`, author handle `5KY11D01`, flags kept. Mostly
  steganography (A Mail To You, reverse, Gnongou, Find Me, hidden hidden hideden, simple_stegano_practice,
  agb3tikor, Intelligent dois-tu, Nutata, Au moins ca, Mysterious symbols, Dr Zeno, l00K_AT_m3, Iloveuforever,
  Steg2grow) plus one stegano+forensics case (LOST USB, flag prefix `NCTF`). Each has its screenshots. Listed
  in a dedicated section of the Writeups tab (badge `CLUB`) and declared in both category data files. There is
  no event article and no Achievements table entry, since it is club training, not a competition.

- **Hack The Holidays CTF 2026** : 14 write-ups, all `2026-12-28-hack-the-holidays-*`, categories
  `[Writeups, Hack The Holidays CTF 2026]`, tag `hacktheholidays`, `hidden: true`, author handle `0xR3v3ng3r`
  (same handle and platform as HackTheWeb), flags kept. The holiday follow-up to HackTheWeb, same organizer
  (Peshawar Pentesters) on WebVerse Labs; all challenges are web. Generated from the user's own polished French
  write-ups (`Write-up Hack The Holiday's CTF 2026.zip`, one folder per challenge with writeup.md, writeup.pdf,
  exploit.py and figures): hand-written FR, professional-English EN, with per-challenge figures. Challenges and
  difficulty: scribe (Hard, SSTI Handlebars plus privesc), tangent (Hard, stored XSS), rosterly (Hard, Java
  deserialization), clearclaim (Hard, XXE via XInclude), rostrum (Hard, stored XSS plus CSP/OOB), castiron
  (Medium, GraphQL IDOR), expensed (Medium, HTML injection to LFI in wkhtmltopdf), opened (Medium, Ruby open()
  RCE), topout (Medium, IDOR plus Cloudflare email decode), mealrun (Medium, NoSQL injection), relationwho
  (Easy, PHP type juggling), doublefigure (Easy, broken access control), menace-comics (Easy, SQLi numeric
  oracle), tockerry (Easy, SSI injection). Each post embeds its full `exploit.py` in a code block wrapped in Liquid raw tags; Scribe's also contains literal Handlebars braces, hence the raw
  tags. The Writeups-tab section header links to the event article below.
- `2026-12-26-hack-the-holidays-2026` : Hack The Holidays event article (solo, 47th of 1071, 3125 points, 14 solves).
  Categories `[Achievements, CTF Competitions]`, on the home feed. Its tag is `hack-the-holidays`, not
  `hacktheholidays`, so it is not listed among the write-ups. Cover image reuses the certificate
  `assets/img/certifications/hack-the-holidays-ctf-2026.jpg`; listed in the Achievements table and gallery.

- **NCTF 2026** : 31 write-ups from the NCTF 2026 (Togo National CTF), all `2026-11-30-nctf-*`, categories
  `[Writeups, NCTF 2026]`, tag `nctf`, `hidden: true`, author handle `5KY11D01`. Both solved and unsolved
  challenges, by the user's choice. Flags kept where captured; unsolved ones carry a `Status` row (English)
  / `Statut` (French) and a `*Challenge by ...*` footer instead of `*... solved by ...*`. Domains tagged per
  post (web, crypto, cloud, pwn, forensics, active-directory); crypto posts carry `math: true`. Solved: bibliotech,
  be-git-exposed, sokode, agbodrafo, aneho, kpata, atike, forensics-breach, enye, olink, yeye, koutammakou,
  queue-prefix, proformat, togoville, boazak-pagne, nexora, shallow-fords, curfew, ghostflag, bridged-deser,
  cms-smuggle, cine-noctambule, boazak-agbale, identity-prefix, lockstep. Unsolved (Status row): mq-0xdefault,
  boot2root-webapp, dodo, adzogbo, good-luck. Source had no images (text/code only). Post dates are November 2026
  placeholders the user can adjust. NCTF is a real national competition; no Achievements table entry was added
  (the user has not asked for one).

- **TCC Hack & Defend 2026** : event recap only, `2026-07-04-tcc-hack-defend-2026.md` (EN + FR), published 2026-12-29 and dated
  from the final. No write-ups, by the user's choice (nothing was kept to write them). Chibrax2000 with four players (Dooom as
  captain, Fendi, Clinton, 5KY11D01) finished 3rd behind Cyber_Rangers and LOLZ. Clinton is not Reset. 5KY11D01 became captain
  after this event. The final lasted 4 hours, at UniPod. The certificate says "Chibrax200": the team is Chibrax2000. Images in
  `assets/img/posts/tcc-hack-defend-2026/`; the badge QR code is blurred, and challenge screenshots that show server addresses are
  not published. The certificate is in the Achievements gallery, and the Cyber Battle recap links back to this article.

- **IPNet scholarship** : academic article `2025-10-15-ipnet-scholarship.md` (EN + FR), dated 15 October 2025 at the user's request
  and marked as written in December 2026. EPL exam (21st of 35), IPNet exam (6th of 113), 50% scholarship, choice of
  cybersecurity. Tuition amounts are left out on purpose, by the user's choice: never add them. In the results image the other
  candidates' names are blurred and the amounts column is cropped out. The full PDF must never be published.

- **Community & Leadership section** : the theme's sample bullets were false and are gone. It now holds a "Commitments" table taken
  from the user's LinkedIn volunteering section (30 December 2026) and the "Training Given" table.

- **Oozons trainings** : two community articles (EN + FR), category `[Achievements, Community]` / `[Réalisations, Communauté]`:
  `2026-08-10-oozons-avedji-2026.md` (Lycée Avédji, week one with teachers, week two with students, dated
  10 August at the user's request, with a note about the 15 August ceremony) and `2026-08-28-pykids-pycon-togo-2026.md` (PyKids workshop at PyCon Togo). Both are in the "Community & Leadership"
  table of the Achievements pages. By the user's choice faces are shown but every participant's name is blurred; phone numbers
  are cropped out of the posters. Images in `assets/img/posts/oozons-avedji-2026/` and `assets/img/posts/pykids-pycon-togo-2026/`.

- **IAEC Olympiads 2026** : academic article `2026-09-12-iaec-olympiades-2026.md` (EN + FR), dated from the event, category
  `[Achievements, Academic]` / `[Réalisations, Académique]`. 1st in dictation, 2nd in physics, 3rd in mathematics, 225,000 CFA
  francs. Not a CTF: it has its own "Academic Contests" table on the Achievements pages, plus one entry in the certificate gallery.
  Images in `assets/img/posts/iaec-olympiades-2026/`; the other winners' names and the organizer's phone number are blurred or
  cropped out. The WhatsApp group export was used only for facts: never publish it.

- **ESIG Tech Arena CTF 2026** : **14 write-ups published 2026-12-29** (dated 2026-10-02), bilingual, tag `esig-tech-arena`,
  category `[Writeups, ESIG Tech Arena CTF 2026]`, `hidden: true`, with 81 screenshots in
  `assets/img/posts/esig-tech-arena-2026/<slug>/`. By the user's choice the section covers the whole team Chibrax2000, each
  author credited on the "Solved By" line: 5KY11D01 (8), Dooom (4: pwn-bof, web-idor, web-jwt, web-sqli), Fendi (2: Transfers
  Desk, VaultDesk). The VaultDesk `client_secret` and refresh-token JWTs are redacted in the text. Decorative emojis, long
  dashes and the "Yonde" sign-offs from the source were cleaned out per the project rules.
  The **event recap article** `2026-09-26-esig-tech-arena-2026.md` (EN + FR) is published too: EN category
  `[Achievements, CTF Competitions]`, FR `[Réalisations, Compétitions CTF]` (no Academic/Académique, like the CSSCTF recap;
  only the IPNET recap, the IAEC Olympiads and the IPNet scholarship article sit under Academic). Not hidden (it shows on the home feed, like the IPNET Cyber Battle recap).
  Chibrax2000 (four players this time, with Reset as the fourth) finished 3rd in the final behind Smile 0_0 (ex n0_m3Rcy) and
  Cyber_Rangers. Event images are in `assets/img/posts/esig-tech-arena-2026/event/`. The WhatsApp group export was used only
  for facts; no private messages or phone numbers were quoted.

Write-up images live in `assets/img/posts/<event>/` (`ipnet-cyber-battle-2026/`, `cssctf/`,
`ipnet-cyberclub/<challenge>/`, `nctf/`, `hacktheweb/`, `hack-the-holidays-2026/<slug>/`). The Hack The
Holidays CTF 2026 write-ups have per-challenge figures in `assets/img/posts/hack-the-holidays-2026/<slug>/`.
The NCTF 2026, CSSCTF 2026 and HackTheWeb CTF 2026 challenge write-ups that previously had no images now carry
two generated SVG mock-ups each (same window-chrome style as Hack The Holidays, reused across EN and FR): an
`<slug>-01-brief.svg` overview card and an `<slug>-02-run.svg` exploit-run terminal, under `assets/img/posts/nctf/`,
`assets/img/posts/cssctf/` and `assets/img/posts/hacktheweb/`. The two CSSCTF write-ups that already had real
screenshots (Chimera Vault, The False Timeline) were left unchanged. Terminal figures only quote commands, code and
output that appear in the write-ups; never add invented output lines to them.

## Site configuration decisions already made

- **Bilingual build:** `_plugins/bilingual.rb` builds English then French (`_config.fr.yml`,
  `_fr/_posts`, `_fr/_tabs`). Language switch in the top bar (`_includes/lang-switch.html`,
  `_includes/topbar.html`, `_includes/metadata-hook.html`). French categories in `_data/categories_fr.yml`,
  French labels in `_data/locales/fr-FR.yml`.
- **Sidebar:** the Writeups tab is hidden from the sidebar (`_includes/sidebar.html` skips `/writeups/`),
  but the page stays reachable by URL and from the Achievements pages. Final decision of the user
  (2026-12-25): keep the page, out of the menu. Sidebar shows: Home, Categories,
  Tags, Archives, Achievements, Selected Projects, About.
- **Write-ups by event:** the Writeups category page lists one folder per event, and each folder lists its
  write-ups (`_layouts/category.html`, second category of each write-up).
- **About page:** rewritten 30 December 2026 from the user's answers, modelled on a layout they chose. The portrait
  is `assets/img/about-portrait.jpg`, sent by the user.
- **Mentions of AI assistance:** removed from the posts on 30 December 2026 at the user's request; only the Cyber Battle
  anecdote remains. Do not add new ones.
- **Home page:** three projects on top (LockFile, SecureNav, TogoAI), then the posts. Pinned posts, by the user's choice:
  Cyber Battle, then PyKids, then Hack The Holidays.
- **Home feed:** posts with `hidden: true` do not appear on the home page. All write-ups carry
  `hidden: true`, so the home shows only the main posts. They still appear on
  the Writeups page and under their categories. Archives shows one line per event, which opens its folder
  (`_layouts/archives.html`, user's request of 2026-12-28).
- **Writeups page:** `_tabs/writeups.md` (and French) lists write-ups by filter. Sections: Hack The Holidays (tag `hacktheholidays`, badge `HTH`), HackTheWeb
  (tag `hacktheweb`), NCTF 2026 (tag `nctf`, badge `NCTF`), IPNET Cyberclub (tag `ipnet-cyberclub`), CSSCTF
  (tag `cssctf`), ESIG Tech Arena (tag `esig-tech-arena`, badge `ESIG`), IPNET CYBER BATTLE 2026 (tag `ipnet-cyber-battle`), then all write-ups.
- **Categories page order:** the order of `_data/categories.yml` and `_data/categories_fr.yml`, identical in both languages
  (Achievements, Projects, Writeups), by the user's choice. No Certifications category for now.
- **Certifications:** no posts, by the user's choice. They are a gallery on the Achievements pages, built by
  `_includes/certifications.html` from `_data/certifications.yml`, with images in
  `assets/img/certifications/`. To add one, drop the image there and add an entry to the data file.
- **Favicon:** the user's photo, cropped from `assets/img/avatar.jpg`, in `assets/img/favicons/` (same file
  names as the theme's, which they override).
- **IPNET write-ups:** the four published ones are final. Kamina Radio (crypto) is dropped: the user has no
  solution for it and the competition platform is closed.
- **Offline reading:** `assets/js/dist/sw.min.js` overrides the theme's service worker, which served old copies of
  the home and category pages after an update. Ours asks the network first and uses the saved copy only without a
  connection. Main pages are saved on the first visit, articles once they have been opened. On `deploy`, the
  workflow adds the base path to the script's address.
- **Author / footer:** `social.name` in `_config.yml` is "AMOUSSOU Elpidio Alexis" (footer owner and
  default post author).

## Hosting and branches

- **`deploy`** : temporary preview on GitHub Pages without a custom domain, at
  `https://elpidio-alex.github.io/www.elpidio.site/`. It differs from `main` only by its hosting setup: no
  `CNAME`, `url` set to `https://elpidio-alex.github.io`, `.claude/` in `.gitignore`, and a workflow that also
  runs on `deploy` and prefixes root-absolute links with the base path after the build (pages, search index, search
  results and web app manifest; the last three since 2026-12-29). That step exists only on `deploy`.
- **`main`** : kept ready for the custom domain (`CNAME` and `url` for `www.elpidio.site`). Its workflow fails at
  html-proofer until the domain is declared in Settings > Pages, because links lack the base path.
- **Content changes** go to `main` first, then are cherry-picked onto `deploy`. Never merge `deploy` into `main`.
- **Once the domain is paid** (planned by 2026-12-31): declare `www.elpidio.site` in Settings > Pages, and add a
  DNS CNAME record from `www` to `elpidio-alex.github.io`.

## Pending work (waiting on content from the user)

The following are not done yet. The site currently shows sample or placeholder content for some of them.

- **Selected Projects** : the sample entries are gone. SecureNav is the first real one (article `2026-07-31-securenav.md`,
  dated from the end of the project at the user's request, `last_modified_at` 2026-12-28; figures in
  `assets/img/posts/securenav/`, PDF downloads in `assets/docs/securenav/`). LockFile is the second one
  (article `2026-08-15-lockfile.md`, dated 15 August 2026 at the user's request; figures in `assets/img/posts/lockfile/`,
  corrected PDFs in `assets/docs/lockfile/`, 720p video in `assets/video/lockfile/`). Never publish the original LockFile
  deployment manual: its screenshots hold passwords. The `v1-` images are masked, flattened copies. TogoAI is the third one
  (article `2026-09-29-togoai.md`, dated 29 September 2026 at the user's request; figures in `assets/img/posts/togoai/`).
  Its server and web repositories are private: keep keys, the backend address and more code out of the article.
  The **Python sprint** is the fourth one: one article for five projects, at the user's request (`2026-08-01-python-sprint.md`,
  dated from FiberSim's final version; figures and the original announcement poster in `assets/img/posts/python-sprint/`), and one single group on the Selected
  Projects page. Covers CyberPyAudit, NetSentinel, CyberForge, CyberNetAudit and FiberSim (CSC 242, first year, supervisor
  M. SHABAN only, 18/20). Screenshots were taken on 2026-12-29 from the real applications with demonstration data.
  ME2 BIO-SCHOOL is the fifth one (article `2026-11-30-me2-bio-school.md`, date confirmed by the user; figures in
  `assets/img/posts/me2-bio-school/`), published with the client's agreement. The platform earns money and its repository is
  private: the article stays deliberately general. Never add internal architecture, access checks, past flaws, payment-check
  details, capacity, prices charged by the user, phone numbers or private messages.
- **Community / Achievements** : real community entries still to come.
- **Other CTFs** : more events and write-ups expected over time (each new event needs its own section in
  `writeups.md` and its French counterpart, filtered by an event tag).
- **Profiles** : the "Platforms & Archives" section of `writeups.md` (Hack The Box, TryHackMe, Root-Me profiles)
  was removed at the user's request (2026-12-28). Do not add it back.
- **Write-up dates** : chosen by the user on 2026-12-28, one date per event (Cyber Battle 29 August, CSSCTF
  22 October, NCTF 30 November, HackTheWeb 10 December, Hack The Holidays 28 December). The event articles keep
  their own dates.

## Git

Default branch `main` (plus `deploy`, see above), pushed to `origin/main` (`https://github.com/elpidio-alex/www.elpidio.site.git`).
`.claude/` is local only and intentionally never committed. `.claude/launch.json` is local only too.
