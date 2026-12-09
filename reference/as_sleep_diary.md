# Coerce a data frame into a sleep_diary

Coerce a data frame into a sleep_diary

## Usage

``` r
as_sleep_diary(x, ...)
```

## Arguments

- x:

  A data frame, or an existing sleep_diary (returned unchanged).

- ...:

  Passed to
  [`new_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/new_sleep_diary.md).

## Value

A `sleep_diary` object.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
x <- as_sleep_diary(raw, step_id = "1", step_label = "Load data", cfg = cfg)
is_sleep_diary(x)
#> [1] TRUE
# an existing sleep_diary is returned unchanged
identical(as_sleep_diary(x), x)
#> [1] TRUE
```
