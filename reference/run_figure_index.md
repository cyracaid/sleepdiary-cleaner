# Regenerate the figure_index.png contact sheet

Regenerate the figure_index.png contact sheet

## Usage

``` r
run_figure_index(viz_dir = "latest_visualization")
```

## Arguments

- viz_dir:

  Character. Path to the figure run directory. Default
  `"latest_visualization"`.

## Value

Invisibly TRUE.

## Examples

``` r
if (FALSE) { # \dontrun{
# Needs a full pipeline run first (about 20 s), so checks do not run it.
proj <- file.path(tempdir(), "sleepcleanr_demo")
dir.create(proj)
# smaller thumbnails: the full-size sheet needs more memory than a check machine has
options(sleepcleanr.figure_index_thumb_w = 600L)
run_synthetic_demo(project_dir = proj, verbose = FALSE)   # about 20 s
viz <- list.files(proj, "^latest_visualization", full.names = TRUE)[1]
run_figure_index(viz)
} # }
```
