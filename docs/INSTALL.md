# Installation

Getting `STATS GAMLSS` running in IBM SPSS Statistics. Three steps: check
prerequisites, install the `gamlss` R packages into SPSS's R, then install the
extension itself.

## 1. Prerequisites

- **IBM SPSS Statistics 29 or 30** — ships R 4.2 and the Integration Plug-in
  for R built in. (Earlier versions work too if the Integration Plug-in for R
  is installed and configured against a compatible R.)
- Confirm the R plug-in is live: a trivial program should run without an
  "R back end not available" error —

  ```spss
  BEGIN PROGRAM R.
  cat("ok\n")
  END PROGRAM.
  ```

## 2. Install the gamlss packages into SPSS's R (one-time)

SPSS's R is **separate** from any system R, so install the packages from
*inside* SPSS so they land in the right library:

```spss
BEGIN PROGRAM R.
install.packages(
  c("gamlss", "gamlss.dist", "gamlss.data"),
  repos = "https://cloud.r-project.org")
library(gamlss)
cat("gamlss", as.character(packageVersion("gamlss")), "loaded\n")
END PROGRAM.
```

- Needs internet access. On locked-down machines that block CRAN, download the
  package binaries on a connected machine and install from a local path with
  `install.packages("pkg.zip", repos = NULL)`.
- `gamlss` pulls in `gamlss.dist`, `gamlss.data`, `nlme`, `MASS`, `survival`.
- Runs once per SPSS/R installation; persists afterwards.

## 3. Install the extension

The extension is two source files in [`../src/`](../src): `STATS_GAMLSS.xml`
(syntax spec) and `STATS_GAMLSS.R` (the worker that wraps `gamlss()`). There are
two ways to make `STATS GAMLSS` available.

### Option A — install the bundle (recommended for end users)

If a release `STATS_GAMLSS.spe` is available, install it via
*Extensions ▸ Install Local Extension Bundle…*. To build one yourself:

1. *Extensions ▸ Create Extension Bundle…*
2. Name `STATS GAMLSS`; add a version, summary, and author.
3. **Required files:** `src/STATS_GAMLSS.xml` and `src/STATS_GAMLSS.R`
   (plus the optional `dialog/STATS_GAMLSS.spd`, if you've built one).
4. **Required R packages:** `gamlss`.
5. Save as `dist/STATS_GAMLSS.spe`, then *Install Local Extension Bundle…*.

### Option B — load from source (recommended while developing)

Point SPSS at the repo's `src/` directly, so it loads the command without
repackaging:

1. Set the OS environment variable **`SPSS_EXTENSIONS_PATH`** to your clone's
   `src` folder, e.g. `C:\Users\you\spss-extension-gamlss\src`
   (Windows: *Settings ▸ Edit environment variables for your account*; multiple
   paths are `;`-separated).
2. **Restart SPSS.** It scans that folder, finds `STATS_GAMLSS.xml`, and
   registers `STATS GAMLSS`.

Verify with `SHOW EXTPATHS.` — your `src` folder should appear in the list. From
then on, picking up a change is just *update the files → restart SPSS → re-run*.

## Troubleshooting

- **"gamlss is not installed in SPSS's R"** — step 2 didn't target SPSS's R;
  re-run it from *inside* SPSS via `BEGIN PROGRAM R`, not system R.
- **`STATS GAMLSS` not recognized** — the extension isn't registered: install
  the bundle (A) or check `SHOW EXTPATHS.` and restart SPSS (B).
- **`spssdata.GetDataFromSPSS` not found** — the R Integration Plug-in isn't
  active; check the SPSS installation / *Extensions* menu.
- **Plot is blank or clipped** — resize the Viewer R-graphic, or set an explicit
  device size.

Once installed, see [USAGE.md](USAGE.md) for the command reference.
