# Apply column mapping to a data frame

Renames columns in `data` according to the mapping defined in config.
Columns whose mapped name is NULL are skipped.

## Usage

``` r
adapt_columns(data, config)
```

## Arguments

- data:

  Data frame. Raw input data with user's column names.

- config:

  List. Configuration list from
  [`load_config()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/load_config.md).

## Value

Data frame with columns renamed to pipeline-internal names.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
# Rename the user's columns to the pipeline's internal names
adapted <- adapt_columns(raw, cfg)
head(names(adapted))
#> [1] "pid"              "day_num"          "row_id"           "StartDate"       
#> [5] "time_bed_am_hhmm" "time_bed_am_ampm"
```
