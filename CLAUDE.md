# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project status

Phases 0–3 done — **MVP validated end to end.** The `STATS GAMLSS` command (`src/STATS_GAMLSS.xml` + `STATS_GAMLSS.R`) is unit-tested in WSL (`validation/test_worker_local.R`) and **confirmed on Windows SPSS** (R 4.4.1, gamlss 5.5.0): Tier A (real `.sav` marshalling) 15/15, and Tier B (installed command) reproduces the R reference for all four examples with all plots rendering — evidence in `validation/windows/results/tierB_viewer.pdf` and `validation/COMPARE.md`. `docs/ROADMAP.md` is the source of truth for scope and phasing; keep it and this file in sync. **v1.0.0 is released** (GitHub release with a built `.spe`; `build/build_spe.sh`). The custom dialog (formerly Phase 4) is **deferred/parked** — the command is fully usable via syntax. Post-1.0 work is the `docs/ROADMAP.md` backlog (effort-estimated).

## Goal

Build an IBM SPSS Statistics **extension command** (`STATS GAMLSS`) that wraps the R [`gamlss`](https://github.com/gamlss-dev/gamlss) package so an SPSS user can fit a GAMLSS regression (Generalized Additive Models for Location, Scale and Shape) against the active SPSS dataset — no R knowledge required. v1 is a **curated MVP** (common families, all four modelable parameters, linear + `pb()` terms), **syntax-driven**; an optional custom dialog is deferred.

## Architecture

For the full internals — control flow, the function map, the hard-won gotchas
(keyword casing, gamlss method/data scoping, platform-sensitive SEs, stream
suppression), and how-to-extend recipes — see **`docs/ARCHITECTURE.md`**. The
high-level shape:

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

## Testing workflow (WSL dev / Windows round-trip)

**All development is done in WSL; all SPSS round-trip tests are run by the user
on a Windows laptop that has SPSS + R but no Claude Code.** The user runs test
scripts, which emit result files, and pushes them back to the repo (typically on
a `windows-test-results` branch); Claude reviews them in WSL against the locked
reference and fixes issues here. Never assume an SPSS test can be run from WSL —
write a script for the user instead. Full protocol: `docs/TESTING.md`.

- **Tier A** (`validation/windows/run_selfcheck.sps` + `selfcheck.R`): runs the
  worker inside SPSS's R against the real `.sav` files and auto-writes
  `validation/windows/results/selfcheck_results.csv` (expected vs actual
  deviance/AIC/SBC). No extension install needed; objective pass/fail.
- **Tier B** (`validation/stats_gamlss_examples.sps`): the installed command
  end-to-end; visual Viewer checks recorded in `results/TIERB_NOTES.md`.
- All SPSS scripts use a `<<REPO>>` placeholder the user find/replaces.

## Development workflow

- **Worker unit test (WSL, no SPSS):** `Rscript validation/test_worker_local.R` mocks the SPSS R API (`spssdata.GetDataFromSPSS`, `spsspivottable.Display`, …) and runs `gamlssWorker()` against the rent reference + breadth smokes. Run this after any change to `src/STATS_GAMLSS.R`.
- **Fast inner loop in SPSS (no packaging):** prototype worker logic inside `BEGIN PROGRAM R. ... END PROGRAM.` with hard-coded args against a loaded `.sav` — iterate without rebuilding the bundle.
- **Install:** build the bundle (*Create Extension Bundle*) or load from `src/` via `SPSS_EXTENSIONS_PATH` — see `docs/INSTALL.md`. Command reference in `docs/USAGE.md`.
- **Install/test:** install the extension, then run `validation/stats_gamlss_examples.sps`.
- **Reproducibility harness:** `validation/gamlss_examples.Rmd` runs the analyses in raw R; the `.sps` runs the same via `STATS GAMLSS` on identical `.sav`/`.csv` data; `validation/COMPARE.md` records the side-by-side numbers/plots and tolerances. Four example types: simple distributional regression (`rent`/GA), growth/centiles (`abdom`/BCT), counts (`aids`/PO vs NBI), and model comparison/diagnostics (GAIC + worm plots).

## Version control conventions

Read `docs/templates/COMMIT_MESSAGE.md` and `docs/templates/PULL_REQUEST.md` before committing or opening a PR. Key rules:

- **Conventional Commits**: `type(scope): subject` — imperative, lowercase, ≤72 chars, no trailing period. The listed scopes are placeholders from another project; for this repo prefer omitting the scope (e.g. `docs:`, `feat:`) until real sub-projects exist.
- **No coding-agent signatures.** Do not append `Co-Authored-By: Claude …` or `🤖 Generated with [Claude Code]` to commits or PR bodies. (This overrides the default Claude Code trailer behaviour.)
- **Feature branches, not direct-to-`main`.** Land a tight, logical commit series; open a PR using the required Summary / Roster delta / Test plan sections.
