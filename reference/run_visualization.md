# Run only the visualization stage on already-cleaned data

Loads config + inputs and regenerates the diagnostic figures.

## Usage

``` r
run_visualization(config = NULL, project_dir = ".")
```

## Arguments

- config:

  Character or list. Path to a config YAML, a configuration list (from
  [`load_config()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/load_config.md)),
  or NULL for the bundled default.

- project_dir:

  Character. Path to the project root. Default ".".

## Value

Invisibly TRUE.

## Examples

``` r
if (FALSE) { # \dontrun{
# Needs a full pipeline run first (about 20 s), so checks do not run it.
proj <- file.path(tempdir(), "sleepcleanr_demo")
dir.create(proj)
run_synthetic_demo(project_dir = proj, verbose = FALSE)   # about 20 s
run_visualization(config = pipeline_results()$pipeline_config, project_dir = proj)
} # }
```
