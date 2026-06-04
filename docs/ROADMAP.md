# Roadmap — SPSS extension for R `gamlss`

Source of truth for scope and phasing. The **MVP** is deliberately narrow so we
can prove R-vs-SPSS reproducibility before broadening. Everything intentionally
left out of the MVP is tracked in [Post-MVP backlog](#post-mvp-backlog) below so
it isn't forgotten — those items land **after the MVP is built and validated.**

## Goal

Let an IBM SPSS Statistics user fit a GAMLSS regression (Generalized Additive
Models for Location, Scale and Shape) against the active SPSS dataset via a
native `STATS GAMLSS` command, without writing R.

## Target environment

- SPSS Statistics **29/30** (ships R 4.2 + Integration Plug-in for R).
- `gamlss`, `gamlss.dist`, `gamlss.data` installed into SPSS's R library
  (not preinstalled — see [Risks](#risks)).

## Architecture

Pure-R SPSS extension (no Python). Three coupled artifacts whose command/keyword
names must stay in sync:

- `src/STATS_GAMLSS.xml` — syntax specification.
- `src/STATS_GAMLSS.R` — `Run(args)` → `spsspkg.Syntax`/`spsspkg.Template` →
  `spsspkg.processcmd(...)` → worker that reads data
  (`spssdata.GetDataFromSPSS`), fits `gamlss()`, and emits tables
  (`spsspivottable.Display`) + plots between
  `spsspkg.StartProcedure`/`EndProcedure`.
- `dialog/STATS_GAMLSS.spd` — optional Custom Dialog (deferred).

Packaged as `dist/STATS_GAMLSS.spe` (zip), installed via *Extensions ▸ Install
Local Extension Bundle*. Reference pattern: IBM's official `STATS_RELIMP`.

## MVP scope (v1 — what ships first)

Command shape:

```
STATS GAMLSS DEPENDENT = yvar
  /MODEL    MU = varlist [SMOOTH=NONE**|PB]  SIGMA = ...  NU = ...  TAU = ...
  /FAMILY   DIST = NO** | GA | IG | LO | BCCG | BCT | BCPE | PO | NBI | NBII
  /OPTIONS  METHOD = RS**|CG|MIXED   NCYC = 20   MISSING = LISTWISE
  /OUTPUT   SUMMARY** FITSTATS** DIAGPLOT** WORMPLOT TERMPLOT CENTILES
  /SAVE     FITTED(varname) RESIDUALS(varname)
```

In scope for v1:

- All four modelable parameters (mu / sigma / nu / tau), each a variable list.
- **Linear terms + `pb()`** penalized B-splines (per-parameter `SMOOTH` toggle).
- ~10 curated families spanning continuous + count cases.
- Core output: parameter-estimate tables, fit statistics (deviance, AIC, SBC via
  `GAIC(k=log n)`, `Rsq`), 4-panel residual diagnostics, worm plot, term plot,
  centiles (single-continuous-predictor only).
- Save fitted values / normalized quantile residuals back to the dataset.

## Phasing

| Phase | Deliverable |
|-------|-------------|
| ✅ 0 — Docs | `CLAUDE.md`, `ROADMAP.md`, commit/PR templates committed and merged. |
| ✅ 1 — Spike | Worker logic in `BEGIN PROGRAM R` for one example (rent/GA); prove data→gamlss→Viewer round-trip matches R. |
| ✅ 2 — Extension | `STATS_GAMLSS.xml` + `.R` with full MVP keyword set; package + install. |
| ✅ 3 — Validate | All four examples reproduced in SPSS (Tier A 15/15 + Tier B PASS, R 4.4.1); see `validation/windows/results/`. |
| 5 — Ship | README/install docs, license, release `.spe`. (docs done; release `.spe` remaining.) |
| ⏸️ Deferred — Dialog | Build `STATS_GAMLSS.spd` per `docs/DIALOG.md`. Optional; the command is fully usable via syntax. Parked. |

## Validation harness

For each of four analysis types, run the same data through raw R `gamlss`
(`validation/gamlss_examples.Rmd`) and `STATS GAMLSS`
(`validation/stats_gamlss_examples.sps`) on identical `.sav`/`.csv` exports,
then diff in `validation/COMPARE.md` (coeffs/deviance/AIC ≈ 4 sig figs; plots
visually equivalent):

1. Simple distributional regression — `rent`, `R ~ Fl + A`, GA.
2. Growth / centiles — `abdom`, `y ~ pb(x)`, `sigma.fo=~pb(x)`, BCT.
3. Count — `aids`, `y ~ pb(x)+qrt`, PO vs NBI.
4. Model comparison / diagnostics — `abdom`, BCCG vs BCT, GAIC + worm plots.

---

## Post-MVP backlog

Deferred from v1 on purpose. Revisit **only after the MVP is built and the four
validation examples reproduce R.** Roughly priority-ordered within each theme.

### Model specification
- **Raw-formula passthrough** — let advanced users type an R formula / family
  string passed straight to `gamlss()` (an "expert mode" escape hatch).
- **Per-term smoother control** — choose the smoother per term, not just a
  per-parameter `SMOOTH` toggle.
- **More smoothers** — `cs()` (cubic splines), `lo()` (loess), `fp()`
  (fractional polynomials), and `gamlss.add` terms `ga()`/`ba()` (mgcv),
  `tr()` (trees), `nn()` (neural nets).
- **Random / mixed effects** — `random()` / `re()` grouping terms.
- **Weights & offsets** — observation weights and offset terms.

### Distributions
- **Full family catalogue** — expose more of `gamlss.dist`'s 100+ families
  (zero-inflated/adjusted counts ZIP/ZANBI, truncated, censored/survival,
  mixtures), with guidance on parameter counts and links.
- **Custom link functions** per parameter.

### Prediction & growth references
- **Predict on a new/held-out dataset** — `predict()` / `predictAll()` against a
  second SPSS dataset; write predicted mu/sigma/nu/tau back.
- **Centile tables & `centiles.pred()`** — tabular centile output and centiles
  at user-specified x-values, plus `centiles.fan()` fan charts.
- **Automated LMS** — `lms()` one-call growth-reference fitting and z-score /
  SDS conversion saved back to the dataset.

### Model selection & inference
- **Stepwise / search** — `stepGAIC()`, `find.hyper()` for term and
  hyper-parameter selection.
- **Multi-model comparison table** — fit several models and emit a GAIC/BIC
  comparison pivot table across them.
- **Richer inference** — confidence intervals, `vcov`, robust standard errors,
  bootstrap.

### Output & UX
- **`gamlss.ggplots` backend** — modern ggplot2-based diagnostics as an option.
- **Partial-residual term plots** and configurable plot sizing/themes.
- **Persist the fitted model object** for reuse across procedures.
- **Internationalization** — translated output strings beyond English.

### Robustness & data handling
- **Better missing-data handling** — pairwise / multiple-imputation aware paths
  beyond listwise.
- **Convergence diagnostics surfaced** — iteration history, restart strategies,
  clearer non-convergence guidance.

### Engineering / distribution
- **Automated tests + CI** — headless R checks of the worker logic and a
  golden-output comparison harness run in CI.
- **Wider SPSS-version support** — validate on SPSS 28 (external R config).
- **Public distribution** — GitHub release of the `.spe` and submission to the
  IBM SPSS extension hub.

---

## Risks

- **`gamlss` not preinstalled in SPSS's R** — must be installed into the
  SPSS-managed R library; locked-down corporate installs may block CRAN
  (mitigation: offline package install). Most likely setup blocker.
- **`centiles()` single-predictor restriction** — enforce + warn rather than
  letting R error opaquely.
- **Factor/contrasts parity** — categorical marshalling is the most bug-prone
  path; example 1 exercises it deliberately.
- **Non-convergence** — surface `gamlss` warnings as readable SPSS warnings.
- **Plot fidelity** — confirm multi-panel `plot.gamlss` / `wp()` render fully in
  the Viewer (device sizing).
