# Validate that required columns exist

Validate that required columns exist

## Usage

``` r
validate_columns(data, required, label = "data")
```

## Arguments

- data:

  Data frame.

- required:

  Character vector of column names that must exist.

- label:

  Character. Description of what's being checked (for error message).

## Value

Invisibly TRUE. Stops with error if columns are missing.

## Examples

``` r
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
validate_columns(raw, c("pid", "day_num"))
# a missing column stops with a message naming it
try(validate_columns(raw, "no_such_column"))
#> Error in validate_columns(raw, "no_such_column") : 
#>   Missing required columns in data: no_such_column
```
