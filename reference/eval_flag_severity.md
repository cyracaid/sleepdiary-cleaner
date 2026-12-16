# Evaluate flag_severity (computed metric flags)

Prereq: Step 7 metrics. Clean (0) \| Minor issues (1 flag) \| Major
issues (2+ flags).

## Usage

``` r
eval_flag_severity(df, cfg = NULL)
```

## Arguments

- df:

  A data frame with sleep_efficiency_pct, sol_h, waso_h columns.

- cfg:

  Pipeline configuration list.

## Details

The label counts flags raised, not metrics checked. A metric that could
not be computed raises no flag, so a record with none of the three
metrics (for example a skipped_na night) is labelled "Clean". This is by
design: "Clean" here means "no metric out of range", not "all metrics
present and in range". Restrict to records with at least one finite
metric before reporting the share of "Clean" records as a quality
figure.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
table(eval_flag_severity(cleaned, cfg), useNA = "ifany")
#> 
#>                   Clean Major issues (2+ flags)   Minor issues (1 flag) 
#>                     243                       9                      28 
```
