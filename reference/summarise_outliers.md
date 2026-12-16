# Summarise IQR outlier flags

Summarise IQR outlier flags

## Usage

``` r
summarise_outliers(data, group_col = "pid")
```

## Arguments

- data:

  A data frame after calling
  [`flag_statistical_outliers()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/flag_statistical_outliers.md).

- group_col:

  Character. Participant column.

## Value

A data frame: one row per participant with flag counts per metric.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
flagged <- flag_statistical_outliers(cleaned)
head(summarise_outliers(flagged))
#>    pid  n n_flagged bed_try_interval tst se waso_per_awakening
#> 1 1001 14         2                0   0  0                  2
#> 2 1002 14         1                1   0  0                  0
#> 3 1003 14         1                0   1  0                  0
#> 4 1004 14         2                0   0  1                  1
#> 5 1005 14         1                0   0  1                  0
#> 6 1006 14         3                0   0  3                  2
```
