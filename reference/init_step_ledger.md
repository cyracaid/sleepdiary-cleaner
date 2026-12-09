# Start a fresh ledger (call once at the top of run_pipeline).

Start a fresh ledger (call once at the top of run_pipeline).

## Usage

``` r
init_step_ledger()
```

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
init_step_ledger()          # start from an empty ledger
log_step(cleaned, "7", "Compute metrics", cfg = cfg, verbose = FALSE)
nrow(get_step_ledger_long()) > 0
#> [1] TRUE
```
