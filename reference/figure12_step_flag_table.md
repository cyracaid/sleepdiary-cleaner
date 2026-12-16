# F15 — Step x Flag ledger table

Replaces the coarse A-E bar chart. Renders one row per pipeline step
and, against the shared final standards, shows how each flag family is
generated and reduced across steps. "not computable at this step" shows
as "—".

## Usage

``` r
figure12_step_flag_table(
  cfg = NULL,
  output_dir = ".",
  save_png = NULL,
  filename = "F15"
)
```

## Arguments

- cfg:

  Pipeline configuration list.

- output_dir:

  Directory for saving output PNG.

- save_png:

  Optional save function for PNG output.

- filename:

  Output PNG filename without extension.

## Details

Drop-in: replace the current F15 block in sleep_visualization.R with a
call to \`figure12_step_flag_table(cfg = cfg, output_dir = output_dir,
save_png = save_png)\`.

## Examples

``` r
if (FALSE) { # \dontrun{
# Needs a full pipeline run first (about 20 s), so checks do not run it.
proj <- file.path(tempdir(), "sleepcleanr_demo")
dir.create(proj)
run_synthetic_demo(project_dir = proj, verbose = FALSE)   # about 20 s
res <- pipeline_results()
out <- file.path(proj, "figures")
dir.create(out)
figure12_step_flag_table(cfg = res$pipeline_config, output_dir = out)
} # }
```
