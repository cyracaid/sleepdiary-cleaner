# Validate config file paths for R code expressions

Checks that data file paths in the config are absolute paths, not R
expressions like paste0(...) or file.path(...). Call during pipeline
setup to catch config errors early.

## Usage

``` r
validate_no_r_code_in_paths(cfg)
```

## Arguments

- cfg:

  Config list (from load_config)

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
# the bundled config has plain file names, so this returns without error
validate_no_r_code_in_paths(cfg)
```
