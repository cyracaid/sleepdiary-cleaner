# Evaluate ALL standards, returning per-record label data frame.

Evaluate ALL standards, returning per-record label data frame.

## Usage

``` r
evaluate_all_standards(df, cfg = NULL)
```

## Arguments

- df:

  A data frame to evaluate all standards against.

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
labels <- evaluate_all_standards(cleaned, cfg)
head(labels)
#>   data_category         flag_severity duration_extreme checkforerrors
#> 1 equal_time_ok                 Clean               OK           <NA>
#> 2 equal_time_ok                 Clean             <NA>           <NA>
#> 3 equal_time_ok                 Clean               OK           <NA>
#> 4 equal_time_ok                 Clean               OK           <NA>
#> 5 equal_time_ok Minor issues (1 flag)             <NA>           <NA>
#> 6 equal_time_ok                 Clean               OK           <NA>
#>   field_misentry
#> 1           none
#> 2           none
#> 3           none
#> 4           none
#> 5           none
#> 6           none
table(labels$data_category)
#> 
#> equal_time_ok    skipped_na 
#>           266            14 
```
