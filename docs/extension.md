# Building, installing & running the STATS GAMLSS command

The extension is two source files in `src/`:

- `STATS_GAMLSS.xml` — the command syntax specification.
- `STATS_GAMLSS.R` — `Run(args)` + the worker that wraps `gamlss()`.

The worker logic is unit-tested in WSL with the SPSS API mocked
(`validation/test_worker_local.R`); the steps below build it into an
installable SPSS bundle and run it for real. **All of this happens in SPSS on
Windows** (per the agreed workflow).

## Prerequisites

- SPSS Statistics 29/30 with the Integration Plug-in for R.
- `gamlss` installed into SPSS's R — see [`install.md`](install.md).

## Build the `.spe` bundle

A `.spe` is produced by SPSS's own packager, which also records the
name/version/author/summary metadata an installable bundle needs. (For that
reason the bundle is **not** committed here — only the sources are.)

1. *Extensions ▸ Create Extension Bundle…*
2. Fill in: Name `STATS GAMLSS`, a version, summary, your name.
3. **Required files:** add `src/STATS_GAMLSS.xml` and `src/STATS_GAMLSS.R`.
4. **Required R packages:** list `gamlss` (pulls `gamlss.dist`, `gamlss.data`).
5. Save as `dist/STATS_GAMLSS.spe`.

## Install

*Extensions ▸ Install Local Extension Bundle…* → pick `STATS_GAMLSS.spe`.
The `STATS GAMLSS` command is then available in syntax.

### Faster dev loop (no repackaging) — recommended while iterating

Rebuilding the `.spe` for every code change is tedious. Instead, point SPSS at
the repo's `src/` directly so it loads the command from there:

1. Set the OS environment variable **`SPSS_EXTENSIONS_PATH`** to your clone's
   `src` folder, e.g. `C:\Users\george\spss-extension-gamlss\src`
   (Windows: *Settings ▸ Edit environment variables for your account*; multiple
   paths are `;`-separated).
2. **Restart SPSS.** It scans that folder, finds `STATS_GAMLSS.xml`, and
   registers `STATS GAMLSS`.

After that, the iteration loop is just: Claude pushes a fix → you `git pull` →
**restart SPSS** (so it re-reads the updated `STATS_GAMLSS.R`) → re-run. No
Create Extension Bundle, no reinstall.

(If for any reason the command doesn't register this way on your version, fall
back to the Build + Install steps above.) The `.spe` is only needed for final
distribution (Phase 5).

## Run — example syntax

```spss
* Example 1 equivalent (matches validation/compare.md).
GET FILE='...\validation\data\rent.sav'.

STATS GAMLSS DEPENDENT = R
  /MODEL   MU = Fl A
  /FAMILY  DIST = GA
  /OUTPUT  SUMMARY=YES FITSTATS=YES DIAGPLOT=YES WORMPLOT=YES.

* Growth-curve style: smooth mu and sigma, 4-parameter family.
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x  MUSMOOTH = PB  SIGMA = x  SIGMASMOOTH = PB
  /FAMILY  DIST = BCT
  /OUTPUT  CENTILES = YES WORMPLOT = YES
  /SAVE    FITTED = mu_fit  RESIDUALS = z_resid.
```

## Command reference (v1)

```
STATS GAMLSS DEPENDENT = yvar
  /MODEL    MU = varlist  [MUSMOOTH = NONE** | PB]
            SIGMA = varlist [SIGMASMOOTH = NONE** | PB]
            NU = varlist  [NUSMOOTH = ...]   TAU = varlist [TAUSMOOTH = ...]
  /FAMILY   DIST = NO** | GA | IG | LO | BCCG | BCT | BCPE | PO | NBI | NBII
  /OPTIONS  METHOD = RS** | CG | MIXED   NCYC = 20   MISSING = LISTWISE
  /OUTPUT   SUMMARY** FITSTATS** DIAGPLOT** WORMPLOT TERMPLOT CENTILES   (each YES/NO)
  /SAVE     FITTED = name  RESIDUALS = name  [DATASET = name]
```

Notes:
- `SMOOTH = PB` wraps the **continuous** terms of that parameter in `pb()`
  (penalized B-splines); factor terms are left as-is.
- A parameter's formula is only sent to `gamlss()` if the chosen family has
  that parameter (e.g. `SIGMA` is ignored for the 1-parameter `PO`, with a
  warning).
- `CENTILES` requires exactly one continuous predictor in `MU` (a `gamlss`
  restriction); otherwise it is skipped with a warning.
- `SAVE` writes the requested columns plus a `GAMLSS_ID` case sequence to a
  **new dataset** (default name `GAMLSS_SAVE`); MATCH FILES back on
  `GAMLSS_ID`. Skipped (with a warning) if listwise deletion dropped cases.
  Appending columns to the active dataset is a post-MVP item (see ROADMAP).
