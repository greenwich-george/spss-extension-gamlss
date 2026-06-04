# Custom dialog build spec

> **Status: deferred / parked.** The `STATS GAMLSS` command is fully usable via
> command syntax ([USAGE.md](USAGE.md)); a point-and-click dialog is an optional
> enhancement, not currently planned. This spec is kept ready for whenever it's
> picked up.

A point-and-click dialog for `STATS GAMLSS`, built in SPSS's **Custom Dialog
Builder for Extensions** (Windows GUI). This is a checklist + control→keyword
map; build it, then verify it generates the same syntax as
`validation/stats_gamlss_examples.sps`.

The dialog only **generates command syntax** — all the logic already lives in
`src/STATS_GAMLSS.R`. So "done" = the dialog's generated syntax matches what we
already validated in Tier B. Nothing statistical changes.

## Launch

*Extensions ▸ Utilities ▸ Custom Dialog Builder for Extensions*. Set:
- **Command name:** `STATS GAMLSS` (must match `src/STATS_GAMLSS.xml` exactly).
- **Menu location:** e.g. *Analyze ▸ Regression ▸ GAMLSS…*
- **Title:** `GAMLSS Regression`

Save the result as **`dialog/STATS_GAMLSS.spd`** and commit it. (When you later
build the `.spe` in *Create Extension Bundle*, add the `.spd` alongside the
`.xml` and `.R`.)

## Layout — main dialog + four sub-dialogs

Keep the main dialog minimal; push the rest behind sub-dialog buttons (standard
SPSS pattern).

**Main dialog**
- Source variable list (left).
- **Dependent** — target list, **1 variable, required** → `DEPENDENT`.
- **Location (mu) terms** — target list, ≥0 vars → `MU`.
- Checkbox **“Smooth mu with pb()”** → `MUSMOOTH = PB` when checked.
- **Distribution family** — combo box → `DIST`.
- Buttons: **Scale & shape…**, **Options…**, **Output…**, **Save…**

**Scale & shape… sub-dialog** (for sigma/nu/tau)
- **Scale (sigma) terms** target list → `SIGMA`; checkbox “Smooth with pb()” → `SIGMASMOOTH = PB`.
- **Shape 1 (nu) terms** target list → `NU`; checkbox → `NUSMOOTH = PB`.
- **Shape 2 (tau) terms** target list → `TAU`; checkbox → `TAUSMOOTH = PB`.
- (Note in the dialog: nu/tau apply only to families that have them — BCCG has nu; BCT/BCPE have nu+tau.)

**Options… sub-dialog**
- **Fitting method** combo → `METHOD` (RS / CG / MIXED).
- **Max iterations** integer field, default 20 → `NCYC`.
- (MISSING is fixed to LISTWISE in v1 — no control needed.)

**Output… sub-dialog** — six checkboxes → `OUTPUT`
- Parameter estimates → `SUMMARY` (default **on**)
- Fit statistics → `FITSTATS` (default **on**)
- Diagnostic plot → `DIAGPLOT` (default **on**)
- Worm plot → `WORMPLOT` (default off)
- Term plot → `TERMPLOT` (default off)
- Centile curves → `CENTILES` (default off; valid only with one continuous mu term)

**Save… sub-dialog**
- **Fitted values variable** text field → `FITTED` (emit only if non-empty)
- **Residuals variable** text field → `RESIDUALS` (emit only if non-empty)

## Control → keyword map

| Control | Type | Maps to | Notes |
|---|---|---|---|
| Dependent | target list (1, required) | `DEPENDENT = %%ThisValue%%` | |
| mu / sigma / nu / tau terms | target list (optional) | `MU = …` etc. | omit subcommand piece when empty |
| Smooth checkboxes | checkbox | `MUSMOOTH = PB` … | checked→`PB`, unchecked→omit (defaults to NONE) |
| Distribution | combo | `DIST = …` | items below |
| Method | combo | `METHOD = …` | items: RS, CG, MIXED |
| Max iterations | integer | `NCYC = %%ThisValue%%` | default 20 |
| Output checkboxes | checkbox | `SUMMARY = YES/NO` … | checked→`YES`, unchecked→`NO` |
| Fitted / Residuals | text | `FITTED = %%ThisValue%%` | wrap `/SAVE` only if either set |

## Combo box items

**Distribution (`DIST`)** — *label shown* → *syntax value* (case doesn't matter; SPSS lower-cases it):

| Label | Value |
|---|---|
| Normal | `NO` |
| Gamma | `GA` |
| Inverse Gaussian | `IG` |
| Logistic | `LO` |
| Log-normal | `LOGNO` |
| Weibull | `WEI` |
| t-family | `TF` |
| Box-Cox Cole-Green (3-param) | `BCCG` |
| Box-Cox t (4-param) | `BCT` |
| Box-Cox power exp. (4-param) | `BCPE` |
| Poisson | `PO` |
| Negative binomial I | `NBI` |
| Negative binomial II | `NBII` |
| Zero-inflated Poisson | `ZIP` |
| Zero-inflated neg. binomial | `ZINBI` |

**Method (`METHOD`)**: Rigby-Stasinopoulos → `RS` (default); Cole-Green → `CG`; Mixed → `MIXED`.

## Target generated syntax

The dialog should assemble exactly this shape (optional pieces omitted when
their control is empty/unchecked). In the Custom Dialog Builder, each control
contributes its own fragment via its **Syntax** property using `%%ThisValue%%`;
mark term lists **optional** so empty ones contribute nothing.

```
STATS GAMLSS DEPENDENT = %%dependent%%
  /MODEL   MU = %%mu%% %%musmooth%%
           SIGMA = %%sigma%% %%sigmasmooth%%
           NU = %%nu%% %%nusmooth%%
           TAU = %%tau%% %%tausmooth%%
  /FAMILY  DIST = %%family%%
  /OPTIONS METHOD = %%method%% NCYC = %%ncyc%% MISSING = LISTWISE
  /OUTPUT  SUMMARY = %%summary%% FITSTATS = %%fitstats%% DIAGPLOT = %%diag%%
           WORMPLOT = %%worm%% TERMPLOT = %%term%% CENTILES = %%centiles%%
  /SAVE    FITTED = %%fitted%% RESIDUALS = %%residuals%%.
```

## Validation (the only acceptance test)

The dialog is correct when its generated syntax reproduces the four validated
examples. For each, set the controls and use the dialog's **Paste** button, then
diff against `validation/stats_gamlss_examples.sps`:

1. **rent / GA:** Dependent `R`; mu `Fl A`; family Gamma; (defaults). → matches Example 1.
2. **abdom / BCT:** Dependent `y`; mu `x` + smooth; Scale: sigma `x` + smooth; family Box-Cox t; Output: tick Centiles. → matches Example 2.
3. **aids / PO then NBI:** Dependent `y`; mu `x qrt` + smooth; family Poisson, then Negative binomial I. → matches Example 3.
4. **abdom / BCCG:** as Example 2 with family Box-Cox Cole-Green. → matches Example 4.

Run each pasted block (extension installed) and confirm the Viewer output equals
the corresponding section of `tierB_viewer.pdf`.

## Gotchas

- **Names must match the XML exactly** (`DEPENDENT`, `MU`, `MUSMOOTH`, `DIST`,
  `SUMMARY`, …). A mismatch parses as an unknown keyword.
- **Empty optional lists must emit nothing** — not `SIGMA =` with no value.
- **Required = Dependent only.** Everything else optional so the dialog can
  paste a minimal command.
- **Centiles** needs exactly one continuous mu predictor; the worker already
  warns and skips otherwise, so no dialog-side enforcement is required.
- After saving the `.spd`, rebuild/reinstall (or rely on `SPSS_EXTENSIONS_PATH`
  picking up the dialog) and restart SPSS before testing.
