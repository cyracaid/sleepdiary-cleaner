# Evaluate checkforerrors (auto-detection flags)

Prereq: Step 8. TIMESTAMP_ISSUE \| DURATION_ISSUE \| AMOUNT_FLAG \|
SELF_REPORTED_FLAG \| CLEAN \| NEEDS_REVIEW.

## Usage

``` r
eval_checkforerrors(df, cfg = NULL)
```

## Arguments

- df:

  A data frame with checkforerrors columns.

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
table(eval_checkforerrors(cleaned, cfg), useNA = "ifany")
#> 
#> <NA> 
#>  280 
```
