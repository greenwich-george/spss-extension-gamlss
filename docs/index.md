---
title: STATS GAMLSS for SPSS
---

Bring **GAMLSS** — Generalized Additive Models for Location, Scale and Shape —
into IBM SPSS Statistics. `STATS GAMLSS` runs the R
[`gamlss`](https://www.gamlss.com/) package on your active dataset through a
single SPSS command. No R knowledge required.

GAMLSS generalizes ordinary regression by letting **every** parameter of the
response distribution — its location, scale, *and* shape — depend on predictors,
with optional smooth curves. That makes it a natural fit for skewed or
heavy-tailed outcomes, growth and centile charts, and overdispersed counts.

[Download the extension (.spe)](https://github.com/greenwich-george/spss-extension-gamlss/releases/latest/download/STATS_GAMLSS.spe){: .btn }
&nbsp;
[Source on GitHub](https://github.com/greenwich-george/spss-extension-gamlss){: .btn }

---

## Install in 3 steps

1. **Get the bundle** — download
   [`STATS_GAMLSS.spe`](https://github.com/greenwich-george/spss-extension-gamlss/releases/latest/download/STATS_GAMLSS.spe)
   and, in SPSS, choose *Extensions ▸ Install Local Extension Bundle…*.
2. **Add gamlss to SPSS's R** — once, paste this into a syntax window and run:

   ```spss
   BEGIN PROGRAM R.
   install.packages(c("gamlss", "gamlss.dist", "gamlss.data"),
                    repos = "https://cloud.r-project.org")
   END PROGRAM.
   ```

3. **You're ready.** Open a syntax window and run `STATS GAMLSS`.

Need SPSS 29 or 30 (with the Integration Plug-in for R). Full details and
troubleshooting in the
[installation guide](https://github.com/greenwich-george/spss-extension-gamlss/blob/main/docs/INSTALL.md).

---

## Your first model

Fit a gamma regression of rent on floor space and year of construction:

```spss
STATS GAMLSS DEPENDENT = R
  /MODEL   MU = Fl A
  /FAMILY  DIST = GA
  /OUTPUT  SUMMARY=YES FITSTATS=YES DIAGPLOT=YES.
```

**What you'll see in the Viewer** — parameter estimates and fit statistics as
standard SPSS pivot tables:

![SPSS Parameter Estimates and Fit Statistics tables](assets/spss-tables.png)

…plus a four-panel residual diagnostic plot:

![Residual diagnostic plot](assets/diagnostic-plot.png)

---

## Growth curves & centiles

Smooth the location and scale with penalized splines and request centile curves
— the classic GAMLSS growth-reference use case:

```spss
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x  MUSMOOTH = PB  SIGMA = x  SIGMASMOOTH = PB
  /FAMILY  DIST = BCT
  /OUTPUT  CENTILES = YES WORMPLOT = YES.
```

![Centile curves](assets/centiles-plot.png)

---

## What's supported

- Model **location, scale, and two shape parameters** separately, with linear
  terms and `pb()` penalized-spline smoothers.
- **15 distribution families** — normal, gamma, inverse-Gaussian, logistic,
  log-normal, Weibull, t, Box-Cox (Cole-Green / t / power-exponential), Poisson,
  negative binomial (I & II), and zero-inflated Poisson / negative binomial.
- Parameter-estimate and fit-statistic tables, residual diagnostics, worm
  plots, term plots, and centile curves.
- Save fitted values and residuals back out.

See the full
[command reference](https://github.com/greenwich-george/spss-extension-gamlss/blob/main/docs/USAGE.md)
for every subcommand and keyword.

---

<small>Open-source under the Apache-2.0 license. `gamlss` is © its authors and
distributed separately under the GPL; this extension calls it at runtime.</small>
