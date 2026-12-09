# Persist the ledger to CSV (long form)

Persist the ledger to CSV (long form)

## Usage

``` r
write_step_ledger(path = "output/step_flag_ledger.csv")
```

## Arguments

- path:

  Character. Output CSV file path.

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
path <- tempfile(fileext = ".csv")
write_step_ledger(path)
head(read.csv(path))
#>   step_id           label n_total      standard           category count
#> 1       7 Compute metrics     280 data_category              clean     0
#> 2       7 Compute metrics     280 data_category            unusual     0
#> 3       7 Compute metrics     280 data_category reasonable_unusual     0
#> 4       7 Compute metrics     280 data_category      equal_time_ok   266
#> 5       7 Compute metrics     280 data_category              error     0
#> 6       7 Compute metrics     280 data_category         skipped_na    14
#>   n_corrected n_suppressed
#> 1           0            0
#> 2           0            0
#> 3           0            0
#> 4           0            0
#> 5           0            0
#> 6           0            0
```
