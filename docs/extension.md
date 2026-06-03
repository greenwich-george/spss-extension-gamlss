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

### Faster dev loop (skip packaging)

While iterating you don't need to rebuild the bundle each time. Install the
syntax spec once and source the R, then call `Run` — or just exercise the
worker directly as `validation/spike_rent_ga.sps` does with a `BEGIN PROGRAM R`
block.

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
