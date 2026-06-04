# Tier B results — full STATS GAMLSS command

Environment: SPSS on Windows · R in SPSS **4.4.1** · gamlss **5.5.0** · date **04-JUN-2026**
(Reviewed from `tierB_viewer.pdf`, 15 pages.)

**Result: PASS.** `STATS GAMLSS` installed, parsed, and ran all four examples
end to end. Every Fit-Statistics table matches the R reference in
`compare.md` to the displayed precision, and all plots rendered.

| Example | Tables match compare.md? | Plots render? | Notes |
|---------|--------------------------|---------------|-------|
| 1 rent / GA            | YES — dev 27988.2040, AIC 27996.2040, SBC 28018.5452; Fl .011, A .003 | YES | 4-panel diagnostic + worm plot |
| 2 abdom / BCT centiles | YES — dev 4770.9932, AIC 4794.5165, SBC 4846.4259 | YES | 4-panel + worm + **centile curves**; SEs populated (vcov OK) |
| 3 aids / PO            | YES — dev 387.1547, AIC 407.5666, SBC 426.0053 | YES | qrt2/qrt3/qrt4 factor dummies correct |
| 3 aids / NBI           | YES — dev 366.9258, AIC 390.1036, SBC 411.0407 | YES | AIC 390.10 < PO 407.57 → NBI preferred (as expected) |
| 4 abdom / BCCG         | YES — dev 4778.7004, AIC 4799.8115, SBC 4846.3981 | YES | AIC 4799.81 > BCT 4794.52 → BCT preferred (as expected) |

Did `STATS GAMLSS` install and parse without error? **YES** (after the keyword
case fix). No red errors in the Viewer log; the singular-Hessian noise is gone.

## Minor cosmetic follow-ups (not failures)

- **`df (fit)` shows full float precision** in Fit Statistics (e.g.
  `11.7616239191781`, `10.2059627907061`). Round to ~3 dp for display.
- Each R graphic is preceded by SPSS's automatic **"RGraphic / Notes"** table —
  standard SPSS behaviour, but could be quieted for a tidier Viewer.
- gamlss prints text summaries (`Summary of the Quantile Residuals`,
  `% of cases below … centile`) to the output from `wp()`/`centiles()`. Harmless
  and informative, but we may want to suppress or format these later.
