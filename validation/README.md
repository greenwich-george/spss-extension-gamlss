# Validation harness — R vs SPSS reproducibility

Proves that an analysis run via the SPSS extension matches the same analysis in
raw R `gamlss`. Two sides consume identical data; results are logged side by
side in [`COMPARE.md`](COMPARE.md).

| File | Side | Purpose |
|------|------|---------|
| `gamlss_examples.Rmd`      | R (WSL)  | Authoritative reference: fits all four examples, prints tables/plots. |
| `test_worker_local.R`      | R (WSL)  | Unit-tests the worker (SPSS API mocked) against the reference numbers. |
| `spike_rent_ga.sps`        | SPSS     | Phase-1 spike — Example 1 via `BEGIN PROGRAM R` (stand-in for the worker). |
| `stats_gamlss_examples.sps`| SPSS     | All four examples via the real `STATS GAMLSS` command. |
| `data/{rent,abdom,aids}.{sav,csv}` | both | Exported once from `gamlss.data` so inputs are identical. |
| `output/*_R.png`           | R        | Reference plots to compare against the SPSS Viewer. |
| `COMPARE.md`               | —        | The numeric/visual comparison log. |

## Workflow

1. **R side (here, WSL):** knit `gamlss_examples.Rmd` (or run the chunks) to
   regenerate the reference numbers and `data/` exports; run
   `test_worker_local.R` to check the worker against them.
2. **SPSS side (Windows):** follow [`../docs/TESTING.md`](../docs/TESTING.md) —
   Tier A (`windows/run_selfcheck.sps`, automated) then Tier B
   (`stats_gamlss_examples.sps`, visual). Push results from
   `windows/results/` back to the repo.

`windows/` holds the Windows-only test harness; `windows/results/` is where the
pushed-back result files land.

Current status: **validated.** All four examples' R reference is locked in, the
worker is verified against it in WSL (`test_worker_local.R`), and the round-trip
is confirmed in SPSS — Tier A 15/15 and Tier B PASS (see `COMPARE.md` and
`windows/results/`).
