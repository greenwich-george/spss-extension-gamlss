* Encoding: UTF-8.
* =====================================================================
* TIER A -- automated self-check.  Run this whole file in SPSS.
*
* It reads each .sav through SPSS's R, fits via the STATS GAMLSS worker,
* and writes validation/windows/results/selfcheck_results.csv comparing
* deviance/AIC/SBC to the locked R reference. NO extension install needed
* -- only gamlss in SPSS's R (see docs/install.md).
*
* >>> BEFORE RUNNING: Edit ▸ Replace, replace EVERY <<REPO>> with your
* >>> clone path using FORWARD slashes, e.g.
* >>>     C:/Users/george/spss-extension-gamlss
* =====================================================================.

BEGIN PROGRAM R.
REPO <- "C:/Users/gf0021s/Dev/spss-extension-gamlss"
source(file.path(REPO, "validation", "windows", "selfcheck.R"))
END PROGRAM.

GET FILE='C:/Users/gf0021s/Dev/spss-extension-gamlss/validation/data/rent.sav'.
DATASET NAME rent.
BEGIN PROGRAM R.
run_case("ex1_rent_GA", dep = "R", mu = c("Fl", "A"), family = "GA")
END PROGRAM.

GET FILE='C:/Users/gf0021s/Dev/spss-extension-gamlss/validation/data/abdom.sav'.
DATASET NAME abdom.
BEGIN PROGRAM R.
run_case("ex2_abdom_BCT",  dep = "y", mu = "x", sigma = "x",
         musmooth = "PB", sigmasmooth = "PB", family = "BCT")
run_case("ex4_abdom_BCCG", dep = "y", mu = "x", sigma = "x",
         musmooth = "PB", sigmasmooth = "PB", family = "BCCG")
END PROGRAM.

GET FILE='C:/Users/gf0021s/Dev/spss-extension-gamlss/validation/data/aids.sav'.
DATASET NAME aids.
BEGIN PROGRAM R.
run_case("ex3_aids_PO",  dep = "y", mu = c("x", "qrt"), musmooth = "PB", family = "PO")
run_case("ex3_aids_NBI", dep = "y", mu = c("x", "qrt"), musmooth = "PB", family = "NBI")
END PROGRAM.

BEGIN PROGRAM R.
finish_report()
END PROGRAM.
