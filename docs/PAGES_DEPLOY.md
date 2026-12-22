# GrandaFamilio GitHub Pages Deployment

This fork publishes a custom GrandaFamilio build of Topola Viewer to GitHub
Pages: **https://assanj.github.io/topola-viewer_assanj/**.

The upstream project (`PeWu/topola-viewer`) is not affected. The feature for
resolving relative media paths is submitted upstream as
[PR #371](https://github.com/PeWu/topola-viewer/pull/371) from the branch
`feat/hosted-relative-media-paths`.

## Repository Layout

| Path / branch                               | Purpose                                                                                                                                                             |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `master`                                    | Buildable fork state: upstream code + relative media path fix + GitHub Pages deployment tooling.                                                                    |
| `feat/hosted-relative-media-paths`          | Feature branch for PR #371 (kept separate from the deployment tooling).                                                                                             |
| `gh-pages`                                  | Published site: `index.html`, `assets/`, `my.ged`, `pics/`, `.nojekyll`. It also stores the site data (`my.ged`, `pics/`) that the workflow reuses on every deploy. |
| `pages/index.template.html`                 | Custom GrandaFamilio HTML shell: title, meta tags, Google Analytics (`G-32GXR2WF6S777`), Yandex.Metrika (`95582540`), loading screen.                               |
| `pages/patch-index.mjs`                     | Replaces the stock Topola `index.html` with the template and injects the hashed Vite asset tags (`./assets/...`).                                                   |
| `pages/favicon.png`, `pages/favicon.svg`    | GrandaFamilio favicons.                                                                                                                                             |
| `.github/workflows/pages-grandafamilio.yml` | GitHub Actions workflow that builds and publishes the site.                                                                                                         |
| `src/`                                      | Topola Viewer source code.                                                                                                                                          |

## Local Development

Requires Node.js 24.

```bash
npm ci
npm start
```

To open the site with a local tree, pass its URL:

```bash
VITE_STATIC_URL=https://grandafamilio.ru/f/my.ged npm start
```

## Build

```bash
VITE_STATIC_URL=my.ged npm run build

# Replace the stock Topola index with the GrandaFamilio shell.
node pages/patch-index.mjs dist/index.html pages/index.template.html
cp pages/favicon.png pages/favicon.svg dist/

# Site data (normally taken from the gh-pages branch).
cp my.ged dist/my.ged
cp -a pics dist/pics
touch dist/.nojekyll
```

`dist/` is then the complete static site.

Notes:

- `VITE_STATIC_URL=my.ged` makes the viewer load `my.ged` relative to the page
  (the file sits next to `index.html` on the site).
- Relative media paths in the GEDCOM (`2 FILE pics/photo.jpg`) are resolved
  relative to the directory containing the GEDCOM file (the fix from PR #371).
- Do **not** set `VITE_GOOGLE_ANALYTICS=false`: the app's `analyticsEvent()`
  calls `window.gtag()`, which is defined by the Google Analytics snippet in
  `pages/index.template.html` (the GrandaFamilio counter `G-32GXR2WF6S777`).
  Without it, loading fails with `window.gtag is not a function`.

## Deploy

Deployment is done by GitHub Actions:

- **Automatically** on every push to `master`.
- **Manually** via _Actions → Deploy GrandaFamilio site → Run workflow_, or:

```bash
gh workflow run pages-grandafamilio.yml \
  --repo assanj/topola-viewer_assanj --ref master
```

The workflow:

1. Checks out the source (`master`).
2. Checks out the current `gh-pages` branch into `_site_data/` to keep the site
   data (`my.ged`, `pics/`).
3. Runs `npm ci` and `npm run build` with `VITE_STATIC_URL=my.ged`.
4. Applies `pages/index.template.html` via `pages/patch-index.mjs` and copies
   the favicons.
5. Copies `my.ged` and `pics/` from `_site_data/`, adds `.nojekyll`.
6. Pushes the resulting `dist/` to the `gh-pages` branch using `gh-pages`.

GitHub Pages is configured in _Settings → Pages_ with source _Deploy from a
branch → `gh-pages` / (root)_.

## Updating Data (GED and Photos)

`my.ged` and the `pics/` folder live in the `gh-pages` branch (not in `master`).
To update them:

- upload the files to the `gh-pages` branch via the GitHub UI (_Add file →
  Upload files_), or
- push them with git to `gh-pages`, or
- use the local author helper `deploy-pages.sh` that stages `dist`, `my.ged` and
  `pics/` and pushes `gh-pages`.

Keep the names expected by the viewer: `my.ged` in the site root, and `pics/`
next to it (or use absolute URLs in the GEDCOM).

## Verifying a Deployment

- The latest **Deploy GrandaFamilio site** workflow run should be green.
- Pages build status:

  ```bash
  gh api repos/assanj/topola-viewer_assanj/pages/builds/latest --jq .status
  ```

- Open https://assanj.github.io/topola-viewer_assanj/ — the page title should be
  “GrandaFamilio — родословная”.
