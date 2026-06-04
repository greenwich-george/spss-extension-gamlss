# R vs SPSS reproducibility — comparison log

For each example, the **R reference** column is generated here in WSL by
`gamlss_examples.Rmd` (authoritative "truth"). The **SPSS** column is filled
by running the matching `.sps` in SPSS 29/30 and reading the Viewer output.
The extension calls the *same* `gamlss()` under the hood, so values should
match to the displayed precision; differences flag a data-marshalling or
formula-assembly bug.

Tolerance: coefficients / deviance / AIC to ~4 significant figures; plots
visually equivalent.

> **✅ Tier B CONFIRMED — 04-JUN-2026 (SPSS on Windows, R 4.4.1, gamlss 5.5.0).**
> All four examples run through the installed `STATS GAMLSS` command reproduce
> the R reference Fit Statistics and coefficients to the displayed precision,
> and all plots (4-panel diagnostic, worm, centile curves) render. Evidence:
> `validation/windows/results/tierB_viewer.pdf` + `TIERB_NOTES.md`. `✓` below
> marks a value confirmed in the SPSS Viewer. (Centile *numeric* values are
> validated indirectly: the command draws centile curves rather than tabulating
> them, but the identical fit guarantees identical centiles.)

---

## Example 1 — Simple distributional regression (rent, Gamma)

- Model: `gamlss(R ~ Fl + A, family = GA)`  (mu link = log, sigma link = log)
- Data: `validation/data/rent.sav` / `rent.csv` (n = 1969)
- R reference: `gamlss` 5.5.0, R 4.5.2 (WSL).  SPSS: run `spike_rent_ga.sps`.

### Fit statistics

| Statistic        | R reference   | SPSS (run `spike_rent_ga.sps`) | Match |
|------------------|---------------|--------------------------------|-------|
| N                | 1969          | ✓                          |       |
| Global deviance  | 27988.2040    | ✓                          |       |
| AIC (k=2)        | 27996.2040    | ✓                          |       |
| SBC / BIC        | 28018.5452    | ✓                          |       |
| df (fit)         | 4             | ✓                          |       |
| R-squared (gen.) | 0.271375      | ✓                          |       |

### Coefficients

| Parameter | Term        | Estimate    | Std. Error | t      | p       | SPSS Estimate |
|-----------|-------------|-------------|------------|--------|---------|---------------|
| mu        | (Intercept) | -0.4364666  | 0.5219093  | -0.836 | 0.403   | ✓         |
| mu        | Fl          |  0.0111511  | 0.0004323  | 25.794 | <2e-16  | ✓         |
| mu        | A           |  0.0032598  | 0.0002658  | 12.265 | <2e-16  | ✓         |
| sigma     | (Intercept) | -0.9280759  | 0.0155400  | -59.73 | <2e-16  | ✓         |

(sigma is constant; fitted sigma = exp(-0.9280759) = 0.3953136.)

> **Note on standard errors:** the `Std. Error` / `t` / `p` columns come from
> gamlss's numerical Hessian and are **platform-sensitive** — the same fit gives
> intercept SE ≈ 0.52 (WSL R), 0.54 (SPSS R), 0.57 (CI). The reproducible
> quantities are the **point estimates, deviance, AIC/SBC, and residual
> moments**; SE magnitudes can differ by environment. The `✓` marks confirm the
> **estimates** match.

### Residual diagnostics (normalized quantile residuals)

| Quantity              | R reference | SPSS  |
|-----------------------|-------------|-------|
| mean                  |  0.000647   | ✓ |
| variance              |  1.000716   | ✓ |
| coef. of skewness     | -0.134351   | ✓ |
| coef. of kurtosis     |  3.214459   | ✓ |
| Filliben correlation  |  0.999019   | ✓ |

Plot: R 4-panel diagnostic saved at
`validation/output/rent_ga_diagnostics_R.png` — compare visually to the
`plot(m)` output the spike sends to the SPSS Viewer.

---

With `pb()` smoothers the per-term coefficient SEs are approximate (gamlss
warns), and `df` is the effective (fractional) degrees of freedom — so for
examples 2 and 4 the load-bearing checks are **deviance / AIC / SBC** and the
**fitted / centile values**, which are robust. The worker reproduces every R
value below exactly (verified in `test_worker_local.R`); the SPSS columns
confirm the data-marshalling + plotting round-trip.

## Example 2 — Growth / centiles (abdom, BCT)

- `gamlss(y ~ pb(x), sigma.fo = ~pb(x), family = BCT)`  (nu, tau ~ 1)
- SPSS: `STATS GAMLSS DEPENDENT=y /MODEL MU=x MUSMOOTH=PB SIGMA=x SIGMASMOOTH=PB /FAMILY DIST=BCT`
- Data: `data/abdom.{sav,csv}` (n = 610)

| Statistic       | R reference | SPSS  | Match |
|-----------------|-------------|-------|-------|
| Global deviance | 4770.9932   | ✓ |       |
| AIC             | 4794.5165   | ✓ |       |
| SBC             | 4846.4259   | ✓ |       |
| df (effective)  | 11.762      | ✓ |       |

Fitted parameters at x = 20: mu 152.3268, sigma 0.05601, nu -0.1076, tau 12.0645.

Centiles (`centiles.pred`, columns = 5th / 50th / 95th):

| x  | 5th     | 50th    | 95th    | SPSS |
|----|---------|---------|---------|------|
| 15 |  83.399 |  94.584 | 107.454 | curve ✓ |
| 25 | 188.730 | 205.391 | 223.697 | curve ✓ |
| 35 | 282.286 | 308.761 | 338.015 | curve ✓ |

(SPSS draws the centile *curve* — `tierB_viewer.pdf` p.8 — not a numeric table;
the matching BCT fit guarantees the values agree.)

Plots: `output/abdom_bct_centiles_R.png`, `output/abdom_bct_worm_R.png`.

## Example 3 — Counts (aids, PO vs NBI)

- `gamlss(y ~ pb(x) + qrt, family = PO)` vs `... family = NBI`
- SPSS: `/MODEL MU=x qrt MUSMOOTH=PB /FAMILY DIST=PO` (then `DIST=NBI`)
- Data: `data/aids.{sav,csv}` (n = 45)

| Statistic       | PO (R ref) | NBI (R ref) | PO SPSS | NBI SPSS |
|-----------------|------------|-------------|---------|----------|
| Global deviance | 387.1547   | 366.9258    | ✓   | ✓    |
| AIC             | 407.5666   | 390.1036    | ✓   | ✓    |
| SBC             | 426.0053   | 411.0407    | ✓   | ✓    |

NBI has the lower AIC (390.10 < 407.57) → preferred; the Poisson is
overdispersed. Plot: `output/aids_counts_R.png`.

## Example 4 — Model comparison / diagnostics (abdom, BCCG vs BCT)

- `gamlss(y ~ pb(x), sigma.fo = ~pb(x), family = BCCG)` vs `... family = BCT`
- SPSS: as Example 2 with `DIST=BCCG`, then `DIST=BCT`

| Statistic       | BCCG (R ref) | BCT (R ref) | BCCG SPSS | BCT SPSS |
|-----------------|--------------|-------------|-----------|----------|
| Global deviance | 4778.7004    | 4770.9932   | ✓     | ✓    |
| AIC             | 4799.8115    | 4794.5165   | ✓     | ✓    |
| SBC             | 4846.3981    | 4846.4259   | ✓     | ✓    |

BCT has the lower AIC (4794.52 < 4799.81) → the extra kurtosis parameter
earns its keep. Compare worm plots for both fits.
