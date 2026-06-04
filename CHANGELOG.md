# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com), and the project adheres to
[Semantic Versioning](https://semver.org).

## [1.0.0] — 2026-06-04

First public release: a syntax-driven `STATS GAMLSS` command, validated
end-to-end against R `gamlss` inside SPSS (Tier A 15/15 + Tier B PASS).

### Added
- **`STATS GAMLSS` command** — fit GAMLSS models on the active SPSS dataset,
  modelling mu / sigma / nu / tau with linear and `pb()` penalized-spline terms.
- **15 distribution families** — NO, GA, IG, LO, LOGNO, WEI, TF, BCCG, BCT,
  BCPE, PO, NBI, NBII, ZIP, ZINBI.
- **Output** — parameter-estimates and fit-statistics pivot tables (with a
  Converged flag), a residual-diagnostics table, and residual / worm / term /
  centile plots in the Viewer.
- **Save** fitted values and residuals to a new dataset.
- Validation harness (R reference + SPSS round-trip), worker unit test, and CI.
- Documentation (install, usage, testing, roadmap) and Apache-2.0 license.

### Known limitations
- No point-and-click dialog yet — use command syntax. Deferred; spec in
  [`docs/DIALOG.md`](docs/DIALOG.md).
- `SAVE` writes a new dataset (keyed by `GAMLSS_ID`) rather than appending to
  the active dataset.
- Standard errors are gamlss's Hessian-based values and can vary slightly by
  platform; point estimates, deviance, and AIC/SBC are exact.

See [`docs/ROADMAP.md`](docs/ROADMAP.md) for the post-1.0 backlog.

[1.0.0]: https://github.com/greenwich-george/spss-extension-gamlss/releases/tag/v1.0.0
