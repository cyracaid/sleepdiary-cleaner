# Bland-Altman analysis and threshold validation

`bland_altman()` compares two measurement methods using the Bland-Altman
(1986) method. It is advisory only: it does not modify data and is never
fed back into the pipeline decision tree.

[`validate_thresholds`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_thresholds.md)
compares every configured cleaning threshold against the 95%
limits-of-agreement half-width to assess whether each cutoff sits safely
above measurement noise.

## Usage

``` r
bland_altman(data, reported_col, computed_col,
             label = "Metric", loa_ci = FALSE)
```

## Arguments

- data:

  A data frame (typically after Step 7).

- reported_col:

  Name of the self-reported column.

- computed_col:

  Name of the pipeline-computed column.

- label:

  Human-readable metric name for plot titles.

- loa_ci:

  Logical. Compute 95% CI for limits of agreement.

## Value

`bland_altman()` returns a list with components `bias`, `lower_loa`,
`upper_loa`, `prop_bias_p`, `n_pairs` and `plot`.

## References

Bland, J. M. and Altman, D. G. (1986). Statistical methods for assessing
agreement between two methods of clinical measurement. *The Lancet*,
327(8476), 307-310.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
ba <- bland_altman(cleaned,
                   reported_col = "duration_totalmin_sol_estimate_am_mincalc",
                   computed_col = "self_diffcalc_sol_minutes",
                   label = "SOL (min)")
ba$bias
#> [1] 0.4538462
c(ba$lower_loa, ba$upper_loa)
#> [1] -17.29657  18.20426
```
