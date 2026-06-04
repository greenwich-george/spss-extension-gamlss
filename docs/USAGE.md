# Usage — the `STATS GAMLSS` command

Fit a GAMLSS model against the active SPSS dataset. See [INSTALL.md](INSTALL.md)
to get the command available first.

## Syntax

```
STATS GAMLSS DEPENDENT = yvar
  /MODEL    MU = varlist  [MUSMOOTH = NONE** | PB]
            SIGMA = varlist [SIGMASMOOTH = NONE** | PB]
            NU = varlist  [NUSMOOTH = NONE** | PB]
            TAU = varlist [TAUSMOOTH = NONE** | PB]
  /FAMILY   DIST = NO** | GA | IG | LO | LOGNO | WEI | TF | BCCG | BCT | BCPE
                  | PO | NBI | NBII | ZIP | ZINBI
  /OPTIONS  METHOD = RS** | CG | MIXED   NCYC = 20   MISSING = LISTWISE
  /OUTPUT   SUMMARY** FITSTATS** DIAGPLOT** WORMPLOT TERMPLOT CENTILES  (each YES/NO)
  /SAVE     FITTED = name  RESIDUALS = name  [DATASET = name]
```

`**` marks the default. Only `DEPENDENT` is required.

## Subcommands

- **`/MODEL`** — terms for each distribution parameter. `MU` is the location
  (e.g. mean), `SIGMA` scale, `NU`/`TAU` shape. Each takes a variable list;
  a parameter you don't list defaults to intercept-only. `…SMOOTH = PB` wraps
  the **continuous** terms of that parameter in `pb()` penalized B-splines
  (factor terms are left as-is).
- **`/FAMILY DIST`** — the distribution from `gamlss.dist`. Continuous: `NO`
  (normal), `GA` (gamma), `IG` (inverse Gaussian), `LO` (logistic), `LOGNO`
  (log-normal), `WEI` (Weibull), `TF` (t-family), `BCCG` (3-param),
  `BCT`/`BCPE` (4-param). Counts: `PO` (Poisson), `NBI`/`NBII` (negative
  binomial), `ZIP`/`ZINBI` (zero-inflated).
- **`/OPTIONS`** — `METHOD` is the fitting algorithm (`RS`, `CG`, or `MIXED`);
  `NCYC` the max iterations; `MISSING` is listwise.
- **`/OUTPUT`** — which results to show: parameter estimates; fit statistics
  (including a **Converged** flag); `DIAGPLOT` gives the 4-panel residual
  diagnostic **plus a residual-moments table** (mean, variance, skewness,
  kurtosis, Filliben correlation); plus worm plot, term plot, and centile curves.
- **`/SAVE`** — write fitted values / residuals out (see note below).

## Examples

```spss
* Simple distributional regression (gamma).
STATS GAMLSS DEPENDENT = R
  /MODEL   MU = Fl A
  /FAMILY  DIST = GA
  /OUTPUT  SUMMARY=YES FITSTATS=YES DIAGPLOT=YES WORMPLOT=YES.

* Growth-curve style: smooth mu and sigma, 4-parameter family, centiles.
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x  MUSMOOTH = PB  SIGMA = x  SIGMASMOOTH = PB
  /FAMILY  DIST = BCT
  /OUTPUT  CENTILES = YES WORMPLOT = YES
  /SAVE    FITTED = mu_fit  RESIDUALS = z_resid.

* Count model with a seasonal factor.
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x qrt  MUSMOOTH = PB
  /FAMILY  DIST = NBI.
```

More worked examples (with the matching `gamlss` R calls and expected numbers)
are in [`../validation/`](../validation): `stats_gamlss_examples.sps` and
[`../validation/COMPARE.md`](../validation/COMPARE.md).

## Notes

- A parameter's formula is only sent to `gamlss()` if the chosen family has that
  parameter — e.g. `SIGMA` is ignored for the 1-parameter `PO`, with a warning.
- `CENTILES` requires exactly one continuous predictor in `MU` (a `gamlss`
  restriction); otherwise it is skipped with a warning.
- With `pb()` smoothers, per-term standard errors are approximate (gamlss warns)
  and `df` is the effective (fractional) degrees of freedom.
- `SAVE` writes the requested columns plus a `GAMLSS_ID` case sequence to a
  **new dataset** (default name `GAMLSS_SAVE`); MATCH FILES back on `GAMLSS_ID`.
  It is skipped with a warning if listwise deletion dropped cases. (Appending
  columns to the active dataset is a planned enhancement — see
  [ROADMAP.md](ROADMAP.md).)
