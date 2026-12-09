# Evaluate field_misentry (cross-participant field misentry, Step 1.5)

Evaluate field_misentry (cross-participant field misentry, Step 1.5)

## Usage

``` r
eval_field_misentry(df, cfg = NULL)
```

## Arguments

- df:

  A data frame with SOL/WASO and timestamp columns.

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
table(eval_field_misentry(cleaned, cfg), useNA = "ifany")
#> 
#> none <NA> 
#>  266   14 
```
