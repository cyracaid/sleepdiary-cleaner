# Validate cleaning thresholds against Bland-Altman agreement limits

Runs Bland-Altman analysis on the SOL and WASO self-report / computed
pairs, then compares each threshold in the pipeline configuration
against the 95 the two measurement methods).

## Usage

``` r
validate_thresholds(data, cfg = NULL)
```

## Arguments

- data:

  A data frame. Typically `corrected_ema_data` after
  [`run_cleaning_chain()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_cleaning_chain.md)
  or
  [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md).

- cfg:

  A pipeline configuration list (from
  [`load_config()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/load_config.md)
  or
  [`yaml::read_yaml()`](https://yaml.r-lib.org/reference/read_yaml.html)).
  If `NULL`, reads reasonable defaults from the current
  `pipeline_config` global.

## Value

A data frame with one row per evaluated threshold. Columns:
`threshold_name`, `value`, `loa_half_width`, `ratio`, `assessment`. The
object also carries a `summary` attribute with free-text interpretation
and `bland_altman` attributes holding the raw BA result lists.

## Details

A threshold is considered **safe** (\\\checkmark\\) when it sits at
least **3\\\times\\** the typical disagreement away from zero bias.
Below 2\\\times\\ the threshold is inside the normal measurement-noise
range and will produce many false positives. Between 2\\\times\\ and
3\\\times\\ is borderline and warrants a close look at the
per-participant data.

This function is **advisory only**. It does not change any threshold and
its output is never fed back into the pipeline decision tree.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
validate_thresholds(cleaned, cfg)
#> 
#> === Threshold Validation via Bland-Altman ===
#> 
#>    Bland-Altman threshold validation summary 
#>    -------------------------------------------------- 
#>    SOL BA:  bias +0.5 min,  95% LoA [-17.3, +18.2],  half-width 17.8 min,  n = 260 
#>    WASO BA: bias -12.9 min, 95% LoA [-42.2, +16.4], half-width 29.3 min, n = 257 
#>    -------------------------------------------------- 
#>    Rule: threshold / half-width >= 3 means safe (above measurement noise). 
#>    SE and ratio thresholds have no self-report counterpart and are shown 
#>    for completeness but cannot be validated by Bland-Altman alone. 
#> 
#>   Threshold                      Value    LoA HW   Ratio   Assessment
#> -----------------------------------------------------------------------------------------------
#>   SOL excessive (error)         120 min  17.8 min    6.8x   CONSERVATIVE -- flags only extreme outliers
#>   SOL high (severity)            60 min  17.8 min    3.4x   SAFE -- well above measurement noise
#>   WASO high (severity)           90 min  29.3 min    3.1x   SAFE -- well above measurement noise
#>   SE poor (severity)             70 %          --      --   N/A -- no BA data
#>   TST/TIB ratio min            0.50 ratio        --      --   N/A -- no BA data
#>   TST/TIB ratio max            1.00 ratio        --      --   N/A -- no BA data
#> 
```
