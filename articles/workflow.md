# A complete workflow on the bundled synthetic data

[中文版
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/workflow-zh.md)

This page runs the whole of sleepcleanr from raw diary to review
verdict, and every code chunk is evaluated when the page is built. It
uses only a synthetic diary that ships with the package, so you can run
each chunk yourself and see the same output. No real participant data is
involved.

The steps are:

1.  look at the data and the configuration,
2.  check that the columns map onto what the pipeline expects,
3.  run the cleaning chain and read what it did,
4.  see which of the injected mistakes the rules flag, correct or miss,
5.  read the sleep metrics and check the thresholds against the diary
    itself,
6.  run the full pipeline and read its review verdict and audit trail.

## 1. The data and the configuration

The synthetic diary has one row per participant and night and the same
columns as a real study diary. It was built so that the rules have
something to find: 32 mistakes were injected into 280 nights, and a
second file lists exactly which night got which mistake. (The package’s
other synthetic diary, `synthetic_sleep_data.rds`, records the awake and
get-up times as the same value, so nearly every night is an allowed
equal-time night and nothing is detectable in it.)

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml",
                               package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data_demo.rds",
                           package = "sleepcleanr"))
truth <- utils::read.csv(system.file("extdata", "synthetic_sleep_data_demo_truth.csv",
                                     package = "sleepcleanr"))
dim(raw)
#> [1] 280  26
table(truth$error_type)
#> 
#>     awake_getup_swapped           bed_ampm_flip             extreme_sol 
#>                       5                       8                       4 
#> implausibly_short_sleep         sleep_ampm_flip          wake_ampm_flip 
#>                       4                       5                       6
head(raw[, c("pid", "day_num", "time_bed_am_hhmm", "time_bed_am_ampm",
             "time_sleep_am_hhmm", "time_awake_am_hhmm", "time_getup_am_hhmm")])
#>    pid day_num time_bed_am_hhmm time_bed_am_ampm time_sleep_am_hhmm
#> 1 1001       1            09:50               PM              10:22
#> 2 1002       1            11:20               PM              12:01
#> 3 1003       1            10:45               PM              10:55
#> 4 1004       1            11:05               PM              11:34
#> 5 1005       1             <NA>               PM               <NA>
#> 6 1006       1            12:05               AM              12:26
#>   time_awake_am_hhmm time_getup_am_hhmm
#> 1              06:01              06:11
#> 2              07:18              07:38
#> 3              05:41              05:56
#> 4              06:24              06:49
#> 5               <NA>               <NA>
#> 6              08:33              08:58
```

Times are written as a clock time (`hhmm`) plus an `ampm` column that
participants fill in themselves, so an AM/PM slip is one way a timestamp
goes wrong.

The configuration is a YAML file. Every threshold the rules use lives in
it, so a study can change a limit without changing code:

``` r
cfg_get("classification.metric_validation.sol.excessive_minutes", cfg = cfg)
#> [1] 120
cfg$data$tag
#> [1] "synth"
```

## 2. Do the columns match?

[`guess_column_mapping()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/guess_column_mapping.md)
proposes a mapping from your own column names to the names the pipeline
uses, and records every decision. It never guesses silently: a column
that fits two fields is marked `ambiguous` and left unmapped.

``` r
g <- guess_column_mapping(c("ID", "Day", "BedTime", "SleepTime", "SOL", "notes"))
subset(g$decisions, status == "matched",
       select = c(user_col, internal_col, confidence))
#>     user_col    internal_col confidence
#> 4        Day         day_num          1
#> 6         ID             pid          1
#> 7        SOL             sol          1
#> 11   BedTime   time_bed_hhmm          1
#> 15 SleepTime time_sleep_hhmm          1
```

[`validate_schema()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_schema.md)
then checks that the required columns are present. It stops with a
message naming the missing columns instead of letting a later step fail
for an unclear reason. The bundled data is already in the pipeline’s
names, so it returns without a message:

``` r
validate_schema(raw, cfg)
```

## 3. The cleaning chain

[`run_cleaning_chain()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_cleaning_chain.md)
runs the six steps that take a data frame in and give a data frame out:
timestamps, intervals, sequence normalisation, manual corrections,
duration corrections and metrics. The result is a `sleep_diary` object
that remembers what each step did.

``` r
diary <- quiet(in_dir(scratch, run_cleaning_chain(raw, cfg = cfg, verbose = FALSE)))
class(diary)
#> [1] "sleep_diary"
```

[`summary()`](https://rdrr.io/r/base/summary.html) is the audit trail of
the run, one row per step:

``` r
s <- summary(diary)
s[, c("step_id", "label", "n_rows_out", "n_cols_added")]
#> Pipeline chain summary
#> ------------------------------------------------------------
#>  step_id                label n_rows_out n_cols_added
#>        1            Load data        280            0
#>        2   Process timestamps        280            8
#>        3    Process intervals        280           27
#>        4   Normalize sequence        280            7
#>        6   Manual corrections        280           24
#>      6.5 Duration corrections        280            2
#>        7      Compute metrics        280           20
```

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
the cleaned rows. Each night has a `data_category`:

``` r
cleaned <- as.data.frame(diary)
table(cleaned$data_category)
#> 
#>         clean equal_time_ok         error    skipped_na       unusual 
#>           241            10             8            11            10
```

Most nights are `clean`. `error` and `unusual` nights are the ones a
person should look at. `equal_time_ok` nights have two consecutive times
that are the same (for example no minutes between getting into bed and
falling asleep), which is allowed, and `skipped_na` nights have too few
times to judge.

## 4. What the rules found

Because the mistakes were injected, we can check each one against what
the rules did with it. This joins the list of injected mistakes to the
cleaned data:

``` r
key <- function(d) paste(d$pid, d$day_num)
i <- match(key(truth), key(cleaned))
truth$category <- cleaned$data_category[i]
truth$fixed_by <- cleaned$correction_type[i]
table(truth$error_type, truth$category)
#>                          
#>                           clean error unusual
#>   awake_getup_swapped         5     0       0
#>   bed_ampm_flip               0     8       0
#>   extreme_sol                 4     0       0
#>   implausibly_short_sleep     0     0       4
#>   sleep_ampm_flip             5     0       0
#>   wake_ampm_flip              0     0       6
```

Three things happen to an injected mistake:

- **Flagged.** A bed time written as PM instead of AM puts the bed time
  about 12 hours after the sleep time. All of these nights are `error`.
  A wake time with the wrong AM/PM, or a night that ends two hours after
  it began, is `unusual`. The chain flags them; it does not decide what
  the true time was.
- **Corrected automatically.** When the awake and get-up times are
  swapped, the automatic step puts them back:

``` r
table(truth$fixed_by[truth$error_type == "awake_getup_swapped"], useNA = "ifany")
#> 
#> awake_getup_swap_3h 
#>                   5
```

- **Not flagged here.** A very long reported sleep-onset latency is not
  a timestamp problem, so the chain leaves it as `clean`; the full
  pipeline in section 6 picks it up with its metric checks. The five
  wrong AM/PM entries on the sleep time are not flagged at all, here or
  in the full pipeline. That is a limit of the rules worth knowing, and
  it is why the list of injected mistakes is worth keeping.

The flagged nights are what a person reviews. In a real run the pipeline
writes them to review worksheets, and the person writes the correction
into a file whose columns look like this:

``` r
stub <- utils::read.csv(system.file("extdata", "stub_error_corrections.csv",
                                    package = "sleepcleanr"))
names(stub)
#>  [1] "pid"                      "day_num"                 
#>  [3] "row_id"                   "problem_humanidentified" 
#>  [5] "solution_humanidentified" "column_to_correct"       
#>  [7] "correct_value"            "column_to_correct_2"     
#>  [9] "correct_value_2"          "review_resolution"       
#> [11] "resolved_at"              "resolved_by"
```

The corrections are applied in the next run, and the step ledger
(section 6) counts how many records each step corrected.

## 5. Metrics and flag standards

The chain ends by computing the standard sleep metrics from the
corrected times.

``` r
metrics <- cleaned[, c("sleep_duration_h", "sol_h", "waso_h", "sleep_efficiency_pct")]
summary(metrics)
#>  sleep_duration_h     sol_h               waso_h       sleep_efficiency_pct
#>  Min.   : 0.400   Min.   :-11.90000   Min.   :0.0000   Min.   : 20.00      
#>  1st Qu.: 5.783   1st Qu.:  0.28333   1st Qu.:0.1833   1st Qu.: 83.48      
#>  Median : 6.450   Median :  0.43333   Median :0.4750   Median : 87.86      
#>  Mean   : 6.763   Mean   :  0.08922   Mean   :0.4839   Mean   : 87.03      
#>  3rd Qu.: 7.400   3rd Qu.:  0.60000   3rd Qu.:0.7333   3rd Qu.: 92.16      
#>  Max.   :20.017   Max.   :  1.00000   Max.   :1.6000   Max.   :100.00      
#>  NAs    :15       NAs    :11                           NAs    :15
```

[`evaluate_all_standards()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/evaluate_all_standards.md)
labels every night against each standard at once:

``` r
labels <- evaluate_all_standards(cleaned, cfg)
names(labels)
#> [1] "data_category"    "flag_severity"    "duration_extreme" "checkforerrors"  
#> [5] "field_misentry"
table(labels$flag_severity)
#> 
#>                 Clean Minor issues (1 flag) 
#>                   275                     5
```

The SOL and WASO severity flags are descriptive: `flag_severity` feeds
no correction path, so they only send records to human review. The diary
has no second, independent measure of SOL or WASO to check the
thresholds against (the sleep-time item is when the person tried to
sleep, so the bedtime-to-sleep interval is not a SOL).
[`bland_altman()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/bland_altman.md)
is for studies that have one, such as actigraphy.

## 6. The full pipeline

The chain covers the parts that are data in, data out.
[`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
adds loading, the review worksheets, the automatic detection step, the
cross-participant check, the figures and the delivered datasets. Point
the configuration at the demo diary, switch off the human-review files
(none exist here), and run it in a directory you choose. It takes about
20 seconds:

``` r
proj <- file.path(scratch, "project")
dir.create(proj, showWarnings = FALSE)

cfg$data$files$main  <- system.file("extdata", "synthetic_sleep_data_demo.rds",
                                    package = "sleepcleanr")
cfg$data$files$extra <- system.file("extdata", "synthetic_ema_data.csv",
                                    package = "sleepcleanr")
for (f in c("manual_error", "manual_unusual", "manual_nap_exercise",
            "manual_metric_duration", "manual_metric_accept", "second_review")) {
  cfg$data$files[[f]] <- NULL
}
ok <- quiet(run_pipeline(config = cfg, project_dir = proj, verbose = FALSE))
head(list.files(file.path(proj, "output")), 10)
#>  [1] "appendix_step_ledger.csv"           "audit_integrity_report.csv"        
#>  [3] "cleaned_data_final.csv"             "cleaned_data_final.rds"            
#>  [5] "cleaned_data_full.rds"              "cleaned_data_prepostcorrection.csv"
#>  [7] "cleaned_data_prepostcorrection.rds" "column_dictionary_gaps.csv"        
#>  [9] "corrected_ema_data.rds"             "correction_status_final.csv"
```

The results of the last run are kept in the package, not in your global
environment, and
[`pipeline_results()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/pipeline_results.md)
returns them:

``` r
res <- pipeline_results()
names(res)
#> [1] "corrected_ema_data"     "review_output"          "checkforerrors_summary"
#> [4] "pipeline_config"        "review_status"          "review_verdict"
dim(res$corrected_ema_data)
#> [1] 280 112
```

[`review_verdict()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/review_verdict.md)
answers the question a reviewer asks first: is the human review
finished? It counts the records still needing review against the limit
in the configuration. Here it is not finished, because the flagged
nights have not been reviewed and no corrections were supplied:

``` r
review_verdict()
#> Review NOT DONE (done when needs_review <= 0)
#>   needs_review      8
#>   not_incorporated  10
#>   incorporated      0
#>   Manual corrections were not applied in this run: nothing could be incorporated.
```

How many of the 32 injected mistakes end up in front of a reviewer? The
pipeline’s own review flag answers that:

``` r
w <- res$review_output$data_with_flags
truth$needs_review <- w$needs_review_flag[match(key(truth), key(w))]
table(truth$error_type, truth$needs_review)
#>                          
#>                           FALSE TRUE
#>   awake_getup_swapped         5    0
#>   bed_ampm_flip               0    8
#>   extreme_sol                 0    4
#>   implausibly_short_sleep     0    4
#>   sleep_ampm_flip             5    0
#>   wake_ampm_flip              0    6
```

The step ledger records, after every step, how many nights fall in each
category. It is the place to look when you need to say what the pipeline
did to the data and in what order:

``` r
ledger <- get_step_ledger_wide("data_category")
ledger[!is.na(ledger$skipped_na), c("step_id", "label", "clean", "unusual",
                                    "equal_time_ok", "error", "skipped_na")]
#>     step_id                   label clean unusual equal_time_ok error
#> 93        4      Normalize sequence     0       0             0     0
#> 116       5        Classify records     0       0             0     0
#> 139    5.75 Second-review consensus     0       0             0     0
#> 162       6      Manual corrections   241      10            10     8
#> 185     6.5    Duration corrections   241      10            10     8
#> 208       7         Compute metrics   241      10            10     8
#> 231       8             Auto-detect   241      10            10     8
#> 254     8.5 Cross-participant check   241      10            10     8
#>     skipped_na
#> 93          11
#> 116         11
#> 139         11
#> 162         11
#> 185         11
#> 208         11
#> 231         11
#> 254         11
```

The workflow figure summarises the same run for a methods section. It is
also saved under `figures/` in the project directory:

``` r
in_dir(proj, quiet(print(figure_pipeline_workflow())))
```

![](workflow_files/figure-html/figure-1.png)![](workflow_files/figure-html/figure-2.png)

## Where to go next

- To run it on your own data, start with the *Getting started* and
  *Input data and configuration* vignettes.
- The *Error catalog* lists every error type the rules look for and how
  each is corrected.
- The *Interpreting output* and *Output files* vignettes describe each
  file the full pipeline writes.
