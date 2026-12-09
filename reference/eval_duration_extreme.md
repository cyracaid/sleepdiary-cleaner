# Evaluate duration_extreme (separate from severity count)

Evaluate duration_extreme (separate from severity count)

## Usage

``` r
eval_duration_extreme(df, cfg = NULL)
```

## Arguments

- df:

  A data frame with sleep_duration_h column.

- cfg:

  Pipeline configuration list.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
table(eval_duration_extreme(cleaned, cfg), useNA = "ifany")
#> 
#>              OK Too short (<3h)            <NA> 
#>             250               7              23 
```
