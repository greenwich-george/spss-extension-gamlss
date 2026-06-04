# Local unit test for the STATS GAMLSS worker, with the SPSS R API mocked.
# Runs in plain R (WSL) so we can verify the worker's fitting + table logic
# reproduces the reference numbers BEFORE testing inside SPSS on Windows.
#
#   Rscript validation/test_worker_local.R
#
# It does NOT exercise the SPSS plumbing (parsing, Viewer rendering) -- only
# that gamlssWorker() builds formulas, fits gamlss, and tabulates correctly.

try(.libPaths(c("~/Rlib", .libPaths())), silent = TRUE)
suppressMessages(library(gamlss))

# ---- Mock the SPSS R API in the global environment --------------------
TABLES <- list(); SAVED <- NULL; DSET <- "rent"
spssdata.GetDataFromSPSS <- function(variables, ...) {
    data(list = DSET, package = "gamlss.data")
    get(DSET)[, variables, drop = FALSE]
}
spsspkg.StartProcedure <- function(...) invisible(NULL)
spsspkg.EndProcedure   <- function(...) invisible(NULL)
spsspivottable.Display <- function(df, title = "", ...) {
    TABLES[[title]] <<- df
    cat("\n== ", title, " ==\n", sep = ""); print(df)
}
spssdictionary.CreateSPSSDictionary <- function(...) list(...)
spssdictionary.SetDictionaryToSPSS  <- function(name, dict) invisible(NULL)
spssdictionary.EndDataStep          <- function(...) invisible(NULL)
spssdata.SetDataToSPSS              <- function(name, df) SAVED <<- df

source("src/STATS_GAMLSS.R")

# ---- Run the worker: rent, Gamma, R ~ Fl + A --------------------------
m <- gamlssWorker(dependent = "R", mu = c("Fl", "A"), family = "GA",
                  plotdiag = FALSE, savefitted = "mu_fit", saveresid = "resid")

# ---- Assertions vs Phase-1 reference (validation/COMPARE.md) ----------
coef <- TABLES[["Parameter Estimates"]]
fit  <- TABLES[["Fit Statistics"]]
getc <- function(par, term, col)
    coef[coef$Parameter == par & coef$Term == term, col]
getf <- function(stat) fit$Value[fit$Statistic == stat]

chk <- function(label, got, want, tol = 1e-4) {
    ok <- isTRUE(all.equal(as.numeric(got), want, tolerance = tol))
    cat(sprintf("  [%s] %-28s got=%s want=%s\n",
                if (ok) "PASS" else "FAIL", label, format(got), format(want)))
    if (!ok) FAILED <<- TRUE
}
FAILED <- FALSE
cat("\n---- assertions ----\n")
chk("mu (Intercept) est", getc("mu", "(Intercept)", "Estimate"), -0.4364666)
chk("mu Fl est",          getc("mu", "Fl", "Estimate"),           0.0111511)
chk("mu A est",           getc("mu", "A", "Estimate"),            0.0032598)
# vcov-derived SEs are gamlss-version-specific (the Hessian computation has
# changed across releases). Check structure always; pin exact values only on
# the 5.5.0 reference.
ses <- coef$Std.Error
if (all(is.finite(ses)) && all(ses > 0) && length(ses) == 4L) {
    cat("  [PASS] SEs finite/positive/aligned (4)\n")
} else {
    cat("  [FAIL] SE structure\n"); FAILED <- TRUE
}
if (as.character(packageVersion("gamlss")) == "5.5.0") {
    chk("mu Fl SE (5.5.0)",          getc("mu", "Fl", "Std.Error"),          0.0004323, 1e-5)
    chk("mu (Intercept) SE (5.5.0)", getc("mu", "(Intercept)", "Std.Error"), 0.5219093, 1e-3)
} else {
    cat("  [skip] exact SE values (gamlss",
        as.character(packageVersion("gamlss")), "!= 5.5.0)\n")
}
chk("sigma (Intercept)",  getc("sigma", "(Intercept)", "Estimate"), -0.9280759)
chk("global deviance",    getf("Global deviance"), 27988.2040, 1e-2)
chk("AIC",                getf("AIC"),             27996.2040, 1e-2)
chk("SBC",                getf("SBC (BIC)"),       28018.5452, 1e-2)

cat("\n---- SAVE ----\n")
chk("saved rows", nrow(SAVED), 1969, 0)
cat("  saved columns:", paste(names(SAVED), collapse = ", "), "\n")

# ---- Breadth smokes: exercise paths example 1 doesn't cover -----------
cat("\n---- breadth smokes ----\n")
smoke <- function(label, expr) {
    ok <- tryCatch({ expr; TRUE },
                   error = function(e) { cat("       ", conditionMessage(e), "\n"); FALSE })
    cat(sprintf("  [%s] %s\n", if (ok) "PASS" else "FAIL", label))
    if (!ok) FAILED <<- TRUE
}
smoke("BCT 4-param + pb() smoothers (abdom)", {
    DSET <<- "abdom"
    mm <- gamlssWorker("y", mu = "x", sigma = "x", musmooth = "PB",
                       sigmasmooth = "PB", family = "BCT", plotdiag = FALSE)
    stopifnot(identical(mm$parameters, c("mu", "sigma", "nu", "tau")))
})
smoke("NBI counts (aids)", {
    DSET <<- "aids"
    gamlssWorker("y", mu = c("x", "qrt"), family = "NBI", plotdiag = FALSE)
})
smoke("GA + factor predictor (rent loc)", {
    DSET <<- "rent"
    mm <- gamlssWorker("R", mu = c("Fl", "loc"), family = "GA", plotdiag = FALSE)
    stopifnot(all(c("loc2", "loc3") %in% TABLES[["Parameter Estimates"]]$Term))
})

# ---- Residual diagnostics table (from the ex1 GA model) + convergence -
cat("\n---- residual diagnostics + convergence ----\n")
rt <- gamlss.residTable(m)
getr <- function(s) rt$Value[rt$Statistic == s]
chk("resid mean",     getr("Mean"),                  0.000647, 1e-4)
chk("resid variance", getr("Variance"),              1.000716, 1e-4)
chk("resid skewness", getr("Coef. of skewness"),    -0.134351, 1e-3)
chk("resid kurtosis", getr("Coef. of kurtosis"),     3.214459, 1e-3)
chk("resid Filliben", getr("Filliben correlation"),  0.999019, 1e-5)
if (identical(getf("Converged"), "Yes")) cat("  [PASS] converged = Yes\n") else {
    cat("  [FAIL] converged\n"); FAILED <- TRUE }

# ---- New families reproduce a raw-R reference deviance ----------------
cat("\n---- new families ----\n")
famchk <- function(label, dep, mu, smooth, family, dset, refdev) {
    DSET <<- dset
    mm <- gamlssWorker(dep, mu = mu, musmooth = smooth, family = family, plotdiag = FALSE)
    chk(label, deviance(mm), refdev, 1e-3)
}
famchk("LOGNO (rent)",  "R", c("Fl", "A"),  "NONE", "LOGNO", "rent", 28078.23)
famchk("WEI (rent)",    "R", c("Fl", "A"),  "NONE", "WEI",   "rent", 28048.89)
famchk("TF (rent)",     "R", c("Fl", "A"),  "NONE", "TF",    "rent", 28268.35)
famchk("ZIP (aids)",    "y", c("x", "qrt"), "PB",   "ZIP",   "aids",   375.93)
famchk("ZINBI (aids)",  "y", c("x", "qrt"), "PB",   "ZINBI", "aids",   492.63)

cat(if (FAILED) "\nRESULT: FAIL\n" else "\nRESULT: PASS\n")
quit(status = if (FAILED) 1 else 0)
