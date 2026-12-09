# Summarise missing-data patterns per participant

Summarise missing-data patterns per participant

## Usage

``` r
summarise_missing(data, group_col = "pid")
```

## Arguments

- data:

  A data frame after calling
  [`handle_missing()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/handle_missing.md).

- group_col:

  Character. Participant column.

## Value

A data frame: per participant, counts of each missing reason and the
number of LOCF-filled values.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
handled <- handle_missing(cleaned)
head(summarise_missing(handled))
#>    pid n_rows n_all_ts_na n_partial_ts_na n_derived_na
#> 1 1001     14           2               0            0
#> 2 1002     14           0               0            0
#> 3 1003     14           1               0            0
#> 4 1004     14           0               0            0
#> 5 1005     14           2               0            0
#> 6 1006     14           0               0            0
#>   self_diffcalc_sol_minutes_imputed
#> 1                                 2
#> 2                                 0
#> 3                                 1
#> 4                                 0
#> 5                                 2
#> 6                                 0
#>   self_diffcalc_totalsleeptime_minutes_imputed
#> 1                                            2
#> 2                                            0
#> 3                                            1
#> 4                                            0
#> 5                                            2
#> 6                                            0
#>   self_diffcalc_sleepefficiency_percent_imputed
#> 1                                             2
#> 2                                             0
#> 3                                             1
#> 4                                             0
#> 5                                             2
#> 6                                             0
#>   avg_waso_estimate_am_minutes_imputed sleep_efficiency_pct_imputed
#> 1                                    0                            2
#> 2                                    1                            0
#> 3                                    4                            1
#> 4                                    0                            0
#> 5                                    1                            2
#> 6                                    2                            0
#>   sol_h_imputed waso_h_imputed sleep_duration_h_imputed
#> 1             2              0                        2
#> 2             0              0                        0
#> 3             1              0                        1
#> 4             0              0                        0
#> 5             2              0                        2
#> 6             0              0                        0
```
