# The review rules in force for a config

Reads the \`review:\` block of a config and fills any key the config
leaves out with the bundled default. Nothing else decides these values.

## Usage

``` r
review_rules(cfg = NULL)
```

## Arguments

- cfg:

  A configuration list from \[load_config()\], or NULL for the defaults.

## Value

A list with \`clean_categories\` (from \`review.clean_categories\`),
\`max_needs_review\`, \`step8_flags_need_review\`,
\`missing_times_ok_after_manual\`, \`fail_if_not_done\`, \`suggestions\`
and \`suggestion_default\`.

## Examples

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
rules <- review_rules(cfg)
rules$clean_categories
#> [1] "clean"              "equal_time_ok"      "reasonable_unusual"
rules$max_needs_review
#> [1] 0
```
