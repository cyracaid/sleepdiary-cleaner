# Figure 2 — Effect of cleaning (before vs after)

Three-panel figure showing what cleaning actually changed.

## Usage

``` r
figure_cleaning_effect()
```

## Value

The combined `ggplot` object, invisibly. Called for its side effect of
writing `figures/Figure_2_Cleaning_Effect.png`.

## Details

The three panels are:

- A:

  Bedtime-to-try-sleep interval before versus after correction, drawn as
  a combined boxplot and violin. The interval is not SOL: the sleep item
  is the time the person tried to sleep, and SOL follows it (Carney et
  al., 2012).

- B:

  TST distribution after cleaning, stacked by flag severity.

- C:

  Individual record changes — the interval before versus after
  correction, coloured by correction type (automatic, manual,
  unchanged). This panel is the one that shows only corrected
  observations moved.

Takes no arguments. All data is extracted from `corrected_ema_data` in
the global environment, so the pipeline must have been run first —
otherwise the function stops with an explanatory message.

Requires the patchwork package for the combined layout.

## See also

[`figure_pipeline_workflow`](https://cyracaid.github.io/sleepdiary-cleaner/reference/figure_pipeline_workflow.md)
for the companion flow diagram, and
[`run_pipeline`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
to produce the required input.

## Examples

``` r
if (FALSE) { # \dontrun{
# Needs a full pipeline run first (about 20 s), so checks do not run it.
proj <- file.path(tempdir(), "sleepcleanr_demo")
dir.create(proj)
run_synthetic_demo(project_dir = proj, verbose = FALSE)   # about 20 s
# the figure is also saved under figures/ in the working directory
owd <- setwd(proj)
figure_cleaning_effect()
setwd(owd)
} # }
```
