# Releasing

How to cut a new version. The project follows [Semantic Versioning](https://semver.org):
patch = fixes, minor = backward-compatible features (e.g. new families), major =
breaking syntax changes.

## Checklist

1. **Green tree.** `Rscript validation/test_worker_local.R` passes locally and
   CI is green on `main`. For changes that affect behaviour, confirm the SPSS
   round-trip too ([TESTING.md](TESTING.md)).

2. **Update `CHANGELOG.md`.** Add a `## [X.Y.Z] — YYYY-MM-DD` section
   (Added / Changed / Fixed / Known limitations) and the link reference at the
   bottom.

3. **Build the bundle.**
   ```bash
   bash build/build_spe.sh X.Y.Z      # writes dist/STATS_GAMLSS.spe with that version
   unzip -p dist/STATS_GAMLSS.spe META-INF/MANIFEST.MF   # sanity-check Version:
   ```
   The `.spe` is git-ignored — it's a release asset, not committed.

4. **Verify install on real SPSS** (the one step that can't be automated from a
   non-SPSS machine). Install the `.spe` via *Extensions ▸ Install Local
   Extension Bundle…* and run one example from `validation/stats_gamlss_examples.sps`.
   If you've been loading from `SPSS_EXTENSIONS_PATH`, uninstall that first so
   you're testing the bundle.

5. **Tag and publish.**
   ```bash
   gh release create vX.Y.Z dist/STATS_GAMLSS.spe \
     --title "vX.Y.Z — STATS GAMLSS" --notes-file <notes.md> --target main
   ```
   The release page's `latest/download/STATS_GAMLSS.spe` URL is what the docs
   site and INSTALL.md link to, so it auto-points at the newest bundle.

6. **Sync status docs** — bump any version references in `README.md`,
   `CLAUDE.md`, and `docs/ROADMAP.md`.

## Updating the docs site

The site is GitHub Pages + Jekyll, served from `/docs` on `main` (see
[how it's built](ARCHITECTURE.md) is in-repo; the site config is
`docs/_config.yml`). **Any push to `main` that touches `/docs` rebuilds it
automatically** within ~a minute — no manual deploy.

- Edit copy in `docs/index.md` (it's the only rendered page; it needs the YAML
  front-matter to be themed).
- Swap a screenshot by replacing the file in `docs/assets/` and pushing.
- Plots shown on the site are the clean R-rendered references from
  `validation/output/`; SPSS-table screenshots come from a Viewer capture.

## What can't be done off-SPSS

Building/installing the `.spe` is reproducible without SPSS (`build_spe.sh`), but
**install verification and fresh Viewer screenshots require SPSS on
Windows/macOS** — fold those into step 4 each release.
