# Record the flag state after a step.

Record the flag state after a step.

## Usage

``` r
log_step(df, step_id, label, cfg = NULL, verbose = TRUE)
```

## Arguments

- df:

  Data frame in its state AFTER the step.

- step_id:

  Short ordered id, e.g. "1", "1.5", "2", ... "8.5".

- label:

  Human-readable step name.

- cfg:

  Config list (for thresholds).

- verbose:

  Logical. Print progress messages. Default: TRUE.

## Value

invisibly the row that was appended.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
init_step_ledger()
row <- log_step(cleaned, "7", "Compute metrics", cfg = cfg, verbose = FALSE)
row$step_id
#> [1] "7"
```
