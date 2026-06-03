# Test plan — Windows round-trip

## The split

Development happens in **WSL** (where Claude Code runs); the SPSS round-trip
tests run on the **Windows laptop** (SPSS + R, no Claude Code). You run the
test scripts, they emit result files, and you **push the results back** to this
repo. Claude then reviews them in WSL and fixes any issue against the verified
R reference. You never edit code on Windows — only run scripts and push outputs.

The R "truth" for all four examples is already locked in
(`validation/compare.md`) and the worker reproduces it exactly in WSL. These
tests confirm the parts WSL can't exercise: reading real `.sav` data through
SPSS's R, the command's syntax parsing, and Viewer rendering.

## One-time Windows setup

1. **Clone** the repo (or `git pull` if already cloned).
2. **Install gamlss into SPSS's R** — open `docs/install.md` §1 in SPSS and run
   that `BEGIN PROGRAM R` block once.

## Tier A — automated self-check (run this first)

Tests the highest-risk layer (real `.sav` → SPSS R → worker) and is fully
objective. **No extension install required.**

1. Open `validation/windows/run_selfcheck.sps` in SPSS.
2. **Edit ▸ Replace**: replace every `<<REPO>>` with your clone path, using
   forward slashes (e.g. `C:/Users/george/spss-extension-gamlss`).
3. Run all.
4. It writes:
   - `validation/windows/results/selfcheck_results.csv` — expected vs actual
     vs pass, for deviance/AIC/SBC across all five fits.
   - `validation/windows/results/environment.txt` — R + gamlss versions.
5. The Viewer log prints `TIER-A SELF-CHECK: n / 15 PASS`.

**Expected:** 15/15 PASS. Any FAIL means the `.sav` data didn't marshal into R
the same way `gamlss.data` did (factor coding, missing values, types) — exactly
what we need to find. Push the CSV either way.

## Tier B — full command end-to-end (needs the installed extension)

Tests syntax parsing + Viewer tables/plots — best judged by eye.

1. **Build & install** the extension: `docs/extension.md` (Create Extension
   Bundle → Install Local Extension Bundle).
2. Open `validation/stats_gamlss_examples.sps`, do the same `<<REPO>>` replace,
   run all.
3. For each example, compare the Viewer's **Parameter Estimates** / **Fit
   Statistics** tables to the expected numbers in `validation/compare.md`, and
   the plots to `validation/output/*_R.png`.
4. Export the Viewer output: **File ▸ Export ▸ PDF**, save as
   `validation/windows/results/tierB_viewer.pdf`.
5. Record outcomes in `validation/windows/results/tierB_notes.md` (template is
   already there) — fill the `_TBD_` columns of `compare.md` if you like, or
   just note PASS / differences.

## Push the results back

```bash
git checkout -b windows-test-results
git add validation/windows/results validation/compare.md
git commit -m "test: windows round-trip results (tier A + tier B)"
git push -u origin windows-test-results
```

(Conventional Commits, no special trailer — see `docs/templates/`.) Then tell
Claude in WSL "results are on `windows-test-results`"; it pulls, reviews, and
either signs off the example in `compare.md` or fixes the bug here and asks you
to re-run.

## The loop

```
WSL (Claude): build / fix  ──►  push to main
Windows (you): pull, run Tier A + B, push results to a branch
WSL (Claude): pull results, diagnose vs reference, fix ──► repeat
```

A failing Tier A points at `src/STATS_GAMLSS.R` data handling
(`spssdata.GetDataFromSPSS`). A Tier A pass but Tier B problem points at the XML
syntax spec, the SAVE plumbing (`spssdictionary.*`), or plot rendering — the
spots flagged in the code comments as "verify on Windows".
