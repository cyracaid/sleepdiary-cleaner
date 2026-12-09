# Validate column types in a data frame

Checks that specified columns have the expected R types.

## Usage

``` r
validate_column_types(data, type_spec, label = "data")
```

## Arguments

- data:

  Data frame.

- type_spec:

  Named list mapping column names to expected types (e.g.
  `list(pid = "numeric", StartDate = "Date")`). Use `"numeric"`,
  `"character"`, `"POSIXct"`, `"Date"`.

- label:

  Character. Description of data being checked.

## Value

Invisibly TRUE. Stops with error on mismatch.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
owd <- setwd(tempdir())
invisible(utils::capture.output(
  cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
))
setwd(owd)
validate_column_types(raw, list(pid = "numeric"), label = "synthetic diary")
```
