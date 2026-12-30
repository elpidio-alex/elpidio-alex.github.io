# Elpidio Alexis AMOUSSOU: Cybersecurity Blog

Source code of my personal blog, where I publish CTF write-ups, security projects and event recaps, in English and in French.

[![Build and Deploy](https://github.com/elpidio-alex/elpidio-alex.github.io/actions/workflows/pages-deploy.yml/badge.svg)](https://github.com/elpidio-alex/elpidio-alex.github.io/actions/workflows/pages-deploy.yml)

**Read it online:** [English](https://elpidio-alex.github.io/) | [Français](https://elpidio-alex.github.io/fr/)

## About me

I am a cybersecurity student at IPNet Institute of Technology in Lomé, Togo, and the captain of the CTF team **Chibrax2000**. I play as **5KY11D01**. My main interests are reverse engineering, steganography, cryptography and binary exploitation.

## What you will find

| Section | Content |
|:---|:---|
| [Write-ups](https://elpidio-alex.github.io/writeups/) | Detailed solutions to CTF challenges: web, crypto, forensics, reverse, pwn and steganography |
| [Selected projects](https://elpidio-alex.github.io/selected-projects/) | LockFile, SecureNav, TogoAI and others, told with their mistakes and limits |
| [Achievements](https://elpidio-alex.github.io/achievements/) | Competitions, certificates, training sessions and community work |
| [About](https://elpidio-alex.github.io/about/) | Background, skills and contact details |

## How it is built

- [Jekyll](https://jekyllrb.com/) with the [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) theme
- A custom plugin that builds the site in two languages in a single command
- Custom layouts that group write-ups by event
- GitHub Actions, which builds the site, checks every internal link and publishes it to GitHub Pages

```text
_posts/  _tabs/          English articles and pages
_fr/_posts/  _fr/_tabs/  French articles and pages, same file names
_data/                   Categories, certificates, home page projects
_plugins/bilingual.rb    Two-language build
_layouts/  _includes/    Theme overrides
assets/                  Images, documents and videos
```

## Run it locally

You need Ruby 3.4 and Bundler.

```bash
git clone https://github.com/elpidio-alex/elpidio-alex.github.io.git
cd elpidio-alex.github.io
bundle install
bundle exec jekyll serve
```

The site is then available at `http://127.0.0.1:4000`.

## Responsible use

The write-ups cover challenges from authorized competitions and training platforms. Use these techniques only on systems you own or are explicitly allowed to test.

## License

The site code is under the [MIT License](LICENSE), inherited from the Chirpy starter. Unless stated otherwise, the articles are under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Photos, certificates and logos belong to their respective owners.

## Contact

[LinkedIn](https://www.linkedin.com/in/elpidio-alexis-amoussou) | [GitHub](https://github.com/elpidio-alex) | [amoussouelpidioalexis@gmail.com](mailto:amoussouelpidioalexis@gmail.com)
