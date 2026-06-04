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
  /FAMILY   DIST = NO** | GA | IG | LO | LOGNO | WEI | TF | BCCG | BCT | BCPE | PO | NBI | NBII | ZIP | ZINBI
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

Deferred from v1 on purpose. Each item is tagged with a rough effort estimate
in person-days — **including** the full loop (R reference + worker unit test +
SPSS round-trip), which dominates the cost; coding alone is less. `S` ≤1 d,
`M` 1–2 d, `L` 2+ d.

The MVP's design makes some of this cheap: the worker resolves families
**dynamically** (`get(family)()`, `famObj$nopar`), so new families are a
one-line list change gated only by validation. Smoothers are the opposite —
`gamlss.buildTerms()` only knows `pb()`, so each new smoother is a small code
addition.

### Milestones & suggested ordering (cheap-high-value first)

**Milestone — "Broad" (the originally-scoped broad option, ≈ 1 week)**
1. **More families** `[S–M ~1.5–2 d]` — extend the `DIST` value list; cost is
   validating each reproduces R. A few need care (zero-inflated, response-constrained).
2. **Raw-formula passthrough** `[M ~1–1.5 d]` — *highest leverage per day*:
   one escape hatch unlocks interactions, `I(x^2)`, and any family/term.
3. **More smoothers** `cs`/`lo`/`fp`/`poly` `[M ~1.5 d]`, then `gamlss.add`
   `ga`/`ba` (extra dependency) `[S ~1 d]`.
4. **Weights & offsets** `[S ~0.5 d]`.

**Milestone — Feature-complete (the remainder, ≈ 3–4 weeks total)** — pull from
the themed list below as needed; much of it is specialist and worth doing only
when someone needs it.

### Model specification
- **Raw-formula passthrough** `[M ~1–1.5 d]` — *Broad #2.* Expert-mode escape
  hatch straight to `gamlss()`.
- **More smoothers** `[M ~1.5 d + S ~1 d]` — *Broad #3.* `cs`/`lo`/`fp`/`poly`,
  then `ga`/`ba`/`tr`/`nn` via `gamlss.add`.
- **Weights & offsets** `[S ~0.5 d]` — *Broad #4.*
- **Per-term smoother control** `[M–L ~1.5–2 d]` — choose the smoother per term;
  small syntax redesign.
- **Random / mixed effects** `[M ~1–1.5 d]` — `random()` / `re()` grouping terms.

### Distributions
- **Full family catalogue** `[S–M ~1.5–2 d]` — *Broad #1.* Add the next ~20–30
  common `gamlss.dist` families (ZIP/ZANBI, TF, GG, LOGNO, WEI, …); near-free
  code, validation-bound.
- **Custom link functions** per parameter `[M ~1–2 d]`.

### Prediction & growth references
- **Centile tables & `centiles.pred()`** `[M ~1 d]` — tabular centiles at
  user-specified x-values (today only the curve is drawn); plus `centiles.fan()`.
- **Automated LMS** `[M ~1 d]` — `lms()` one-call fitting + z-score/SDS save.
- **Predict on a new/held-out dataset** `[L ~2 d]` — `predictAll()` against a
  second SPSS dataset; write predicted mu/sigma/nu/tau back.

### Model selection & inference
- **Multi-model comparison table** `[M ~1 d]` — fit several models, emit a
  GAIC/BIC comparison pivot table.
- **Stepwise / search** `[M ~1–1.5 d]` — `stepGAIC()`, `find.hyper()`.
- **Richer inference** `[M ~1 d]` — confidence intervals, robust SEs, bootstrap.

### Output & UX
- **Suppress/format gamlss text dumps** `[S ~0.5 d]` — the residual-summary /
  "% below centile" console output (a TIERB_NOTES follow-up).
- **`gamlss.ggplots` backend** `[M ~1–1.5 d]` — ggplot2-based diagnostics.
- **Partial-residual term plots** & configurable plot sizing `[S ~0.5 d]`.
- **Persist the fitted model object** for reuse `[M ~1 d]`.
- **Internationalization** `[M ~1–2 d]` — real translations (`gtxt` is stubbed);
  mostly mechanical.

### Robustness & data handling
- **SAVE → active dataset** `[M ~1–1.5 d]` — append columns to the active
  dataset instead of a new keyed dataset (the fiddly append API).
- **Better missing-data handling** `[M–L ~1–2 d]` — pairwise / MI-aware.
- **Convergence diagnostics surfaced** `[S ~0.5–1 d]` — iteration history,
  restart strategies, clearer guidance.

### Engineering / distribution
- **Automated tests + CI** `[M ~1 d]` — run the worker unit test + golden-output
  comparison headlessly in CI.
- **Wider SPSS-version support** `[M ~1 d]` — validate on SPSS 28 (external R).
- **Public distribution** `[S ~0.5 d]` — GitHub release of the `.spe`; optional
  submission to the IBM SPSS extension hub.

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
