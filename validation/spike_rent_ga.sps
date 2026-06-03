* =====================================================================
* Phase-1 spike: GAMLSS  R ~ Fl + A  (Gamma family)  INSIDE SPSS.
*
* Purpose: prove the data -> gamlss -> SPSS Viewer round-trip on ONE
* hardcoded model, and confirm SPSS reproduces the R reference numbers
* recorded in validation/compare.md. This BEGIN PROGRAM R block is a
* stand-in for the future STATS GAMLSS worker (src/STATS_GAMLSS.R): it
* reads the ACTIVE dataset, fits gamlss(), and emits pivot tables + the
* residual-diagnostic plot.
*
* PREREQUISITES (see docs/install.md):
*   - SPSS Statistics 29/30 with the Integration Plug-in for R.
*   - gamlss installed into SPSS's bundled R (one-time).
*
* BEFORE RUNNING: Edit ▸ Replace every <<REPO>> with your clone path,
* forward slashes, e.g. C:/Users/george/spss-extension-gamlss
* =====================================================================.

* ---- 1. Load the identical input data the R reference used ----------.
GET FILE='<<REPO>>/validation/data/rent.sav'.
DATASET NAME rent.

* ---- 2. Fit GAMLSS on the ACTIVE dataset and show results ----------.
BEGIN PROGRAM R.
if (!requireNamespace("gamlss", quietly = TRUE))
  stop("gamlss is not installed in SPSS's R. See docs/install.md.")
suppressMessages(library(gamlss))

## Pull the active dataset (mirrors the future worker's data read).
dta <- spssdata.GetDataFromSPSS(c("R", "Fl", "A"), missingValueToNA = TRUE)

## Spike model: Gamma family, mu ~ Fl + A, sigma ~ 1 (default).
m <- gamlss(R ~ Fl + A, family = GA, data = dta, trace = FALSE)

## ---- Coefficient table (version-robust: coef() + vcov(), the same
## estimates/SEs summary.gamlss prints) -------------------------------.
est  <- c(coef(m, "mu"), coef(m, "sigma"))
se   <- sqrt(diag(vcov(m)))
tval <- est / se
pval <- 2 * pt(-abs(tval), df = m$df.residual)
param <- c(rep("mu", length(coef(m, "mu"))),
           rep("sigma", length(coef(m, "sigma"))))
coefs <- data.frame(Parameter = param, Term = names(est),
                    Estimate = round(est, 7), Std.Error = round(se, 7),
                    t = round(tval, 4), p = round(pval, 5),
                    row.names = NULL)

## ---- Fit statistics --------------------------------------------------.
fit <- data.frame(
  Statistic = c("N", "Global deviance", "AIC", "SBC (BIC)",
                "df (fit)", "R-squared"),
  Value = round(c(nobs(m), deviance(m), GAIC(m, k = 2),
                  GAIC(m, k = log(nobs(m))), m$df.fit, Rsq(m)), 6))

## ---- Emit to the SPSS Viewer ----------------------------------------.
spsspkg.StartProcedure("STATS GAMLSS (spike)")
spsspivottable.Display(coefs, title = "Parameter Estimates (GA: R ~ Fl + A)")
spsspivottable.Display(fit,   title = "Fit Statistics")
plot(m)            ## 4-panel residual diagnostics -> Viewer
wp(m)              ## worm plot -> Viewer
spsspkg.EndProcedure()
END PROGRAM.
