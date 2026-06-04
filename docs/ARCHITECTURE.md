# Architecture & maintainer notes

How `STATS GAMLSS` works under the hood, the non-obvious things that will bite
you, and how to extend it. Read this before changing `src/`.

## The three artifacts

| File | Role |
|------|------|
| `src/STATS_GAMLSS.xml` | Syntax spec. SPSS parses the command against it *before* calling R. Declares subcommands, keywords, and types. |
| `src/STATS_GAMLSS.R` | Implementation. `Run(args)` re-declares the same syntax for the R parser, then dispatches to `gamlssWorker()`. |
| `dialog/STATS_GAMLSS.spd` | Optional point-and-click dialog (deferred). Just generates command syntax. |

**The cardinal rule:** keyword names, subcommands, and value lists must match
**exactly** between the XML and the `spsspkg.Template` calls in the `.R`. A
mismatch fails at parse time with an opaque SPSS error.

## Control flow

```
SPSS parses "STATS GAMLSS …" against STATS_GAMLSS.xml
        │
        ▼
Run(args)
  ├─ spsspkg.Syntax(templ = list(spsspkg.Template(...)))   # one per keyword
  └─ spsspkg.processcmd(oobj, args, "gamlssWorker")        # validate + dispatch
        │
        ▼
gamlssWorker(dependent, mu, sigma, …, family, …)
  ├─ read active dataset      spssdata.GetDataFromSPSS(vars, factorMode="labels")
  ├─ listwise-drop NA, bind data in globalenv by a unique name (see gotchas)
  ├─ resolve family object    get(family)()  →  famObj$nopar
  ├─ assemble formulas        gamlss.buildTerms() per parameter (pb() wrapping)
  ├─ fit                      do.call(gamlss::gamlss, callArgs)
  ├─ warn if !m$converged
  └─ gamlss.quiet({ StartProcedure → Display tables / plots → EndProcedure })
```

## Function map (`src/STATS_GAMLSS.R`)

| Function | Role |
|----------|------|
| `Run(args)` | Entry point SPSS calls. Declares syntax, dispatches. |
| `gamlssWorker(...)` | The worker. Arg names match the `var=` in the templates. |
| `gamlss.buildTerms(vars, smooth, data)` | Build a formula RHS; wrap continuous terms in `pb()` when `smooth=="PB"`. |
| `gamlss.coefTable(m)` | Parameter-estimate table (coef + vcov SEs). |
| `gamlss.fitTable(m, famObj)` | Fit statistics (deviance, AIC, SBC, df, R², Converged). |
| `gamlss.residTable(m)` | Residual moments (mean/var/skew/kurtosis/Filliben). |
| `gamlss.tryCentiles(m, mu, dta)` | Centile curves (guards the single-continuous-predictor rule). |
| `gamlss.saveBack(...)` | Write fitted/residuals to a new dataset. |
| `gamlss.quiet(expr)` | Run `expr` with the R **message** stream (stderr) diverted to a temp file. |
| `gamlss.plotQuiet(expr)` | Run a plot call with **stdout** captured (suppresses gamlss's text dumps). |

## Gotchas (the expensive lessons)

These are the things that cost real debugging time. Each is also noted at its
site in the code, but here's the consolidated list.

1. **SPSS lower-cases keyword values.** A user types `DIST=GA`; the R parser
   receives `ga`. So `spsspkg.Template` `vallist`s must be **lower-case**, and
   `gamlssWorker` `toupper()`s `family`/`method`/`*smooth`/`missingopt` back for
   gamlss. (Symptom if you forget: *"Invalid value for keyword: DIST:ga"*.)

2. **`RS()`/`CG()`/`mixed()` aren't in scope.** gamlss's fitting-method
   functions are resolved *inside* `gamlss()`, not in the caller. Pass them as
   **unevaluated calls** (`str2lang("RS()")`), not evaluated — evaluating them
   throws *"could not find function RS"*.

3. **`data` must be bound by name for `vcov()`/`term.plot()`.** Those re-evaluate
   the stored model call and look up `data` **by name**. Passing a data frame by
   value breaks them (*"variable names are limited to 10000 bytes"*). The worker
   `assign()`s the data into `globalenv()` under `.STATS_GAMLSS_data`, references
   it as `as.symbol(...)` in the call (via `do.call`, which keeps the symbol),
   and removes it `on.exit`.

4. **Family resolution is dynamic — so new families are nearly free.**
   `famObj <- get(family)()` works for *any* `gamlss.dist` family, and
   `famObj$nopar` drives the parameter-count guarding automatically. Adding a
   family is a one-line `vallist` change (+ validation).

5. **vcov standard errors are platform-sensitive.** gamlss's Hessian-based SEs
   differ across R/BLAS/platform *even at a fixed gamlss version* (rent/GA
   intercept SE: 0.52 WSL, 0.54 SPSS-R, 0.57 CI). **Never pin exact SE values**
   in tests — check structure (finite/positive/aligned). Point estimates,
   deviance, AIC/SBC, and residual moments **are** reproducible.

6. **gamlss prints to both streams.** Its internal fallback can emit
   *"Error in solve.default(oout$hessian)"* to **stderr** (non-fatal), and
   `plot()`/`centiles()` dump residual summaries to **stdout**. SPSS routes both
   to the Viewer. `gamlss.quiet()` (message sink) wraps the output block;
   `gamlss.plotQuiet()` (stdout capture) wraps each plot call. Only **one**
   message sink may be active — don't nest `gamlss.quiet()`.

7. **`SAVE` writes a new dataset**, not the active one (the append-to-active API
   is fiddly — see ROADMAP). It is skipped if listwise deletion dropped cases,
   because fitted values then no longer align row-for-row.

## How to extend

**Add a distribution family** (e.g. `GG`):
1. Add `"gg"` to the `DIST` `vallist` in `Run()`.
2. Add a `famchk(...)` case to `validation/test_worker_local.R` with a raw-R
   reference deviance.
3. Add it to the family lists in `docs/USAGE.md` and `docs/DIALOG.md`.
4. Run `Rscript validation/test_worker_local.R`.

**Add a smoother** (e.g. `cs`): extend `gamlss.buildTerms()` to wrap terms in
the new smoother, add the keyword value to the `*SMOOTH` templates' `vallist`s,
and add a smoke test. (See the ROADMAP for effort estimates on bigger items.)

**Add an output/keyword:** add the `spsspkg.Template` (matching the XML), thread
the new `var=` arg through `gamlssWorker`'s signature, and emit it inside the
`gamlss.quiet({...})` block.

## Testing

`Rscript validation/test_worker_local.R` mocks the SPSS R API and checks the
worker against the references in `validation/COMPARE.md`; CI runs it on every
push. The full SPSS round-trip is in [TESTING.md](TESTING.md). Always run the
unit test after touching `src/STATS_GAMLSS.R`.
