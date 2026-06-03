# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project status

Pre-implementation. The repository currently holds documentation only — `README.md`, this file, `docs/ROADMAP.md` (the design/scoping plan), and `docs/templates/` (commit + PR conventions). No extension source, build config, or tests exist yet. `docs/ROADMAP.md` is the source of truth for scope and phasing; keep it and this file in sync as code lands.

## Goal

Build an IBM SPSS Statistics **extension command** (`STATS GAMLSS`) that wraps the R [`gamlss`](https://github.com/gamlss-dev/gamlss) package so an SPSS user can fit a GAMLSS regression (Generalized Additive Models for Location, Scale and Shape) against the active SPSS dataset — no R knowledge required. v1 is a **curated MVP** (common families, all four modelable parameters, linear + `pb()` terms), **syntax-first** with a custom dialog to follow.

## Architecture (planned)

An R-based SPSS extension is **pure R — no Python orchestration needed**. SPSS parses the command from an XML spec and dispatches parsed arguments to an R `Run(args)` function. Three coupled artifacts (their command/keyword names MUST stay in sync or SPSS fails opaquely):

1. **`src/STATS_GAMLSS.xml`** — syntax spec: command name, subcommands, keywords, types, defaults. SPSS uses it to parse/validate.
2. **`src/STATS_GAMLSS.R`** — implementation: `Run(args)` declares the same syntax via `spsspkg.Syntax`/`spsspkg.Template`, then `spsspkg.processcmd(oobj, args, "worker")` dispatches to a worker that:
   - reads the active dataset — `spssdata.GetDataFromSPSS(..., factorMode="labels")`;
   - assembles per-parameter formulas (mu/sigma/nu/tau) and calls `gamlss::gamlss(...)`;
   - emits output between `spsspkg.StartProcedure(...)` / `spsspkg.EndProcedure()` via `spsspivottable.Display(...)` (tables) and base-R `plot()`/`wp()`/`centiles()` (graphics flow to the Viewer);
   - optionally writes fitted values / residuals back via `spssdictionary.*` + `spssdata.SetDataToSPSS`.
3. **`dialog/STATS_GAMLSS.spd`** *(later phase)* — optional Custom Dialog Builder UI that just generates `STATS GAMLSS ...` syntax. Optional; syntax works without it.

Shipped as **`dist/STATS_GAMLSS.spe`** — a zip of `src/` + dialog + docs, installed via *Extensions ▸ Install Local Extension Bundle*. The official IBM extension `STATS_RELIMP` is the reference pattern for the R skeleton.

## Runtime / environment

- Target **SPSS Statistics 29/30** — ships R 4.2 and the Integration Plug-in for R built in.
- **`gamlss` is not preinstalled** in SPSS's R and must be added to the SPSS-managed R library (`install.packages(c("gamlss","gamlss.dist","gamlss.data"))` via `BEGIN PROGRAM R.`). This is the most likely setup blocker — see `docs/ROADMAP.md` Risks.

## Development workflow

- **Fast inner loop (no packaging):** prototype worker logic inside `BEGIN PROGRAM R. ... END PROGRAM.` in SPSS syntax with hard-coded args against a loaded `.sav` — iterate without rebuilding the bundle.
- **Bundle:** zip `src/` (+ dialog/docs) into `dist/STATS_GAMLSS.spe`.
- **Install/test:** *Extensions ▸ Install Local Extension Bundle*, then run `validation/stats_gamlss_examples.sps`.
- **Reproducibility harness:** `validation/gamlss_examples.Rmd` runs the analyses in raw R; the `.sps` runs the same via `STATS GAMLSS` on identical `.sav`/`.csv` data; `validation/compare.md` records the side-by-side numbers/plots and tolerances. Four example types: simple distributional regression (`rent`/GA), growth/centiles (`abdom`/BCT), counts (`aids`/PO vs NBI), and model comparison/diagnostics (GAIC + worm plots).

## Version control conventions

Read `docs/templates/COMMIT_MESSAGE.md` and `docs/templates/PULL_REQUEST.md` before committing or opening a PR. Key rules:

- **Conventional Commits**: `type(scope): subject` — imperative, lowercase, ≤72 chars, no trailing period. The listed scopes are placeholders from another project; for this repo prefer omitting the scope (e.g. `docs:`, `feat:`) until real sub-projects exist.
- **No coding-agent signatures.** Do not append `Co-Authored-By: Claude …` or `🤖 Generated with [Claude Code]` to commits or PR bodies. (This overrides the default Claude Code trailer behaviour.)
- **Feature branches, not direct-to-`main`.** Land a tight, logical commit series; open a PR using the required Summary / Roster delta / Test plan sections.
