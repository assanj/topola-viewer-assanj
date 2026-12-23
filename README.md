# Topola Genealogy Viewer — GrandaFamilio fork

[![Node.js CI](https://github.com/PeWu/topola-viewer/actions/workflows/node.js.yml/badge.svg)](https://github.com/PeWu/topola-viewer/actions/workflows/node.js.yml)

View your genealogy data using an interactive chart.

- Upstream project: <https://github.com/PeWu/topola-viewer>
- **Fork site (GitHub Pages):** <https://assanj.github.io/topola-viewer-assanj/>
- **Upstream pull request (relative media paths):**
  <https://github.com/PeWu/topola-viewer/pull/371>

> **For AI agents and new contributors — read this first**
>
> - This fork publishes a custom **GrandaFamilio** build of Topola Viewer to
>   GitHub Pages. The published site is the **`gh-pages`** branch: static build
>   (`index.html`, `assets/`) + site data (`my.ged`, `pics/`) + `.nojekyll`.
> - The source of truth for the site is **`grandafamilio`**: viewer code + a
>   custom index shell in `pages/` + the GitHub Actions workflow
>   `.github/workflows/pages-grandafamilio.yml`.
> - **Deploy** = push to `grandafamilio` (or run the `Deploy GrandaFamilio site`
>   workflow manually). The workflow builds `dist/`, applies
>   `pages/index.template.html`, reuses `my.ged`/`pics/` from the current
>   `gh-pages`, and publishes the result back to `gh-pages`.
> - Do **not** edit `gh-pages` by hand for code changes (it gets replaced by the
>   next deploy). Do **not** run `npm run deploy` — it targets upstream
>   `origin`. Do **not** set `VITE_GOOGLE_ANALYTICS=false` for this site: the
>   app calls `window.gtag()` and the GA snippet in `pages/index.template.html`
>   (counter `G-32GXR2WF6S777`) provides it.
> - The upstream-only feature lives on branch `feat/hosted-relative-media-paths`
>   (PR #371). Keep it separate from the fork's deployment tooling. **`master`
>   is a clean mirror of `PeWu/topola-viewer:master`** — do not commit fork
>   changes to it; sync it and merge it into `grandafamilio` (see
>   [Syncing with upstream](#syncing-with-upstream)).
> - More detail: [`docs/PAGES_DEPLOY.md`](docs/PAGES_DEPLOY.md) (deployment),
>   [`docs/RELATIVE_IMAGE_PATHS_DESIGN.md`](docs/RELATIVE_IMAGE_PATHS_DESIGN.md)
>   (relative media paths).
>
> **Short commands**
>
> ```bash
> npm ci                          # install
> npm start                       # dev server on http://localhost:3000
> npm run build                   # production build -> dist/
> npm test                        # unit tests (vitest)
> gh workflow run pages-grandafamilio.yml \
>   --repo assanj/topola-viewer-assanj --ref grandafamilio   # deploy
> ```
>
> On the author's machine the system `node` is v18 and does not work for this
> project — use Node 24 (`nvm use 24`, see [Requirements](#requirements)).

<p align="center">
  <a href="https://pewu.github.io/topola-viewer/#/view?url=http%3A%2F%2Fgenpol.com%2Fmodule-Downloads-prep_hand_out-lid-32.html">
    <img src="screenshot.png" width="320" alt="screenshot">
  </a>
</p>

If you find the upstream project useful, consider buying the author a coffee.

[![buy me a coffee](https://www.buymeacoffee.com/assets/img/custom_images/yellow_img.png)](https://www.buymeacoffee.com/pewu)

## What this fork adds

1. **Relative media paths for GEDCOM loaded from a URL (upstream PR #371).**
   MyHeritage-style exports reference photos relative to the tree folder
   (`2 FILE pics/photo.jpg`). When a GEDCOM is loaded from a URL, such paths are
   now resolved against the directory containing the GEDCOM file (root-relative
   `/pics/...` paths resolve against the site root; absolute URLs are kept). The
   implementation threads an `imageBaseUrl` through
   `loadFromUrl → prepareData → convertGedcom → filterImages` and passes it to
   `resolveFileUrl()` in the side panel (`Details`, `Events`). Raw GEDCOM
   entries are not modified. See
   [`docs/RELATIVE_IMAGE_PATHS_DESIGN.md`](docs/RELATIVE_IMAGE_PATHS_DESIGN.md).
2. **GrandaFamilio index shell.** The stock Topola `index.html` is replaced at
   build time with [`pages/index.template.html`](pages/index.template.html):
   Russian UI language, GrandaFamilio title/meta tags, Google Analytics counter
   `G-32GXR2WF6S777`, Yandex.Metrika `95582540`, custom favicons, and a loading
   splash. [`pages/patch-index.mjs`](pages/patch-index.mjs) injects the hashed
   Vite `<script>`/`<link>` asset tags from the freshly built `dist/index.html`.
3. **GitHub Pages deployment via GitHub Actions.**
   [`.github/workflows/pages-grandafamilio.yml`](.github/workflows/pages-grandafamilio.yml)
   builds `grandafamilio`, applies the custom index, copies `my.ged`/`pics/`
   from the current `gh-pages` branch and pushes the site back to `gh-pages`.
4. **Site data in the `gh-pages` branch.** `my.ged` and `pics/` (617 photos,
   ~230 MB) are stored only in `gh-pages`, not in the source branches. The
   workflow checks out `gh-pages` into `_site_data/` before publishing and
   copies them into the new site, so the data survives every deploy.
5. **Fork UI tweaks.** In hosted/single-tree mode (`standalone === false`, which
   includes `VITE_STATIC_URL`) the top menu hides **Print** and **Download** and
   shows an **«Архив..»** link to the old DokuWiki
   (<https://grandafamilio.ru/doku/>); the GitHub link points to this fork
   (`https://github.com/assanj/topola-viewer-assanj`). Regular standalone mode
   (local file/URL upload) keeps the upstream Print/Download controls.
6. **MkDocs archive of the old DokuWiki (`/wiki/`).** The wiki content (persons,
   memories, locations, documents, about) is converted to Markdown and built
   with MkDocs Material from `mkdocs/`. It is published as part of the GitHub
   Pages site at <https://assanj.github.io/topola-viewer-assanj/wiki/>.

## Repository map

| Path / branch                               | What it is                                                                                                                                            |
| ------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `master`                                    | Clean mirror of `PeWu/topola-viewer:master` (fast-forward syncs only; no fork commits).                                                               |
| `grandafamilio`                             | Integration/deploy branch: `master` + PR #371 + fork UI/Pages tooling/docs. Default branch; this is what the deploy workflow builds.                  |
| `feat/hosted-relative-media-paths`          | Upstream feature branch for [PR #371](https://github.com/PeWu/topola-viewer/pull/371). Keep fork-only tooling out of it.                              |
| `gh-pages`                                  | Published site: `index.html`, `assets/`, `favicon.*`, `my.ged`, `pics/`, `.nojekyll`. Also the source of site data for the next deploy.               |
| `src/`                                      | Topola Viewer source code.                                                                                                                            |
| `src/util/gedcom_util.ts`                   | `TopolaData`, `resolveFileUrl()`, `convertGedcom()`, image filtering (contains the PR #371 logic).                                                    |
| `src/datasource/load_data.ts`               | `loadFromUrl()`, `prepareData()`, `loadAndPrepareFile()`; derives `imageBaseUrl` from the GEDCOM URL.                                                 |
| `tests/`                                    | Playwright E2E/visual tests (`tests/details_visual.spec.ts` etc.). Unit tests live next to sources (`*.spec.ts`).                                     |
| `pages/index.template.html`                 | GrandaFamilio HTML shell (title, meta, GA `G-32GXR2WF6S777`, Yandex.Metrika `95582540`, loading splash).                                              |
| `pages/patch-index.mjs`                     | Post-build script: injects hashed `./assets/...` tags into the template and writes `dist/index.html`.                                                 |
| `pages/favicon.png`, `pages/favicon.svg`    | GrandaFamilio favicons copied into `dist/`.                                                                                                           |
| `mkdocs/`                                   | MkDocs Material project for the DokuWiki archive: `mkdocs.yml`, `requirements.txt`, `README.md`, `docs/*.md`, `docs/assets/` (photos, CSS, favicons). |
| `scripts/sync-upstream.sh`                  | Helper: fast-forward `master` from upstream, merge into `grandafamilio`, push (triggers deploy).                                                      |
| `.github/workflows/pages-grandafamilio.yml` | Fork deploy workflow (push to `grandafamilio` or `workflow_dispatch`).                                                                                |
| `.github/workflows/node.js.yml`             | Upstream CI (prettier, lint, build, unit tests, Playwright E2E/visual).                                                                               |
| `docs/PAGES_DEPLOY.md`                      | Deployment documentation (layout, build, data, verification).                                                                                         |
| `docs/RELATIVE_IMAGE_PATHS_DESIGN.md`       | Design note for the relative media paths feature.                                                                                                     |
| `public/`                                   | Static files copied by Vite (`favicon.png` is overridden by `pages/favicon.*` during the fork build).                                                 |
| `dist/`                                     | Build output, git-ignored. Created by `npm run build`.                                                                                                |

## Requirements

- **Node.js 24** (CI uses Node 24.x; locally the repo is built with
  `~/.nvm/versions/node/v24.15.0` on the author's machine). The system `node`
  there is v18 and fails on Vite/Vitest (`node:util` has no `styleText`) —
  always select Node 24 first:

  ```bash
  export PATH="$HOME/.nvm/versions/node/v24.15.0/bin:$PATH"
  # or: nvm use 24
  ```

- npm (comes with Node).
- Optional: `gh` CLI for workflow dispatch and GitHub API checks.
- Optional: Chromium for Playwright tests (`npx playwright install chromium`).

## Local development

```bash
git clone https://github.com/assanj/topola-viewer-assanj.git
cd topola-viewer-assanj
git checkout grandafamilio
npm ci
npm start
```

Vite starts a dev server at <http://localhost:3000> (it opens the browser
automatically; `--no-open` disables that). Without data the viewer shows the
intro page where a `.ged` file can be uploaded.

To open a tree from the dev server, point the viewer at a GEDCOM URL:

```bash
VITE_STATIC_URL=https://grandafamilio.ru/f/my.ged npm start
```

To reproduce the GitHub Pages setup locally, put `my.ged` and `pics/` into the
repository root (they are **untracked**, do not commit them) and run:

```bash
VITE_STATIC_URL=my.ged npm start
```

Notes:

- `VITE_STATIC_URL=my.ged` is a **relative URL**: the browser resolves it
  against the page (`http://localhost:3000/my.ged`). In production it resolves
  to `https://assanj.github.io/topola-viewer-assanj/my.ged`.
- `VITE_STATIC_URL` puts the viewer into single-tree mode (no intro page).

## Build

### Standard build

```bash
npm ci
npm run build      # runs: tsc && vite build
```

The result is `dist/` (static HTML/JS/CSS; no server-side code). `dist/` is
git-ignored. `npm run preview` serves `dist/` locally.

### Single-tree build (embedded GEDCOM URL)

```bash
VITE_STATIC_URL=https://example.org/sample.ged npm run build
```

Relative value (as used for GitHub Pages):

```bash
VITE_STATIC_URL=my.ged npm run build
```

`VITE_STATIC_URL` is compiled into the JS bundle by Vite
(`import.meta.env.VITE_STATIC_URL`). At runtime the viewer loads that URL as the
GEDCOM source, with `handleCors:false` (the GEDCOM must be on the same origin or
serve CORS headers). If `VITE_STATIC_URL` is **not** set at build time, the
viewer also reads `<meta name="topola-static-url" content="...">` from
`index.html`; an empty/placeholder value means "normal mode with intro page".

Environment variables:

| Variable                        | Effect                                                                                                                                                           |
| ------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VITE_STATIC_URL`               | GEDCOM URL for single-tree mode (absolute or relative).                                                                                                          |
| `VITE_GOOGLE_ANALYTICS=false`   | Replaces `src/util/analytics.ts` with a no-op and strips the Google Analytics block from the stock index. **Do not use for the GrandaFamilio site** — see below. |
| `VITE_GIT_SHA`, `VITE_GIT_TIME` | Filled automatically by `vite.config.mts` from git.                                                                                                              |

### GrandaFamilio production build (what the workflow does)

This is the exact sequence for the GitHub Pages site:

```bash
# 1. Build the viewer with the tree next to index.html
VITE_STATIC_URL=my.ged npm run build

# 2. Replace the stock Topola index.html with the GrandaFamilio shell.
#    patch-index.mjs extracts the hashed ./assets/... script/link tags from
#    dist/index.html and injects them into pages/index.template.html.
node pages/patch-index.mjs dist/index.html pages/index.template.html

# 3. Favicons
cp -f pages/favicon.png pages/favicon.svg dist/

# 4. Site data (taken from gh-pages/_site_data in the workflow)
cp my.ged dist/my.ged
cp -a pics dist/pics

# 5. Disable Jekyll processing on GitHub Pages
touch dist/.nojekyll
```

`dist/` is now the complete site and can be published to `gh-pages`.

Important:

- **Never hard-code the hashed asset filenames** (`assets/index-<hash>.js`).
  They change on every build; `pages/patch-index.mjs` injects the current ones
  and fails if it cannot find at least one stylesheet + one module script tag.
- `pages/index.template.html` **must keep the Google Analytics snippet**
  (`G-32GXR2WF6S777`): it defines `window.gtag()`, which Topola's
  `analyticsEvent()` calls on load. Removing it breaks loading with
  `window.gtag is not a function`. This is why the build must **not** use
  `VITE_GOOGLE_ANALYTICS=false` either (that would turn app analytics into a
  no-op and stop sending events to the GrandaFamilio counter).
- `meta name="topola-static-url" content="my.ged"` is in the template as a
  runtime fallback; the `VITE_STATIC_URL=my.ged` value baked into the JS has
  priority anyway.

### Build without Google Analytics (upstream option)

For a stock Topola build without analytics:

```bash
VITE_GOOGLE_ANALYTICS=false npm run build
```

(Do not combine with the GrandaFamilio index unless you also handle missing
`window.gtag`.)

## Checks and tests

Match CI (`node.js.yml`):

```bash
npx prettier --check "{src,tests,docs}/**/*.{ts,tsx,json,md}" "*.md"
npm run lint
npm run build
npm test                            # vitest unit tests
npx tsc --noEmit
npx tsc -p tests/tsconfig.json --noEmit
npm run test:e2e                    # Playwright E2E (needs Chromium)
npm run test:visual                 # Playwright visual/screenshot tests
```

`npm run test:visual:update` refreshes the visual snapshots. Playwright tests
use `webServer` from `playwright.config.ts` (dev server on port 3000; in CI it
uses `vite preview`, so CI must run after `npm run build`).

For the fork's Pages changes, relevant tests are in
`src/util/gedcom_util.spec.ts` and `src/datasource/load_data.spec.ts`
(`resolveFileUrl` base URL cases, `convertGedcom` with `imageBaseUrl`,
`loadFromUrl` GEDCOM-directory derivation).

## GitHub Pages deployment

### How Pages is configured

- GitHub Pages URL: **<https://assanj.github.io/topola-viewer-assanj/>**
- Repository settings → Pages: **Deploy from a branch**, branch **`gh-pages`**,
  folder **`/`** (legacy branch deployment, no `actions/deploy-pages`).
- `.nojekyll` is present in the branch so GitHub serves files as-is.

### How the workflow works

[`.github/workflows/pages-grandafamilio.yml`](.github/workflows/pages-grandafamilio.yml):

- Triggers: `push` to `grandafamilio`, and `workflow_dispatch` (manual run).
- Permissions: `contents: write` (needed to push `gh-pages`).
- Concurrency group `grandafamilio-pages` (cancels in-progress duplicate runs).

Steps:

1. `actions/checkout@v7` — checkouts the branch the workflow runs on
   (`grandafamilio`).
2. `actions/checkout@v7` with `ref: gh-pages`, `path: _site_data` — gets the
   current site, in particular `_site_data/my.ged` and `_site_data/pics/`.
3. `actions/setup-node@v6` — Node 24.x with npm cache.
4. `npm ci`.
5. `npm run build` with `VITE_STATIC_URL=my.ged`.
6. `node pages/patch-index.mjs dist/index.html pages/index.template.html`.
7. `actions/setup-python@v6` (Python 3.12),
   `pip install -r mkdocs/requirements.txt`,
   `mkdocs build --config-file mkdocs/mkdocs.yml --site-dir "$PWD/dist/wiki"` —
   builds the wiki into `dist/wiki/`.
8. Copies favicons, `my.ged`, `pics/`, adds `.nojekyll`.
9. Sets the remote URL with `GITHUB_TOKEN` and runs
   `npx gh-pages -d dist -m "Deploy GrandaFamilio site (<sha>)" -u ...` — pushes
   the new `gh-pages` commit.

The workflow lives on `grandafamilio` (the fork's default branch); it does not
touch `origin` (upstream PeWu) — only the fork.

### Manual deploy

- GitHub UI: **Actions → Deploy GrandaFamilio site → Run workflow** (branch
  `grandafamilio`).
- CLI:

  ```bash
  gh workflow run pages-grandafamilio.yml \
    --repo assanj/topola-viewer-assanj --ref grandafamilio
  gh run list --repo assanj/topola-viewer-assanj --workflow pages-grandafamilio.yml
  ```

After the workflow succeeds, GitHub Pages rebuilds from the updated `gh-pages`
branch (usually 1–2 minutes).

### Updating site data (`my.ged` and photos)

`my.ged` and `pics/` live in the **`gh-pages`** branch only (not in the source
branches). The workflow reads them from the `_site_data` checkout and copies
them into the new deploy. To change them:

- edit/upload files in the `gh-pages` branch on GitHub (branch selector →
  `gh-pages` → **Add file → Upload files**), or
- check out `gh-pages` locally, replace `my.ged` and/or `pics/`, commit and
  push; the next workflow run will pick them up, or
- on the author's machine, use `4/deploy-pages.sh` (stages `dist` +
  `geds/my.ged`
  - `media/pics` and pushes `gh-pages` directly).

The viewer expects:

- `my.ged` at the site root (same directory as `index.html`);
- either **relative** `FILE` paths inside the GEDCOM (`2 FILE pics/photo.jpg`,
  resolved against the GEDCOM directory — this is PR #371), **root-relative**
  paths (`2 FILE /pics/photo.jpg`), or **absolute** URLs
  (`2 FILE https://grandafamilio.ru/pics/photo.jpg`). Currently the published
  `my.ged` uses absolute URLs to `grandafamilio.ru`.

If you rename `pics` in the GEDCOM, rename the folder in `gh-pages` the same
way; paths are case-sensitive on Pages/Linux.

### MkDocs wiki archive (`/wiki/`)

The content of the old DokuWiki is mirrored in `mkdocs/` and built to
`dist/wiki/` during deploy. The site is available at
<https://assanj.github.io/topola-viewer-assanj/wiki/>.

- Text: Markdown files in `mkdocs/docs/` (`persons/`, `memories/`, `locations/`,
  `documents.md`, `about.md`, `index.md`).
- Navigation: `nav:` in `mkdocs/mkdocs.yml`.
- Images: `mkdocs/docs/assets/{persons,documents,locations}/`; link them
  relatively, e.g. `![alt](../assets/persons/photo.jpg){ width="300" }`.
- Edit on GitHub: the site's “Edit this page” link points to
  `edit/grandafamilio/mkdocs/docs/<file>` (configured via `edit_uri`).
- Local preview:

  ```bash
  cd mkdocs
  python3 -m venv .venv && source .venv/bin/activate
  pip install -r requirements.txt
  mkdocs serve            # http://localhost:8000/
  ```

See [`mkdocs/README.md`](mkdocs/README.md) for details.

### Customising the index

Edit `pages/index.template.html` and commit to `grandafamilio`. Keep the
`{{ASSET_TAGS}}` placeholder — `pages/patch-index.mjs` replaces it with the
built asset tags. Other important bits:

- `<meta name="topola-static-url" content="my.ged">` — runtime GEDCOM URL
  fallback;
- Google Analytics `G-32GXR2WF6S777` snippet (also defines `window.gtag`);
- Yandex.Metrika `95582540`;
- inline splash CSS/`#gf-splash` shown until React replaces `#root`.

To change the GA counter for the site, change both `gtag/js?id=...` and
`gtag('config', '...')` in the template. Do not remove the function `gtag`.

### Verifying a deployment

```bash
gh api repos/assanj/topola-viewer-assanj/pages/builds/latest --jq .status
# -> built

curl -s https://assanj.github.io/topola-viewer-assanj/ | grep -E \
  '<title>|G-32GXR2WF6S777|assets/index'
curl -sI https://assanj.github.io/topola-viewer-assanj/wiki/ | head -3
```

Expected page title: `GrandaFamilio — родословная`.

### Do / Don't

- **Do** change code in `grandafamilio` (or merge from
  `feat/hosted-relative-media-paths`) and let the workflow deploy.
- **Don't** edit `gh-pages` for code changes: the next deploy overwrites it.
  Only data (`my.ged`, `pics/`) is intended to be edited there.
- **Don't** use `npm run deploy` (`gh-pages -d dist` directly): the package
  script targets `origin` (PeWu's repo) and it would wipe the site data if used
  against the fork.
- **Don't** remove the GA/`gtag` snippet from the template
  (`window.gtag is not a function` breaks loading).
- **Don't** commit `my.ged`/`pics/` to the source branches (repo bloat); they
  belong to `gh-pages`.

## Syncing with upstream

`master` mirrors `PeWu/topola-viewer:master` and contains **no fork commits**,
so upstream can be pulled at any time without touching the fork's work:

```bash
# 1. Fast-forward the fork's master mirror to upstream
git fetch origin master
git switch master
git merge --ff-only origin/master
git push myfork master

# 2. Merge the mirror into the integration branch (resolve conflicts if any)
git switch grandafamilio
git merge master
git push myfork grandafamilio   # triggers the deploy workflow
```

Or run the helper script (same steps, aborts cleanly if the working tree is
dirty and explains how to finish if a merge conflict occurs):

```bash
./scripts/sync-upstream.sh
```

- On GitHub, the **Sync fork** button on the fork's `master` branch performs
  step 1 (that branch only ever fast-forwards).
- Merge conflicts can only appear while merging `master` into `grandafamilio`,
  for files modified by the fork: `src/menu/top_bar.tsx`, `src/intro.tsx`,
  `src/changelog.tsx`, `src/translations/*.json`, `README.md`, `docs/*`,
  `pages/*`, `.github/workflows/pages-grandafamilio.yml`,
  `scripts/sync-upstream.sh` (if present). Fork work is never overwritten by the
  sync itself.
- If PR #371 is merged upstream, the next sync brings the same feature into
  `grandafamilio` via upstream; the `feat/hosted-relative-media-paths` branch
  can then be deleted.

## Upstream PR #371 — relative media paths

- Branch: `feat/hosted-relative-media-paths`
- PR: <https://github.com/PeWu/topola-viewer/pull/371>
- Base: `PeWu/topola-viewer:master`
- Files: `src/datasource/load_data.ts`, `src/util/gedcom_util.ts`,
  `src/sidepanel/details/details.tsx`, `src/sidepanel/details/events.tsx`,
  `src/sidepanel/side-panel.tsx`, tests, `README.md`,
  `docs/RELATIVE_IMAGE_PATHS_DESIGN.md`, `docs/README.md`.

Behaviour when a GEDCOM is loaded from a URL (or `VITE_STATIC_URL`):

| `FILE` value                                     | Resolved to                                    |
| ------------------------------------------------ | ---------------------------------------------- |
| `pics/photo.jpg`                                 | `<directory of the GEDCOM URL>/pics/photo.jpg` |
| `/pics/photo.jpg`                                | `<site origin>/pics/photo.jpg`                 |
| `https://cdn.example.com/photo.jpg`              | unchanged                                      |
| path present in the uploaded GEDZIP `images` map | mapped `blob:` URL (unchanged)                 |

`TopolaData` gains optional `imageBaseUrl` (set by `loadFromUrl` via
`new URL('.', new URL(url, window.location.href)).href`).
`resolveFileUrl(url, images, imageBaseUrl)` order: browser-loadable URL →
`images` map → `new URL(path, imageBaseUrl)`. Raw GEDCOM entries stay unchanged.

## Upstream features

- Hourglass chart
- All relatives chart
- Click on a person to focus
- Open standard GEDCOM files you can export from any genealogy application
- Load from URL (just point to a GEDCOM file on the Web)
- Privacy – your files do not leave your computer
- Print the whole genealogy tree
- Export to PDF, PNG, SVG
- Side panel with details
- Configuration options
- Permalinks when loading from URL
- Cool transition animations

[Changelog](CHANGELOG.md)

## Supported file formats

Topola Genealogy Viewer supports the following file formats:

- **`.ged`** – Standard GEDCOM file containing genealogical data.
- **`.gdz`** / **`.gedzip`** / **`.zip`** – A ZIP archive that bundles a GEDCOM
  file together with associated media (photos, documents). This is useful when
  your family tree references image files and you want them to display in the
  chart.

### GEDZIP archives

A `.gdz` file is a standard ZIP archive. When you load one, Topola Viewer
automatically unzips it in the browser (your data never leaves your computer),
finds the first `.ged` file inside and uses it as the genealogy data, and treats
all other files as images. Image file paths are normalized (backslashes
converted to forward slashes, case lowered) so they match the references in the
GEDCOM.

To create a `.gdz` archive, place your `.ged` file and image files (e.g. in a
`photos/` folder) into a directory and zip them together:

```bash
zip -r family.gdz family.ged photos/
```

The resulting `family.gdz` file can be loaded via "Load from file" or from a
URL.

### Images for trees loaded from a URL

When a `.ged` file is loaded from a URL (through the `url` parameter,
`VITE_STATIC_URL`, or the `topola-static-url` meta tag), relative `FILE` paths
such as `pics/photo.jpg` are resolved against the directory containing the
GEDCOM file. Place the GEDCOM and its media folder together, for example:

```
tree/
├── my.ged
└── pics/
    └── photo.jpg
```

Root-relative paths like `/pics/photo.jpg` resolve against the site root, and
absolute `http(s)://` URLs are used as-is. The location of the viewer itself
does not affect how photos are resolved.

## Integrations

Topola Genealogy Viewer is being integrated into more and more Web and desktop
applications. Here are the current integrations:

### Gramps

To view your [Gramps](https://gramps-project.org/) data in Topola Genealogy
Viewer, install
[_Interactive Family Tree_](https://gramps-project.org/wiki/index.php/Interactive_Family_Tree)
plugin from the Gramps plugin manager. The plugin will add a _Tools->Analysis
and Exploration->Interactive Family Tree_ menu item to Gramps.

Source code: https://github.com/gramps-project/addons-source/tree/master/Topola

### Webtrees

Embed Topola Genealogy Viewer in your [Webtrees](https://www.webtrees.net/)
installation with the
[Topola interactive tree addon](https://webtrees.net/download/modules#simple-auto-login---by-fanningert---20---website).

Source code: https://github.com/PeWu/topola-webtrees

### WikiTree

You can browse the [WikiTree](https://www.wikitree.com/) genealogy tree using
Topola Genealogy Viewer. On a WikiTree profile page go to the _Family Tree &
Tools_ tab and click the _Dynamic Tree by Topola_ link.

Example:
[Stephen Hawking](https://apps.wikitree.com/apps/wiech13/topola-viewer/#/view?source=wikitree&standalone=false&indi=Hawking-7)

Topola Genealogy Viewer is hosted on
[apps.wikitree.com](https://apps.wikitree.com/apps/wiech13/topola-viewer) to
benefit from the ability of being logged in to the WikiTree API.

## Self-hosting (static)

Topola Viewer has no server-side code: the `dist/` folder can be hosted on any
static web server. A typical build:

```bash
git clone https://github.com/assanj/topola-viewer-assanj.git
cd topola-viewer-assanj
npm ci
npm run build
# serve contents of dist/
```

For the fork's GitHub Pages site the deployment is automated (see above).

## Additional options

### `handleCors`

Add `&handleCors=false` to the URL to avoid using the CORS proxy.

### `embedded`

Add `&embedded=true` to the URL. This option removes the options to open a
different file. It is an option that was intended to be used when Topola
Genealogy Viewer is in an iframe.

### `lang`

Override the UI and date formatting language via the `lang` query parameter in
either the hash route (e.g. `#/view?url=...&lang=pl`) or the top-level URL (e.g.
`/?lang=pl#/view?url=...`).

Supported language codes: `bg`, `cs`, `de`, `en`, `es`, `fi`, `fr`, `hu`, `it`,
`nl`, `pl`, `pt`, `ru`, `sv`, `uk`. Full locale tags (such as `de-DE`, `en-GB`,
or `nl_NL`) are also accepted and matched by their primary language subtag. When
`lang` is omitted, the browser's language (`navigator.language`) is used;
unsupported languages fall back to English (`en`).

## Examples

- [J. F. Kennedy](https://pewu.github.io/topola-viewer/#/view?url=https%3A%2F%2Fchronoplexsoftware.com%2Fmyfamilytree%2Fsamples%2FThe%2520Kennedy%2520Family.gdz)
  (from
  [chronoplexsoftware.com](https://chronoplexsoftware.com/myfamilytree/samples/))
- [Shakespeare](https://pewu.github.io/topola-viewer/#/view?url=https%3A%2F%2Fwebtreeprint.com%2Ftp_downloader.php%3Fpath%3Dfamous_gedcoms%2Fshakespeare.ged%26file%3Dshakespeare.ged)
  (from [webtreeprint.com](https://webtreeprint.com/tp_famous_gedcoms.php))
- [Maria Skłodowska-Curie](https://apps.wikitree.com/apps/wiech13/topola-viewer/#/view?indi=Sk%C5%82odowska-2&source=wikitree)
  (from [WikiTree](https://www.wikitree.com/wiki/Sk%C5%82odowska-2))

If you have data in a genealogy database, you can export your data in GEDCOM
format and load it using the "Load from file" menu.

## Author's local machine (agent hand-off notes)

This section describes the working copy used to prepare this fork (useful for an
AI agent resuming work on that machine):

- Repository:
  `/home/user/Documents/projects/gedcoms/topola-viewer/4/topola-viewer-assanj`
  (branch `grandafamilio`; `master` mirrors upstream; PR work happens on
  `feat/hosted-relative-media-paths`).
- Staged static site:
  `/home/user/Documents/projects/gedcoms/topola-viewer/4/topola-viewer-assanj-pages`
  (rebuilt by `deploy-pages.sh`).
- Local helper script (manual fallback, not part of the repo):
  `/home/user/Documents/projects/gedcoms/topola-viewer/4/deploy-pages.sh`.
- GED sources: `/home/user/Documents/projects/gedcoms/geds/` (`my.ged` is the
  one used for the site; it currently contains absolute
  `https://grandafamilio.ru/pics/...` URLs).
- Media: `/home/user/Documents/projects/gedcoms/media/pics/` (617 files).
- Local structure notes (Russian): `.../4/README.md`.
- The original old grandafamilio.ru site copy (for reference: GA id
  `G-32GXR2WF6S777`, Yandex.Metrika `95582540`, favicons):
  `/home/user/Documents/projects/gedcoms/topola-viewer/3/grandafamilio.ru/`.
- Node 24 is at `~/.nvm/versions/node/v24.15.0/bin`; system node is v18.
