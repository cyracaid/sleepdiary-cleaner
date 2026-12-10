# Step 3 – parse interval durations

Step 3 – parse interval durations

## Usage

``` r
step_process_intervals(
  x,
  vars = c("duration_totalmin_sol_estimate_am", "duration_totalmin_waso_estimate_am",
    "duration_totalmin_napstoday_PM", "exercisetoday_PM_totalmin_Light",
    "exercisetoday_PM_totalmin_Moderate", "exercisetoday_PM_totalmin_Vigorous",
    "exercisetoday_PM_totalmin_Strength")
)
```

## Arguments

- x:

  A `sleep_diary` object.

- vars:

  Character vector of interval variables to process.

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
setwd(owd)
x
#> <sleep_diary> after step 3 (Process intervals)
#>   280 records x 61 columns  |  122 ms
#>   new columns: duration_totalmin_sol_estimate_am_mincalc, duration_totalmin_sol_estimate_am_checkforerrors, duration_totalmin_sol_estimate_am_correctionsmade, duration_totalmin_sol_estimate_am_raw_orig (+23 more)
#>   chain: 2 step(s) recorded
x$step$label
#> [1] "Process intervals"
```
