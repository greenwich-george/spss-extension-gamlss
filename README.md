# spss-extension-gamlss

[![CI](https://github.com/greenwich-george/spss-extension-gamlss/actions/workflows/ci.yml/badge.svg)](https://github.com/greenwich-george/spss-extension-gamlss/actions/workflows/ci.yml)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

An IBM SPSS Statistics extension that brings the R [`gamlss`](https://www.gamlss.com/)
package — **Generalized Additive Models for Location, Scale and Shape** — into
SPSS as a native `STATS GAMLSS` command. Fit flexible distributional regression
models against the active SPSS dataset, no R knowledge required.

GAMLSS generalizes GLMs by letting **every** parameter of the response
distribution (location, scale, and shape) depend on predictors, with optional
smooth terms — useful for skewed/heavy-tailed data, growth/centile curves,
overdispersed counts, and more.

📖 **[Documentation & install guide → greenwich-george.github.io/spss-extension-gamlss](https://greenwich-george.github.io/spss-extension-gamlss/)**

## Status

**MVP complete and validated end-to-end.** The command reproduces R `gamlss`
results exactly across four reference analyses (distributional regression,
growth centiles, count models, model comparison), confirmed in SPSS on Windows
(see [`validation/`](validation)). It is driven by command syntax; a
point-and-click dialog is a deferred, optional enhancement. The remaining step
is a packaged release — see [docs/ROADMAP.md](docs/ROADMAP.md).

## Features

- One `STATS GAMLSS` command driving `gamlss()` on the active dataset.
- Model **mu / sigma / nu / tau** separately, with linear terms and `pb()`
  penalized-spline smoothers.
- A curated set of distribution families (normal, gamma, inverse-Gaussian,
  logistic, Box-Cox Cole-Green / t / power-exponential, Poisson, negative
  binomial I & II).
- Output as SPSS pivot tables (parameter estimates, fit statistics) plus
  residual diagnostics, worm plots, term plots, and centile curves in the Viewer.
- Save fitted values and residuals back out.

## Requirements

- IBM SPSS Statistics **29 or 30** (or earlier with the Integration Plug-in for R).
- The `gamlss`, `gamlss.dist`, `gamlss.data` R packages in SPSS's R.

## Quick start

1. Install — see **[docs/INSTALL.md](docs/INSTALL.md)** (install `gamlss` into
   SPSS's R, then the extension).
2. Run:

   ```spss
   STATS GAMLSS DEPENDENT = y
     /MODEL   MU = x  MUSMOOTH = PB  SIGMA = x  SIGMASMOOTH = PB
     /FAMILY  DIST = BCT
     /OUTPUT  CENTILES = YES WORMPLOT = YES.
   ```

Full command reference: **[docs/USAGE.md](docs/USAGE.md)**.

## Documentation

See **[docs/](docs)** — installation, usage, the custom-dialog spec, the
validation workflow, and the roadmap.

## Validation

[`validation/`](validation) holds the R "truth" (`gamlss_examples.Rmd`), the
matching SPSS syntax, identical datasets, and the side-by-side comparison
([`COMPARE.md`](validation/COMPARE.md)). Every reference value is reproduced by
the command — verified both by a mocked-API unit test in R and by running inside
SPSS.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache License 2.0 — see [LICENSE](LICENSE). Copyright © 2026 George.

`gamlss` is © its authors and distributed separately under the GPL; this
extension calls it at runtime and does not include it.
