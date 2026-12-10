# Step 6 – apply manual corrections

Step 6 – apply manual corrections

## Usage

``` r
step_apply_corrections(x, corrections_df, manual_unusual_df)
```

## Arguments

- x:

  A `sleep_diary` object.

- corrections_df:

  Data frame of manual error corrections.

- manual_unusual_df:

  Data frame of manual unusual-pattern decisions.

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
setwd(owd)
x
#> <sleep_diary> after step 6 (Manual corrections)
#>   280 records x 92 columns  |  33 ms
#>   new columns: manually_corrected, time_bed_manual, time_sleep_manual, time_awake_manual (+20 more)
#>   chain: 4 step(s) recorded
x$step$label
#> [1] "Manual corrections"
```
