# Load pipeline configuration

Reads a YAML config file and returns a list of settings. Falls back to
the bundled default config if no file is specified.

## Usage

``` r
load_config(config_file = NULL)
```

## Arguments

- config_file:

  Character. Path to a YAML config file, or NULL to use the bundled
  default (`inst/config_default.yaml`).

## Value

List of pipeline configuration values.

## Examples

``` r
cfg <- load_config()                 # the bundled defaults
names(cfg)
#>  [1] "pipeline"            "data"                "column_mapping"     
#>  [4] "timestamp"           "review"              "second_review"      
#>  [7] "manual_corrections"  "duration_clock_rule" "normalize"          
#> [10] "cross_participant"   "classification"      "output"             
#> [13] "visualization"      
# or one of your own: cfg <- load_config("my_study.yaml")
```
