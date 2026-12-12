# Step 4 – normalise sleep time sequence

Step 4 – normalise sleep time sequence

## Usage

``` r
step_normalize_sequence(x, flip_gap_hours = NULL, swap_threshold_hours = NULL)
```

## Arguments

- x:

  A `sleep_diary` object.

- flip_gap_hours:

  Numeric. Gap above which an AM/PM flip is applied. Defaults to the
  configured `timestamp.sequence.max_gap_hours`, or 12.

- swap_threshold_hours:

  Numeric. Absolute gap below which a minor order error is corrected by
  swapping the pair. Defaults to the configured
  `normalize.swap_threshold_hours`, or 3.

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
setwd(owd)
x
#> <sleep_diary> after step 4 (Normalize sequence)
#>   280 records x 68 columns  |  170 ms
#>   new columns: time_bed_corrected, time_sleep_corrected, time_awake_corrected, time_getup_corrected (+3 more)
#>   chain: 3 step(s) recorded
x$step$label
#> [1] "Normalize sequence"
```
