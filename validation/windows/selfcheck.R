# =====================================================================
# Tier-A self-check, run INSIDE SPSS's R (via run_selfcheck.sps).
#
# Exercises the real risk surface -- reading each .sav through the SPSS R
# API (spssdata.GetDataFromSPSS) and fitting via the actual worker -- but
# captures the worker's output tables instead of sending them to the
# Viewer, and compares deviance/AIC/SBC to the locked R reference in
# validation/compare.md. Writes validation/windows/results/
# selfcheck_results.csv (expected vs actual vs pass) for pushing back.
#
# Requires only: gamlss installed in SPSS's R. No extension install.
# `REPO` must be set by the caller (run_selfcheck.sps) before sourcing.
# =====================================================================

# ---- Shadow the Viewer output functions to capture, not render -------
.CAP <- new.env()
spsspkg.StartProcedure <- function(...) invisible(NULL)
spsspkg.EndProcedure   <- function(...) invisible(NULL)
spsspivottable.Display <- function(df, title = "", ...) assign(title, df, envir = .CAP)
# NB: spssdata.GetDataFromSPSS is left REAL -- we want the genuine .sav read.
# Stub the SAVE plumbing so a stray SAVE can't error (not used here).
spssdictionary.CreateSPSSDictionary <- function(...) list(...)
spssdictionary.SetDictionaryToSPSS  <- function(...) invisible(NULL)
spssdictionary.EndDataStep          <- function(...) invisible(NULL)
spssdata.SetDataToSPSS              <- function(...) invisible(NULL)

source(file.path(REPO, "src", "STATS_GAMLSS.R"))

# ---- Locked R reference (validation/compare.md) ----------------------
.EXPECT <- list(
  ex1_rent_GA    = c(deviance = 27988.2040, AIC = 27996.2040, SBC = 28018.5452),
  ex2_abdom_BCT  = c(deviance =  4770.9932, AIC =  4794.5165, SBC =  4846.4259),
  ex3_aids_PO    = c(deviance =   387.1547, AIC =   407.5666, SBC =   426.0053),
  ex3_aids_NBI   = c(deviance =   366.9258, AIC =   390.1036, SBC =   411.0407),
  ex4_abdom_BCCG = c(deviance =  4778.7004, AIC =  4799.8115, SBC =  4846.3981)
)
.RESULTS <- data.frame(case = character(), statistic = character(),
                       expected = numeric(), actual = numeric(),
                       pass = logical(), stringsAsFactors = FALSE)

run_case <- function(label, dep, mu = NULL, sigma = NULL,
                     musmooth = "NONE", sigmasmooth = "NONE", family = "NO") {
  m <- tryCatch(
    gamlssWorker(dependent = dep, mu = mu, sigma = sigma,
                 musmooth = musmooth, sigmasmooth = sigmasmooth,
                 family = family, plotdiag = FALSE, plotworm = FALSE),
    error = function(e) { cat("  ERROR in", label, ":", conditionMessage(e), "\n"); NULL })
  exp <- .EXPECT[[label]]
  got <- if (is.null(m)) c(deviance = NA, AIC = NA, SBC = NA)
         else c(deviance = deviance(m), AIC = GAIC(m, k = 2),
                SBC = GAIC(m, k = log(nobs(m))))
  for (s in names(exp)) {
    pass <- !is.na(got[s]) &&
            isTRUE(all.equal(unname(got[s]), unname(exp[s]), tolerance = 1e-3))
    .RESULTS[nrow(.RESULTS) + 1, ] <<- list(label, s, unname(exp[s]),
                                            unname(got[s]), pass)
  }
  cat(sprintf("  %-16s deviance got=%s exp=%.4f\n", label,
              ifelse(is.na(got["deviance"]), "NA", sprintf("%.4f", got["deviance"])),
              exp["deviance"]))
}

finish_report <- function() {
  outdir <- file.path(REPO, "validation", "windows", "results")
  dir.create(outdir, showWarnings = FALSE, recursive = TRUE)
  fp <- file.path(outdir, "selfcheck_results.csv")
  write.csv(.RESULTS, fp, row.names = FALSE)
  writeLines(c(
    paste("R.version    :", R.version.string),
    paste("gamlss       :", as.character(packageVersion("gamlss"))),
    paste("checks passed:", sum(.RESULTS$pass, na.rm = TRUE), "/", nrow(.RESULTS))
  ), file.path(outdir, "environment.txt"))
  np <- sum(.RESULTS$pass, na.rm = TRUE); nt <- nrow(.RESULTS)
  cat(sprintf("\n==== TIER-A SELF-CHECK: %d / %d PASS ====\n", np, nt))
  if (np < nt) cat("Some checks failed -- push the CSV; differences isolate to",
                   "data marshalling, not the statistics.\n")
  cat("Wrote:", fp, "\n")
}
