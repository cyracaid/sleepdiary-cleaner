# Clean a sleep diary: data-first entry point

One-call entry for new users: give it a file or a data.frame, get back
the cleaned data plus a full provenance manifest. No config file
required – column names are inferred
([`guess_column_mapping()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/guess_column_mapping.md))
and every schema decision is recorded, never silently guessed.

## Usage

``` r
clean_sleep_diary(data, config = NULL, dry_run = FALSE, project_dir = ".", ...)
```

## Arguments

- data:

  Character or data.frame. Path to a .csv / .rds / .xlsx file, or an
  in-memory data.frame. Ignored columns are left untouched; the raw
  input is never modified.

- config:

  Character or list or NULL. YAML config path, config list, or NULL to
  use the bundled defaults (recommended for first runs).

- dry_run:

  Logical. If TRUE, stop after input hashing + schema detection + column
  mapping + config resolution: print the mapping preview and write
  `dry_run_manifest.json`, but do NOT run the pipeline and do NOT write
  any cleaned dataset.

- project_dir:

  Character. Working directory for the run (default ".").

- ...:

  Additional arguments passed to
  [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md).

## Value

A 6-field list (see Description).

## Details

The returned object is a stable 6-field list:

- cleaned:

  Cleaned Dataset A as a data.frame. NULL when `dry_run = TRUE`.

- config:

  The full effective config used (defaults + overrides).

- guesses:

  Per-column mapping decisions from
  [`guess_column_mapping()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/guess_column_mapping.md).

- ledger:

  Per-step flag ledger (step_id, label, n_total, standard, category,
  count, n_corrected, n_suppressed).

- outputs:

  Named list of output file paths.

- manifest:

  The provenance manifest (also written to `outputs$manifest_json`).

## Examples

``` r
# \donttest{
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
# Preview how the columns would be mapped, without cleaning anything
proj <- file.path(tempdir(), "sleepcleanr_dry_run")
dir.create(proj)
preview <- clean_sleep_diary(raw, dry_run = TRUE, project_dir = proj)
#> 
#> [clean_sleep_diary] Inferred column mapping (recorded in manifest; not silent):
#>                                       user_col    internal_col
#>                                           <NA>         alcohol
#>                                           <NA>        caffeine
#>                                      StartDate        date_bed
#>                                        day_num            <NA>
#>                exercisetoday_PM_totalmin_Light            <NA>
#>             exercisetoday_PM_totalmin_Moderate            <NA>
#>             exercisetoday_PM_totalmin_Vigorous            <NA>
#>             exercisetoday_PM_totalmin_Strength            <NA>
#>                                           <NA>             nap
#>                                            pid            <NA>
#>                                         row_id            <NA>
#>              duration_totalmin_sol_estimate_am             sol
#>                                           <NA> time_awake_ampm
#>                             time_awake_am_hhmm            <NA>
#>                             time_awake_am_ampm            <NA>
#>                                           <NA>   time_bed_ampm
#>                               time_bed_am_hhmm            <NA>
#>                               time_bed_am_ampm            <NA>
#>                                           <NA> time_getup_ampm
#>                             time_getup_am_hhmm            <NA>
#>                             time_getup_am_ampm            <NA>
#>                                           <NA> time_sleep_ampm
#>                             time_sleep_am_hhmm            <NA>
#>                             time_sleep_am_ampm            <NA>
#>             duration_totalmin_waso_estimate_am            waso
#>                                           <NA>      waso_count
#>                 duration_totalmin_napstoday_PM            <NA>
#>                           num_waso_estimate_am            <NA>
#>                                    num_waso_am            <NA>
#>  caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1            <NA>
#>           alcoholtoday_PM_NumAlcoholicDrinks_1            <NA>
#>          match_rule confidence    status
#>            no_input        0.0    absent
#>            no_input        0.0    absent
#>          exact_name        1.0   matched
#>          exact_name        1.0 ambiguous
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6 ambiguous
#>            no_input        0.0    absent
#>          exact_name        1.0 ambiguous
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6   matched
#>            no_input        0.0    absent
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6 ambiguous
#>            no_input        0.0    absent
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6 ambiguous
#>            no_input        0.0    absent
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6 ambiguous
#>            no_input        0.0    absent
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6 ambiguous
#>  semantic_substring        0.6   matched
#>            no_input        0.0    absent
#>       ambiguous_tie        0.6 ambiguous
#>       ambiguous_tie        0.6 ambiguous
#>       ambiguous_tie        0.6 ambiguous
#>       ambiguous_tie        0.6 ambiguous
#>       ambiguous_tie        0.6 ambiguous
#>                                                                                                                                             candidate_set
#>                                                                                                                                                          
#>                                                                                                                                                          
#>                                                                                                                                                          
#>  day_num | exercisetoday_PM_totalmin_Light | exercisetoday_PM_totalmin_Moderate | exercisetoday_PM_totalmin_Vigorous | exercisetoday_PM_totalmin_Strength
#>  day_num | exercisetoday_PM_totalmin_Light | exercisetoday_PM_totalmin_Moderate | exercisetoday_PM_totalmin_Vigorous | exercisetoday_PM_totalmin_Strength
#>  day_num | exercisetoday_PM_totalmin_Light | exercisetoday_PM_totalmin_Moderate | exercisetoday_PM_totalmin_Vigorous | exercisetoday_PM_totalmin_Strength
#>  day_num | exercisetoday_PM_totalmin_Light | exercisetoday_PM_totalmin_Moderate | exercisetoday_PM_totalmin_Vigorous | exercisetoday_PM_totalmin_Strength
#>  day_num | exercisetoday_PM_totalmin_Light | exercisetoday_PM_totalmin_Moderate | exercisetoday_PM_totalmin_Vigorous | exercisetoday_PM_totalmin_Strength
#>                                                                                                                                                          
#>                                                                                                                                              pid | row_id
#>                                                                                                                                              pid | row_id
#>                                                                                                                                                          
#>                                                                                                                                                          
#>                                                                                                                   time_awake_am_hhmm | time_awake_am_ampm
#>                                                                                                                   time_awake_am_hhmm | time_awake_am_ampm
#>                                                                                                                                                          
#>                                                                                                                       time_bed_am_hhmm | time_bed_am_ampm
#>                                                                                                                       time_bed_am_hhmm | time_bed_am_ampm
#>                                                                                                                                                          
#>                                                                                                                   time_getup_am_hhmm | time_getup_am_ampm
#>                                                                                                                   time_getup_am_hhmm | time_getup_am_ampm
#>                                                                                                                                                          
#>                                                                                                                   time_sleep_am_hhmm | time_sleep_am_ampm
#>                                                                                                                   time_sleep_am_hhmm | time_sleep_am_ampm
#>                                                                                                                                                          
#>                                                                                                                                                          
#>                                                                                                                                             day_num | nap
#>                                                                                                                                         waso | waso_count
#>                                                                                                                                         waso | waso_count
#>                                                                                                                                        day_num | caffeine
#>                                                                                                                                         day_num | alcohol
#> 
#> [clean_sleep_diary] No input column matched required field(s): alcohol, caffeine, nap, time_awake_ampm, time_bed_ampm, time_getup_ampm, time_sleep_ampm, waso_count
#> 
#> [dry_run] Stopped after config resolution. Wrote /tmp/RtmpvSLw38/sleepcleanr_dry_run/output/dry_run_manifest.json (no data written).
head(preview$guesses$decisions)
#> NULL
names(preview)
#> [1] "cleaned"  "config"   "guesses"  "ledger"   "outputs"  "manifest"
# }
```
