# Contributing

Thanks for your interest in `spss-extension-gamlss`.

## Project layout

| Path | What |
|------|------|
| `src/` | The extension: `STATS_GAMLSS.xml` (syntax spec) + `STATS_GAMLSS.R` (worker). |
| `dialog/` | The custom dialog (`STATS_GAMLSS.spd`), once built. |
| `validation/` | R reference, SPSS test scripts, datasets, and the comparison log. |
| `docs/` | Install, usage, dialog spec, testing, roadmap. |

## Development setup

- **R** (any recent version) with `gamlss`, `gamlss.dist`, `gamlss.data` — for
  generating the reference numbers and running the worker unit test.
- **IBM SPSS Statistics 29/30** with the Integration Plug-in for R — to run the
  command for real. SPSS only runs on Windows/macOS, so the full round-trip is
  tested there; see [docs/TESTING.md](docs/TESTING.md).

## Workflow

1. Branch off `main` (`feat-…`, `fix-…`, `docs-…`); don't commit to `main`.
2. Make the change. The single source of behaviour is `src/STATS_GAMLSS.R`; the
   keyword names there must stay in sync with `src/STATS_GAMLSS.xml`. **Read
   [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) first** — it covers the internals,
   the non-obvious gotchas (keyword casing, gamlss scoping, platform-sensitive
   SEs), and how-to-extend recipes. Cutting a release? See
   [docs/RELEASING.md](docs/RELEASING.md).
3. **Test** (see below).
4. Open a PR. Follow the commit and PR conventions in
   [docs/templates/](docs/templates) — Conventional Commits, no coding-agent
   signatures, and the PR sections in
   [PULL_REQUEST.md](docs/templates/PULL_REQUEST.md).

## Testing

- **Worker unit test (R, no SPSS):** `Rscript validation/test_worker_local.R` —
  mocks the SPSS R API and checks the worker reproduces the reference values in
  [`validation/COMPARE.md`](validation/COMPARE.md). Run after any change to
  `src/STATS_GAMLSS.R`. CI (`.github/workflows/ci.yml`) runs it on every push/PR.
- **SPSS round-trip:** the Tier A / Tier B scripts in `validation/` and
  `validation/windows/`, per [docs/TESTING.md](docs/TESTING.md). Push results to
  a branch for review.

A change to the worker should keep the unit test green and, where it affects
behaviour, be confirmed in SPSS before merging.

## Reporting issues

Include your SPSS version, the R and `gamlss` versions in SPSS
(`BEGIN PROGRAM R. cat(R.version.string, as.character(packageVersion("gamlss"))) END PROGRAM.`),
the exact `STATS GAMLSS` syntax, and the Viewer output or error text.
