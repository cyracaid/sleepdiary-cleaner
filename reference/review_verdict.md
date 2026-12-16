# Is the review done, by the user's rule?

Counts the rows of a review status table in each state and compares the
number of \`needs_review\` rows with
\`review.done_when.max_needs_review\`. The answer depends only on the
table and the config.

## Usage

``` r
review_verdict(status = NULL, cfg = NULL)
```

## Arguments

- status:

  A review status table (as written to \`review_status.csv\`), or NULL
  for the last run's (from \[pipeline_results()\]).

- cfg:

  A configuration list, or NULL for the last run's config.

## Value

A list of class \`review_verdict\` with \`done\` (TRUE/FALSE),
\`counts\` (named integer: needs_review, not_incorporated,
incorporated), \`rule\` and \`manual_applied\` (NA when not known).

## Examples

``` r
if (FALSE) { # \dontrun{
# Needs a full pipeline run first (about 20 s), so checks do not run it.
proj <- file.path(tempdir(), "sleepcleanr_demo")
dir.create(proj)
run_synthetic_demo(project_dir = proj, verbose = FALSE)   # about 20 s
review_verdict()
# or for a status table you read from disk:
# review_verdict(read.csv(file.path(proj, "review_status.csv")), cfg = cfg)
} # }
```
