# Step 7 – compute derived sleep metrics

Produces the four public contract columns introduced in v1.2.0
(`sleep_efficiency_pct`, `sol_h`, `waso_h`, `sleep_duration_h`) that the
flag evaluators consume.

## Usage

``` r
step_compute_metrics(x)
```

## Arguments

- x:

  A `sleep_diary` object.

## Value

A `sleep_diary` object.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
x <- new_sleep_diary(raw, cfg = cfg)
x <- step_process_timestamps(x)
#>   [log_step 2   ] Process timestamps                     n=280 | computable: field_misentry
x <- step_process_intervals(x)
#>   [log_step 3   ] Process intervals                      n=280 | computable: field_misentry
x <- step_normalize_sequence(x)
#>   [log_step 4   ] Normalize sequence                     n=280 | computable: data_category, field_misentry
x <- step_apply_corrections(x, data.frame(), data.frame())
#> === Starting manual corrections application to EMA data ===
#> 
#> Using time columns:
#>   Original bed column: time_bed_am_hhmm_ampm
#>   Original sleep column: time_sleep_am_hhmm_ampm
#>   Original awake column: time_awake_am_hhmm_ampm
#>   Original getup column: time_getup_am_hhmm_ampm
#>   Corrected bed column: time_bed_corrected
#>   Corrected sleep column: time_sleep_corrected
#>   Corrected awake column: time_awake_corrected
#>   Corrected getup column: time_getup_corrected
#>   Duration column: Not found
#> 
#> 1. Initializing modifications...
#>   [OK] Created manual columns
#>   [OK] Created sleep_awake_diff_min column
#> 
#> 2. Processing Manual unusual records...
#> 
#> 3. Processing regular correction instructions...
#> 
#> 4. Updating EMA corrected columns...
#>   [OK] Corrected columns updated
#> 
#> 5. Checking swap operations...
#>   Checking swap operation handling...
#>     No swap correction records to process
#> 
#> 6. Recalculating time differences and marking...
#>   Recalculating time differences and marking...
#> 
#> 7. Updating correction status...
#>   [OK] Saved updated corrections to manual_error_correction_updated.csv
#> 
#> === Correction Complete Statistics ===
#> Case1 (Skipped): 0
#> Case2 (Solution-based): 0
#> Case3 (Column/Value-based): 0
#> Case4 (Unprocessable): 0
#> 
#> EMA Data Correction Statistics:
#>   Total records: 280
#>   Manually corrected: 0 (0.0%)
#> 
#> 9. Creating classified dataframes...
#>   Using duration column: Not found
#> 
#> [OK] All dataframes kept for the rest of the run:
#>   equal_time_df: Equal time records
#>   error_df: Error records (with duration comparison)
#>   unusual_df: Unusual records (Reasonable unusual records removed by pid and row_id)
#>   clean_df: Clean records
#>   correction_summary: Correction statistics
#>   [log_step 6   ] Manual corrections                     n=280 | computable: data_category, field_misentry
x <- step_apply_duration_corrections(x)
#> 
#> === Applying nap/exercise manual corrections ===
#>   Read 0 correction records from /home/runner/.cache/R/renv/library/sleepdiary-cleaner-2479675d/linux-ubuntu-resolute/R-4.6/x86_64-pc-linux-gnu/sleepcleanr/extdata/stub_nap_exercise.csv
#>   Nap/exercise corrections applied: 0
#>   Correction rows skipped: 0
#> 
#> === Applying sleep metric duration corrections ===
#>   Read 0 correction records from /home/runner/.cache/R/renv/library/sleepdiary-cleaner-2479675d/linux-ubuntu-resolute/R-4.6/x86_64-pc-linux-gnu/sleepcleanr/extdata/stub_metric_duration.csv
#>   Sleep metric duration corrections applied: 0
#>   Correction rows skipped: 0
#> 
#> === Clock-time rule for reinterpreted SOL / WASO text ===
#>   Reinterpreted entries seen: 0; recomputed: 0; set to missing: 0; left for review: 0; kept: 0
#>   Each entry and what was done: output/duration_clock_rule_log.csv
#> 
#> === Applying human metric review acceptances ===
#>   Human metric review acceptances applied: 0
#>   Acceptance rows skipped: 0
#>   [log_step 6.5 ] Duration corrections                   n=280 | computable: data_category, field_misentry
x <- step_compute_metrics(x)
#> 
#> === Calculating sleep time variables for: df ===
#> 
#> [OK] All required columns found in df
#>   Starting calculation of sleep variables...
#>   [log_step 7   ] Compute metrics                        n=280 | computable: data_category, flag_severity, duration_extreme, field_misentry
setwd(owd)
x
#> <sleep_diary> after step 7 (Compute metrics)
#>   280 records x 114 columns  |  26 ms
#>   new columns: self_diffcalc_sol_minutes, self_diffcalc_totaltrysleep_minutes, sol_duration_for_review_status, duration_totalmin_sol_estimate_am_mincalc_for_review (+16 more)
#>   chain: 6 step(s) recorded
x$step$label
#> [1] "Compute metrics"
```
