# Wide ledger for one standard

Wide ledger for one standard

## Usage

``` r
get_step_ledger_wide(standard = "data_category")
```

## Arguments

- standard:

  Character. The standard to pivot wide. Default: "data_category".

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
init_step_ledger()
log_step(cleaned, "7", "Compute metrics", cfg = cfg, verbose = FALSE)
get_step_ledger_wide("data_category")
#>   step_id           label n_corrected n_suppressed clean unusual
#> 1       7 Compute metrics           0            0     0       0
#>   reasonable_unusual equal_time_ok error skipped_na
#> 1                  0           266     0         14
```
