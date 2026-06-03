# R vs SPSS reproducibility — comparison log

For each example, the **R reference** column is generated here in WSL by
`gamlss_examples.Rmd` (authoritative "truth"). The **SPSS** column is filled
by running the matching `.sps` in SPSS 29/30 and reading the Viewer output.
The extension calls the *same* `gamlss()` under the hood, so values should
match to the displayed precision; differences flag a data-marshalling or
formula-assembly bug.

Tolerance: coefficients / deviance / AIC to ~4 significant figures; plots
visually equivalent.

---

## Example 1 — Simple distributional regression (rent, Gamma)

- Model: `gamlss(R ~ Fl + A, family = GA)`  (mu link = log, sigma link = log)
- Data: `validation/data/rent.sav` / `rent.csv` (n = 1969)
- R reference: `gamlss` 5.5.0, R 4.5.2 (WSL).  SPSS: run `spike_rent_ga.sps`.

### Fit statistics

| Statistic        | R reference   | SPSS (run `spike_rent_ga.sps`) | Match |
|------------------|---------------|--------------------------------|-------|
| N                | 1969          | _TBD_                          |       |
| Global deviance  | 27988.2040    | _TBD_                          |       |
| AIC (k=2)        | 27996.2040    | _TBD_                          |       |
| SBC / BIC        | 28018.5452    | _TBD_                          |       |
| df (fit)         | 4             | _TBD_                          |       |
| R-squared (gen.) | 0.271375      | _TBD_                          |       |

### Coefficients

| Parameter | Term        | Estimate    | Std. Error | t      | p       | SPSS Estimate |
|-----------|-------------|-------------|------------|--------|---------|---------------|
| mu        | (Intercept) | -0.4364666  | 0.5219093  | -0.836 | 0.403   | _TBD_         |
| mu        | Fl          |  0.0111511  | 0.0004323  | 25.794 | <2e-16  | _TBD_         |
| mu        | A           |  0.0032598  | 0.0002658  | 12.265 | <2e-16  | _TBD_         |
| sigma     | (Intercept) | -0.9280759  | 0.0155400  | -59.73 | <2e-16  | _TBD_         |

(sigma is constant; fitted sigma = exp(-0.9280759) = 0.3953136.)

### Residual diagnostics (normalized quantile residuals)

| Quantity              | R reference | SPSS  |
|-----------------------|-------------|-------|
| mean                  |  0.000647   | _TBD_ |
| variance              |  1.000716   | _TBD_ |
| coef. of skewness     | -0.134351   | _TBD_ |
| coef. of kurtosis     |  3.214459   | _TBD_ |
| Filliben correlation  |  0.999019   | _TBD_ |

Plot: R 4-panel diagnostic saved at
`validation/output/rent_ga_diagnostics_R.png` — compare visually to the
`plot(m)` output the spike sends to the SPSS Viewer.

---

## Example 2 — Growth / centiles (abdom, BCT)  — _Phase 3_

`gamlss(y ~ pb(x), sigma.fo = ~pb(x), family = BCT, data = abdom)` — centile
curves + worm plot. Reference & SPSS rows to be added in Phase 3.

## Example 3 — Counts (aids, PO vs NBI)  — _Phase 3_

`gamlss(y ~ pb(x) + qrt, family = PO)` vs `... family = NBI` — fitted curve,
overdispersion, GAIC comparison.

## Example 4 — Model comparison / diagnostics (abdom, BCCG vs BCT)  — _Phase 3_

Compare `GAIC()` across families; worm-plot fidelity.
