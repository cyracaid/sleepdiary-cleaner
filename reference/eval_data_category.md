# Evaluate data_category (temporal classification)

Authoritative from Step 5. Categories: clean \| error \| unusual \|
equal_time_ok \| reasonable_unusual \| skipped_na.

## Usage

``` r
eval_data_category(df, cfg = NULL)
```

## Arguments

- df:

  A data frame with corrected timestamp columns.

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
table(eval_data_category(cleaned, cfg), useNA = "ifany")
#> 
#> equal_time_ok    skipped_na 
#>           266            14 
```
