# Step 2 – parse timestamps

Step 2 – parse timestamps

## Usage

``` r
step_process_timestamps(
  x,
  vars = c("time_bed_am", "time_sleep_am", "time_awake_am", "time_getup_am",
    "caffeinetoday_PM", "alcoholtoday_PM", "nicotine_amount_pm", "cannabis_amount_pm"),
  tz = NULL
)
```

## Arguments

- x:

  A `sleep_diary` object.

- vars:

  Character vector of timestamp variables to process.

- tz:

  IANA time zone the diary times were written in. `NULL` (the default)
  uses the config value `data.timezone`, then
  `getOption("sleepcleanr.timezone", "America/Los_Angeles")`.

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
setwd(owd)
x
#> <sleep_diary> after step 2 (Process timestamps)
#>   280 records x 34 columns  |  316 ms
#>   new columns: time_bed_am_hhmm_ampm, time_bed_am_checkforerrors, time_sleep_am_hhmm_ampm, time_sleep_am_checkforerrors (+4 more)
#>   chain: 1 step(s) recorded
x$step$label
#> [1] "Process timestamps"
```
