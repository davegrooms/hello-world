# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository purpose

This is a beginner-oriented "Hello World" repository derived from GitHub's intro tutorial. It is a static site published via **GitHub Pages**. There is no build system, package manager, test suite, or linter — the site is served directly from the files at the repo root.

## Architecture

The entire site is three files at the repo root:

- `index.html` — the only page. Contains an `<img id="octocat">` and a single `<p>` placeholder (`<p>Welcome to your first GitHub Pages website!</p>` on line 15) that the README's tutorial instructs users to replace with their own introduction. The HTML links `styles.css` via `<LINK ... rel="stylesheet">`.
- `styles.css` — global reset (`* { margin:0; padding:0; }`) plus rules targeting `#octocat` and `p`. Selectors are tightly coupled to the structure of `index.html`; renaming the `octocat` id or removing the `<p>` will break layout.
- `images/create-octocat.png` — referenced from `README.md`, not from `index.html`. The page's octocat image is an external URL on `octodex.github.com`, not a local file.

## Workflows

- **Preview locally:** open `index.html` directly in a browser, or run a static server from the repo root (e.g. `python3 -m http.server`).
- **Deploy:** GitHub Pages auto-publishes on push. Per the README, the site URL depends on the repo being renamed to `username.github.io`; under any other name, Pages serves it at `https://<username>.github.io/<repo>/`.
- **No tests, no linters, no CI** are configured. Don't invent commands for these — there is nothing to run.

## Conventions worth preserving

- The HTML comment on line 14 of `index.html` (`<!-- Change this code here by copy and pasting your template on line 15 -->`) is a tutorial instruction referenced by the README. Don't remove it unless the tutorial framing is being intentionally dropped.
- The README is tutorial content (commits, GitHub Pages, first-edit walkthrough), not project documentation. Edits to it should preserve that pedagogical structure rather than converting it into a conventional project README.
