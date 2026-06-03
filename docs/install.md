# Installing & running the GAMLSS spike in SPSS

These steps set up the SPSS side so you can run `validation/spike_rent_ga.sps`
and compare its output to the R reference in `validation/compare.md`.

## Prerequisites

- **IBM SPSS Statistics 29 or 30** (ships R 4.2 + the Integration Plug-in for R).
- Verify the R plug-in is present: *Extensions ▸ Extension Hub* opens, and a
  trivial `BEGIN PROGRAM R. cat("ok\n") END PROGRAM.` runs without
  "R back end not available".

## 1. Install gamlss into SPSS's bundled R (one-time)

SPSS's R is **separate** from any system R. Install the packages into it from
inside SPSS so they land in the right library:

```spss
BEGIN PROGRAM R.
install.packages(
  c("gamlss", "gamlss.dist", "gamlss.data"),
  repos = "https://cloud.r-project.org")
library(gamlss)
cat("gamlss", as.character(packageVersion("gamlss")), "loaded\n")
END PROGRAM.
```

Notes:
- Needs internet access. On locked-down/corporate machines that block CRAN,
  download the package binaries on a connected machine and
  `install.packages("pkg.zip", repos = NULL)` from a local path instead.
- `gamlss` pulls `gamlss.dist`, `gamlss.data`, `nlme`, `MASS`, `survival`.
- Run once per SPSS/R installation; persists afterwards.

## 2. Run the spike

1. Open `validation/spike_rent_ga.sps` in SPSS.
2. Edit the `GET FILE='...'` path to your clone's
   `validation/data/rent.sav`.
3. Run all. Expect in the Viewer: a **Parameter Estimates** table, a **Fit
   Statistics** table, the 4-panel residual diagnostic plot, and a worm plot.

## 3. Compare to the R reference

Open `validation/compare.md` and fill the SPSS column from the Viewer output.
Values should match the R reference to the shown precision (coefficients /
deviance / AIC to ~4 sig figs). A mismatch points at data marshalling
(`spssdata.GetDataFromSPSS`) or formula assembly — not at gamlss itself, since
both sides call the same fitter.

## Troubleshooting

- **"gamlss is not installed in SPSS's R"** — step 1 didn't target SPSS's R;
  re-run it from *inside* SPSS via `BEGIN PROGRAM R`, not system R.
- **`spssdata.GetDataFromSPSS` not found** — the R Integration Plug-in isn't
  active; check the SPSS installation / *Extensions* menu.
- **Plot is blank or clipped** — resize the Viewer R-graphic, or wrap the plot
  in an explicit device size; noted as a known risk in `docs/ROADMAP.md`.
