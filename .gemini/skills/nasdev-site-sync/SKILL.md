---
name: nasdev-site-sync
description: >-
  Project-local skill for `nas_flutter_sdk`. Triggered whenever a new SDK version is
  prepared or published (`flutter pub publish`), or whenever any user-facing feature,
  widget, parameter, screenshot, or SVG changes. Keeps the documentation website at
  `/Users/spectrum/StudioProjects/nasdev.site` (Cloudflare Pages, repo
  `NasShihab/nasdev.site`) in sync with the SDK, then commits and pushes it.
---

# nasdev.site Docs Sync (`nas_flutter_sdk`)

The website at `/Users/spectrum/StudioProjects/nasdev.site` (live at `https://sdk.nasdev.site/`) is the public docs site for this SDK.
It is a plain static site (no build step) deployed by Cloudflare Pages from `main`:

| File | Purpose |
|---|---|
| `index.html` | All docs content (Parts 1–6), sidebar links, API reference table, changelog |
| `styles.css` | Layout and light/dark theme |
| `app.js` | Theme toggle, tabs, copy buttons, API filter, lightbox, syntax highlighting |
| `assets/screenshots/*.png` | Copies of `nas_flutter_sdk/doc/screenshots/*.png` |

> [!IMPORTANT]
> **Publishing the SDK is not finished until `nasdev.site` is updated and pushed.**
> Still **NEVER run `flutter pub publish` unless the user explicitly says to publish**
> (see `sdk-release-and-docs`). Once the user approves a publish, this skill runs as part of it.

## When to run

- Before / right after publishing a new SDK version.
- When a user-facing API, widget, parameter, screenshot, or bundled SVG is added or changed
  (update the site in the same work session as `README.md` / `EXAMPLES.md`).

## Steps

### 1. Update the version everywhere in `index.html`

Replace the old version (e.g. `0.0.13`) with the new one (e.g. `0.0.14`) in:
- Header `version-pill` (`v0.0.X`)
- Hero badge (`📦 pub.dev v0.0.X`)
- `pubspec.yaml` install snippet (`nas_flutter_sdk: ^0.0.X`)
- API Reference intro (`nas_flutter_sdk v0.0.X`)

Verify no old version is left:
```bash
cd /Users/spectrum/StudioProjects/nasdev.site
grep -n "0\.0\.<OLD>" index.html   # must return nothing
```

### 2. Add the new changelog entry

In the `#changelog` list, add the new version at the **top**, using the same short,
user-facing wording as `nas_flutter_sdk/CHANGELOG.md` (no internal implementation notes).

### 3. Document new or changed features

For every user-facing change in this release:
- Add/update a subsection in the right Part (Networking & State → Part 3, UI Components → Part 4,
  Helpers & Assets → Part 5) with:
  - A one-line "what it does" sentence, and a `callout why` box if the *why* isn't obvious.
  - **Simplest snippet first**; advanced options go in a second tab
    (`<div class="tabs" data-tabs>` with `tab-btn` / `tab-panel`, same pattern as existing sections).
  - Screenshot card (`screenshot-row` → `screenshot-card` → `<img ... data-zoom />`) if one exists.
- Add a sidebar link (`<a class="sidebar-link" href="#id">`) for any new subsection `id`.
- Add/update the row in the **Public API Reference** table (`#apiTable`).
- Update the "Which Tool Should I Use?" table if the new API fits there.
- Escape code inside `<pre><code>`: `<` → `&lt;`, `>` → `&gt;`, `&` → `&amp;`.
- Only document parameters that actually exist in `lib/` (check the source before writing).
- Whenever a language is added or changed, ensure every language mention in `index.html` covers all languages in `NasSdkLanguage.supported` (currently `'en'` default, `'bd'` Bengali, `'hi'` Hindi).

### 4. Sync screenshots

```bash
cp /Users/spectrum/StudioProjects/nas_flutter_sdk/doc/screenshots/*.png \
   /Users/spectrum/StudioProjects/nasdev.site/assets/screenshots/
```
Then confirm every `assets/...` image referenced in `index.html` exists:
```bash
cd /Users/spectrum/StudioProjects/nasdev.site && python3 -c '
import os, re
html = open("index.html").read()
imgs = re.findall(r"src=\"(assets/[^\"]+)\"", html)
missing = [p for p in imgs if not os.path.exists(p)]
print("Images:", len(imgs), "Missing:", missing)'
```
`Missing` must be `[]`.

### 5. Commit and push `nasdev.site`

```bash
cd /Users/spectrum/StudioProjects/nasdev.site
git add -A
git commit -m "docs: sync site with nas_flutter_sdk v0.0.X"
git push origin main
```
- Remote is `https://github.com/NasShihab/nasdev.site` (branch `main`). Cloudflare Pages
  redeploys automatically after the push.
- If the push fails (auth/credentials), report the exact error to the user and stop — do not
  try to work around credentials.

### 6. Report

Tell the user: the new version shown on the site, what sections were added/changed, the
commit hash, and whether the push succeeded.

## Release order (with `sdk-release-and-docs`)

1. SDK code + `README.md` + `EXAMPLES.md` + `CHANGELOG.md` + version bump (`sdk-release-and-docs`).
2. `flutter analyze && flutter test` pass.
3. User explicitly says **publish** → `flutter pub publish`.
4. Run this skill: update `nasdev.site` → commit → push.
