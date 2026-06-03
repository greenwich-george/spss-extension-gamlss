# Validation harness — R vs SPSS reproducibility

Proves that an analysis run via the SPSS extension matches the same analysis in
raw R `gamlss`. Two sides consume identical data; results are logged side by
side in [`compare.md`](compare.md).

| File | Side | Purpose |
|------|------|---------|
| `gamlss_examples.Rmd`      | R (WSL)  | Authoritative reference: fits each example, prints tables/plots. |
| `spike_rent_ga.sps`        | SPSS     | Phase-1 spike — Example 1 via `BEGIN PROGRAM R` (stand-in for the worker). |
| `stats_gamlss_examples.sps`| SPSS     | _Phase 3_ — same examples via the real `STATS GAMLSS` command. |
| `data/rent.{sav,csv}`      | both     | Exported once from `gamlss.data` so inputs are identical. |
| `output/*_R.png`           | R        | Reference plots to compare against the SPSS Viewer. |
| `compare.md`               | —        | The numeric/visual comparison log. |

## Workflow

1. **R side (here, WSL):** knit `gamlss_examples.Rmd` (or run the chunks) to
   regenerate the reference numbers and `data/` exports.
2. **SPSS side (Windows):** follow [`../docs/install.md`](../docs/install.md) to
   install gamlss into SPSS's R, then run `spike_rent_ga.sps`.
3. Fill the SPSS column in `compare.md`; confirm it matches R.

Current status: **Example 1 (rent/GA)** reference is locked in; SPSS column
pending a run in SPSS. Examples 2–4 land in Phase 3.
