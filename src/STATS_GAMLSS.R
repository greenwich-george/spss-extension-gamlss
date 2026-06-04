#/***********************************************************************
# * STATS GAMLSS -- IBM SPSS Statistics extension command.
# *
# * Copyright 2026 George. Licensed under the Apache License, Version 2.0.
# * See the LICENSE file at the repository root.
# *
# * Fits a GAMLSS (Generalized Additive Models for Location, Scale and
# * Shape) model with the R gamlss package against the active SPSS
# * dataset, and returns parameter estimates, fit statistics, and
# * diagnostic plots to the Viewer.
# *
# * SPSS sources this file and calls Run(args). The file is also safe to
# * source() in plain R for unit testing the worker logic with the SPSS
# * API mocked -- see validation/test_worker_local.R.
# *
# * v1 (curated MVP). Deferred features are tracked in docs/ROADMAP.md.
# ***********************************************************************/

gtxt <- function(s) s        # i18n stub (kept for parity with STATS_* extensions)

# Evaluate `expr` with the R message stream (stderr) diverted to a temp file,
# so gamlss's internal, non-fatal "Error in solve.default(oout$hessian)" noise
# for additive (pb) models does not surface in the SPSS Viewer log. Only one
# message sink may be active at a time, so this is used at a single level
# (around the worker's output block), never nested.
gamlss.quiet <- function(expr) {
    mt <- tempfile(); mc <- file(mt, open = "wt")
    sink(mc, type = "message")
    on.exit({ sink(type = "message"); close(mc); unlink(mt) }, add = TRUE)
    force(expr)
}

# Evaluate a plotting call, discarding the residual-summary / centile text that
# base gamlss plot functions print to stdout (it would otherwise show as raw
# console text in the SPSS Viewer); the graphic itself still renders.
gamlss.plotQuiet <- function(expr) {
    invisible(utils::capture.output(try(expr, silent = TRUE)))
}

#-----------------------------------------------------------------------
# Entry point called by SPSS.
#-----------------------------------------------------------------------
Run <- function(args) {
    cmdname <- args[[1]]
    args <- args[[2]]

    oobj <- spsspkg.Syntax(templ = list(
        spsspkg.Template("DEPENDENT",   subc = "",      ktype = "existingvarlist",
                         var = "dependent", islist = FALSE),

        spsspkg.Template("MU",          subc = "MODEL", ktype = "existingvarlist",
                         var = "mu",    islist = TRUE),
        spsspkg.Template("SIGMA",       subc = "MODEL", ktype = "existingvarlist",
                         var = "sigma", islist = TRUE),
        spsspkg.Template("NU",          subc = "MODEL", ktype = "existingvarlist",
                         var = "nu",    islist = TRUE),
        spsspkg.Template("TAU",         subc = "MODEL", ktype = "existingvarlist",
                         var = "tau",   islist = TRUE),
        spsspkg.Template("MUSMOOTH",    subc = "MODEL", ktype = "str",
                         var = "musmooth",    vallist = list("none", "pb")),
        spsspkg.Template("SIGMASMOOTH", subc = "MODEL", ktype = "str",
                         var = "sigmasmooth", vallist = list("none", "pb")),
        spsspkg.Template("NUSMOOTH",    subc = "MODEL", ktype = "str",
                         var = "nusmooth",    vallist = list("none", "pb")),
        spsspkg.Template("TAUSMOOTH",   subc = "MODEL", ktype = "str",
                         var = "tausmooth",   vallist = list("none", "pb")),

        # SPSS passes keyword values in lower case, so value lists must be
        # lower case; the worker upper-cases them back for gamlss.
        spsspkg.Template("DIST",        subc = "FAMILY", ktype = "str", var = "family",
                         vallist = list("no", "ga", "ig", "lo", "logno", "wei",
                                        "tf", "bccg", "bct", "bcpe",
                                        "po", "nbi", "nbii", "zip", "zinbi")),

        spsspkg.Template("METHOD",      subc = "OPTIONS", ktype = "str", var = "method",
                         vallist = list("rs", "cg", "mixed")),
        spsspkg.Template("NCYC",        subc = "OPTIONS", ktype = "int", var = "ncyc"),
        spsspkg.Template("MISSING",     subc = "OPTIONS", ktype = "str", var = "missingopt",
                         vallist = list("listwise")),

        spsspkg.Template("SUMMARY",     subc = "OUTPUT", ktype = "bool", var = "prtsummary"),
        spsspkg.Template("FITSTATS",    subc = "OUTPUT", ktype = "bool", var = "prtfitstats"),
        spsspkg.Template("DIAGPLOT",    subc = "OUTPUT", ktype = "bool", var = "plotdiag"),
        spsspkg.Template("WORMPLOT",    subc = "OUTPUT", ktype = "bool", var = "plotworm"),
        spsspkg.Template("TERMPLOT",    subc = "OUTPUT", ktype = "bool", var = "plotterm"),
        spsspkg.Template("CENTILES",    subc = "OUTPUT", ktype = "bool", var = "plotcentiles"),

        # SAVE names are NEW variables -> ktype "varname" does NOT check
        # existence. If SPSS rejects these on a new name, this is the line
        # to revisit during the Windows closed-loop.
        spsspkg.Template("FITTED",      subc = "SAVE", ktype = "varname", var = "savefitted"),
        spsspkg.Template("RESIDUALS",   subc = "SAVE", ktype = "varname", var = "saveresid"),
        spsspkg.Template("DATASET",     subc = "SAVE", ktype = "varname", var = "savedataset")
    ))

    res <- spsspkg.processcmd(oobj, args, "gamlssWorker")
}

#-----------------------------------------------------------------------
# Build the right-hand side of a parameter formula from a variable list,
# wrapping continuous terms in pb() when the smoother is requested.
#-----------------------------------------------------------------------
gamlss.buildTerms <- function(vars, smooth, data) {
    if (is.null(vars) || length(vars) == 0) return("1")
    terms <- vapply(vars, function(v) {
        if (identical(smooth, "PB") && is.numeric(data[[v]]))
            paste0("pb(", v, ")")
        else v
    }, character(1))
    paste(terms, collapse = " + ")
}

#-----------------------------------------------------------------------
# Worker. Argument names match the var= values in the templates above;
# SPSS supplies only the keywords the user typed, so defaults here define
# the command's default behaviour.
#-----------------------------------------------------------------------
gamlssWorker <- function(dependent = NULL,
                         mu = NULL, sigma = NULL, nu = NULL, tau = NULL,
                         musmooth = "NONE", sigmasmooth = "NONE",
                         nusmooth = "NONE", tausmooth = "NONE",
                         family = "NO", method = "RS", ncyc = 20,
                         missingopt = "LISTWISE",
                         prtsummary = TRUE, prtfitstats = TRUE, plotdiag = TRUE,
                         plotworm = FALSE, plotterm = FALSE, plotcentiles = FALSE,
                         savefitted = NULL, saveresid = NULL,
                         savedataset = "GAMLSS_SAVE") {

    if (!requireNamespace("gamlss", quietly = TRUE))
        stop(gtxt("The R package 'gamlss' is not installed in SPSS's R. See docs/INSTALL.md."))
    suppressMessages(library(gamlss))

    # SPSS delivers keyword values in lower case; normalise to the case the
    # rest of the worker and the gamlss family names expect. (Defaults set in
    # the signature are already upper case; toupper leaves them unchanged.)
    family <- toupper(family)
    method <- toupper(method); missingopt <- toupper(missingopt)
    musmooth <- toupper(musmooth); sigmasmooth <- toupper(sigmasmooth)
    nusmooth  <- toupper(nusmooth);  tausmooth <- toupper(tausmooth)

    if (is.null(dependent))
        stop(gtxt("DEPENDENT is required."))
    if (is.null(mu))
        warning(gtxt("No MU terms given; fitting an intercept-only location model."))

    # ---- Read the active dataset -------------------------------------
    allvars <- unique(c(dependent, mu, sigma, nu, tau))
    dta <- spssdata.GetDataFromSPSS(allvars, missingValueToNA = TRUE,
                                    factorMode = "labels")
    nAll <- nrow(dta)
    if (identical(missingopt, "LISTWISE")) {
        complete <- stats::complete.cases(dta)
        dta <- dta[complete, , drop = FALSE]
    }
    if (nrow(dta) == 0L) stop(gtxt("No complete cases to fit."))

    # gamlss's vcov()/term.plot() re-evaluate the stored call and look up
    # `data` BY NAME, so passing a data frame by value breaks them. Bind
    # the data in the global env under a unique name and reference it as a
    # symbol for the duration of the fit.
    dataSym <- ".STATS_GAMLSS_data"
    assign(dataSym, dta, envir = globalenv())
    on.exit(if (exists(dataSym, envir = globalenv()))
                rm(list = dataSym, envir = globalenv()), add = TRUE)

    # ---- Resolve family and its parameter count ----------------------
    famObj <- tryCatch(do.call(get(family, mode = "function"), list()),
                       error = function(e)
                           stop(sprintf(gtxt("Unknown family: %s"), family)))
    nparams <- famObj$nopar

    # ---- Assemble per-parameter formulas -----------------------------
    muForm  <- stats::as.formula(paste(dependent, "~",
                                       gamlss.buildTerms(mu, musmooth, dta)))
    callArgs <- list(formula = muForm, family = famObj,
                     data = as.symbol(dataSym),
                     control = gamlss.control(n.cyc = ncyc, trace = FALSE))
    # RS()/CG()/mixed() are resolved internally by gamlss(), not in the
    # caller's scope, so pass the method as an unevaluated call.
    callArgs$method <- switch(method,
        "RS"    = str2lang("RS()"),
        "CG"    = str2lang("CG()"),
        "MIXED" = str2lang(sprintf("mixed(2, %d)", as.integer(ncyc))),
        str2lang("RS()"))

    if (!is.null(sigma)) {
        if (nparams >= 2)
            callArgs$sigma.formula <- stats::as.formula(
                paste("~", gamlss.buildTerms(sigma, sigmasmooth, dta)))
        else warning(gtxt("Family has no sigma parameter; SIGMA terms ignored."))
    }
    if (!is.null(nu)) {
        if (nparams >= 3)
            callArgs$nu.formula <- stats::as.formula(
                paste("~", gamlss.buildTerms(nu, nusmooth, dta)))
        else warning(gtxt("Family has no nu parameter; NU terms ignored."))
    }
    if (!is.null(tau)) {
        if (nparams >= 4)
            callArgs$tau.formula <- stats::as.formula(
                paste("~", gamlss.buildTerms(tau, tausmooth, dta)))
        else warning(gtxt("Family has no tau parameter; TAU terms ignored."))
    }

    # ---- Fit ---------------------------------------------------------
    m <- tryCatch(do.call(gamlss::gamlss, callArgs),
                  error = function(e) {
                      stop(sprintf(gtxt("gamlss failed to fit: %s"),
                                   conditionMessage(e)))
                  })

    # Surface non-convergence before the (message-quieted) output block.
    if (!isTRUE(m$converged))
        warning(gtxt("The GAMLSS fit did not converge in the allotted iterations; ",
                     "increase NCYC or try a different METHOD. Results are tentative."))

    # ---- Output (message stream quieted; see gamlss.quiet) -----------
    gamlss.quiet({
        spsspkg.StartProcedure(gtxt("GAMLSS Regression"), "STATS GAMLSS")

        if (prtsummary)
            spsspivottable.Display(gamlss.coefTable(m),
                                   title = gtxt("Parameter Estimates"),
                                   templateName = "GAMLSSCOEF")
        if (prtfitstats)
            spsspivottable.Display(gamlss.fitTable(m, famObj),
                                   title = gtxt("Fit Statistics"),
                                   templateName = "GAMLSSFIT")
        if (plotdiag) {
            spsspivottable.Display(gamlss.residTable(m),
                                   title = gtxt("Residual Diagnostics"),
                                   templateName = "GAMLSSRESID")
            gamlss.plotQuiet(plot(m))
        }
        if (plotworm)  gamlss.plotQuiet(wp(m))
        if (plotterm)  gamlss.plotQuiet(term.plot(m, pages = 1))
        if (plotcentiles) gamlss.tryCentiles(m, mu, dta)

        spsspkg.EndProcedure()
    })

    # ---- Save (must run OUTSIDE the procedure block) -----------------
    if (!is.null(savefitted) || !is.null(saveresid))
        gamlss.saveBack(m, dta, nAll, savefitted, saveresid, savedataset)

    invisible(m)
}

#-----------------------------------------------------------------------
# Coefficient table across all fitted parameters. Estimates from coef(),
# standard errors from vcov() (matching summary.gamlss); version-robust.
#-----------------------------------------------------------------------
gamlss.coefTable <- function(m) {
    params <- m$parameters
    rows <- do.call(rbind, lapply(params, function(p) {
        est <- coef(m, p)
        data.frame(Parameter = p, Term = names(est),
                   Estimate = unname(est), row.names = NULL,
                   stringsAsFactors = FALSE)
    }))
    # SEs from vcov() (same order as the concatenated coefs); fall back to NA
    # for additive models whose Hessian is singular. The gamlss-internal
    # "Error in solve.default" stderr noise this can emit is swallowed at the
    # output-block level by gamlss.quiet() (see gamlssWorker).
    se <- tryCatch(suppressWarnings(as.numeric(sqrt(diag(vcov(m))))),
                   error = function(e) NA_real_)
    if (length(se) != nrow(rows)) se <- rep(NA_real_, nrow(rows))
    rows$Std.Error <- se
    rows$t <- rows$Estimate / se
    rows$p <- 2 * stats::pt(-abs(rows$t), df = m$df.residual)
    rows$Estimate  <- round(rows$Estimate, 7)
    rows$Std.Error <- round(rows$Std.Error, 7)
    rows$t <- round(rows$t, 4)
    rows$p <- round(rows$p, 5)
    rows
}

#-----------------------------------------------------------------------
# Fit-statistics table.
#-----------------------------------------------------------------------
gamlss.fitTable <- function(m, famObj) {
    links <- paste(sprintf("%s:%s", m$parameters,
                           vapply(m$parameters,
                                  function(p) m[[paste0(p, ".link")]], character(1))),
                   collapse = ", ")
    data.frame(
        Statistic = c("Family", "Link functions", "N", "Global deviance",
                      "AIC", "SBC (BIC)", "df (fit)", "R-squared", "Converged"),
        Value = c(famObj$family[1], links, as.character(nobs(m)),
                  sprintf("%.4f", deviance(m)),
                  sprintf("%.4f", GAIC(m, k = 2)),
                  sprintf("%.4f", GAIC(m, k = log(nobs(m)))),
                  # df is integer for linear models, fractional (effective df)
                  # for pb()/additive terms; show 3 dp only when fractional.
                  if (isTRUE(all.equal(m$df.fit, round(m$df.fit))))
                      as.character(round(m$df.fit))
                  else sprintf("%.3f", m$df.fit),
                  sprintf("%.6f", Rsq(m)),
                  if (isTRUE(m$converged)) "Yes" else "No"),
        stringsAsFactors = FALSE)
}

#-----------------------------------------------------------------------
# Residual-diagnostics table (normalized quantile residuals). Matches the
# moments base gamlss prints with plot(): variance and the skew/kurtosis
# denominators use var() (n-1).
#-----------------------------------------------------------------------
gamlss.residTable <- function(m) {
    r <- as.numeric(residuals(m)); rb <- mean(r); v <- stats::var(r)
    data.frame(
        Statistic = c("Mean", "Variance", "Coef. of skewness",
                      "Coef. of kurtosis", "Filliben correlation"),
        Value = round(c(rb, v, mean((r - rb)^3) / v^1.5,
                        mean((r - rb)^4) / v^2,
                        stats::cor(sort(r), stats::qnorm(stats::ppoints(length(r))))), 6),
        stringsAsFactors = FALSE)
}

#-----------------------------------------------------------------------
# Centiles only make sense with a single continuous predictor in mu.
#-----------------------------------------------------------------------
gamlss.tryCentiles <- function(m, mu, dta) {
    cont <- mu[vapply(mu, function(v) is.numeric(dta[[v]]), logical(1))]
    if (length(cont) == 1L)
        gamlss.plotQuiet(centiles(m, xvar = dta[[cont]]))
    else
        warning(gtxt("CENTILES needs exactly one continuous MU predictor; skipped."))
}

#-----------------------------------------------------------------------
# Write fitted values / residuals to a NEW SPSS dataset, keyed by a case
# sequence number so the user can MATCH FILES back to the source data.
#
# NOTE: v1 writes a new dataset (the well-documented CreateSPSSDictionary
# / SetDataToSPSS path) rather than appending columns to the active
# dataset; "append to active dataset" is a post-MVP refinement (ROADMAP).
# Save is skipped with a warning when listwise deletion dropped cases,
# since fitted values then no longer align 1:1 with the source rows.
#-----------------------------------------------------------------------
gamlss.saveBack <- function(m, dta, nAll, savefitted, saveresid, savedataset) {
    if (nrow(dta) != nAll) {
        warning(gtxt("SAVE skipped: missing data dropped cases, so fitted ",
                     "values do not align with the source dataset."))
        return(invisible(NULL))
    }
    tryCatch({
        cols <- list()
        if (!is.null(savefitted)) cols[[savefitted]] <- as.numeric(fitted(m, "mu"))
        if (!is.null(saveresid))  cols[[saveresid]]  <- as.numeric(residuals(m))
        df <- data.frame(GAMLSS_ID = seq_len(nrow(dta)),
                         as.data.frame(cols, check.names = FALSE),
                         check.names = FALSE)

        dictArgs <- list(c("GAMLSS_ID", gtxt("Case sequence"), 0, "F8.0", "nominal"))
        for (nm in names(cols))
            dictArgs <- c(dictArgs, list(c(nm, nm, 0, "F8.4", "scale")))
        dict <- do.call(spssdictionary.CreateSPSSDictionary, dictArgs)

        spssdictionary.SetDictionaryToSPSS(savedataset, dict)
        spssdata.SetDataToSPSS(savedataset, df)
        spssdictionary.EndDataStep()
    }, error = function(e)
        warning(sprintf(gtxt("SAVE failed: %s"), conditionMessage(e))))
}
