# Guess column mapping from raw column names

Data-first schema inference for
[`clean_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/clean_sleep_diary.md).
Every inference decision is recorded (the package never silently infers
schema): each input column gets a row with the matched internal field,
the rule that matched, a confidence, a status, and the candidate set
when ambiguous.

## Usage

``` r
guess_column_mapping(cols)
```

## Arguments

- cols:

  Character vector of raw column names.

## Value

A list with two elements:

- decisions:

  data.frame, one row per input column: user_col, internal_col,
  match_rule, confidence, status, candidate_set.

- mapping:

  list in the config `column_mapping` shape, ready to merge into a
  config for
  [`adapt_columns()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/adapt_columns.md).

## Details

Matching is deterministic: exact alias match (confidence 1.0) wins over
semantic substring match (0.6). A column that ties between two internal
fields is marked `ambiguous` with its candidate set and is NOT mapped.
Required schema fields with no matching column are marked `absent` so
[`validate_schema()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_schema.md)
can fail loudly instead of guessing.

## Examples

``` r
g <- guess_column_mapping(c("ID", "Day", "BedTime", "SleepTime", "SOL", "notes"))
subset(g$decisions, status == "matched", select = c(user_col, internal_col, confidence))
#>     user_col    internal_col confidence
#> 4        Day         day_num          1
#> 6         ID             pid          1
#> 7        SOL             sol          1
#> 11   BedTime   time_bed_hhmm          1
#> 15 SleepTime time_sleep_hhmm          1
# the mapping part can be merged into a config's column_mapping
names(g$mapping)
#> [1] "identifiers" "timestamp"   "duration"    "waso_count"  "substance"  
```
