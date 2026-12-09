# A complete workflow on the bundled synthetic data

[中文版
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/workflow-zh.md)

This page runs the whole of sleepcleanr from raw diary to review
verdict, and every code chunk is evaluated when the page is built. It
uses only the synthetic diary that ships with the package, so you can
run each chunk yourself and see the same output. No real participant
data is involved.

The steps are:

1.  look at the data and the configuration,
2.  check that the columns map onto what the pipeline expects,
3.  run the cleaning chain and read what it did,
4.  see what the rules flag when a diary contains a time error,
5.  read the sleep metrics and check the thresholds against the diary
    itself,
6.  run the full pipeline and read its review verdict and audit trail.

## 1. The data and the configuration

The synthetic diary has one row per participant and night and the same
columns as a real study diary. It contains few detectable errors, which
is why section 4 adds some.

``` r
cfg <- load_config(system.file("extdata", "synthetic_config.yaml",
                               package = "sleepcleanr"))
raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds",
                           package = "sleepcleanr"))
dim(raw)
#> [1] 280  26
head(raw[, c("pid", "day_num", "time_bed_am_hhmm", "time_bed_am_ampm",
             "time_sleep_am_hhmm", "time_awake_am_hhmm", "time_getup_am_hhmm")])
#>    pid day_num time_bed_am_hhmm time_bed_am_ampm time_sleep_am_hhmm
#> 1 1001       1            12:20               AM              12:41
#> 2 1002       1            10:50                l              11:15
#> 3 1003       1            11:45               PM              12:06
#> 4 1004       1            01:45                C              01:45
#> 5 1005       1            12:45                C              01:50
#> 6 1006       1            01:20                C              01:55
#>   time_awake_am_hhmm time_getup_am_hhmm
#> 1              09:05              09:05
#> 2              09:50              09:50
#> 3              06:00              06:00
#> 4              09:40              09:40
#> 5              08:15              08:15
#> 6              09:25              09:25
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
#> equal_time_ok    skipped_na 
#>           266            14
```

Most nights in this small set are `equal_time_ok`: a diary time that
equals the next one (for example waking and getting up at the same time)
is allowed, not an error. `skipped_na` rows have too few times to be
judged.

## 4. What a time error looks like

A diary with no mistakes would show you nothing, so this section adds
three. It takes three nights where the participant wrote the bed time as
PM and changes it to AM, the kind of slip a self-filled diary is prone
to. The raw object is not modified; the change is made on a copy.

``` r
broken <- raw
rows <- which(broken$time_bed_am_ampm == "PM")[1:3]
broken$time_bed_am_ampm[rows] <- "AM"

diary2 <- quiet(in_dir(scratch, run_cleaning_chain(broken, cfg = cfg, verbose = FALSE)))
cleaned2 <- as.data.frame(diary2)
table(cleaned2$data_category)
#> 
#> equal_time_ok         error    skipped_na 
#>           263             3            14
cleaned2[rows, c("pid", "day_num", "data_category", "bed_sleep_diff_h")]
#>     pid day_num data_category bed_sleep_diff_h
#> 3  1003       1         error        -11.65000
#> 16 1016       1         error        -11.56667
#> 17 1017       1         error        -11.56667
```

The three nights are now `error`: the bed time came out about 11.6 hours
*after* the sleep time, which the rules read as an out-of-order night.
The chain flags them; it does not decide what the true time was. That
decision is the human-in-the-loop step. In a real run the pipeline
writes the flagged nights to review worksheets, and a person writes the
correction into a file whose columns look like this:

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

## 5. Metrics and a check on the thresholds

The chain ends by computing the standard sleep metrics from the
corrected times.

``` r
metrics <- cleaned[, c("sleep_duration_h", "sol_h", "waso_h", "sleep_efficiency_pct")]
summary(metrics)
#>  sleep_duration_h     sol_h            waso_h       sleep_efficiency_pct
#>  Min.   : 2.367   Min.   :0.0000   Min.   :0.0000   Min.   : 56.40      
#>  1st Qu.: 5.350   1st Qu.:0.2667   1st Qu.:0.1833   1st Qu.: 80.39      
#>  Median : 6.417   Median :0.5167   Median :0.4500   Median : 87.12      
#>  Mean   : 6.407   Mean   :0.5232   Mean   :0.5064   Mean   : 85.35      
#>  3rd Qu.: 7.667   3rd Qu.:0.7333   3rd Qu.:0.7667   3rd Qu.: 91.97      
#>  Max.   :10.500   Max.   :1.5167   Max.   :1.6333   Max.   :100.00      
#>  NAs    :23       NAs    :14       NAs    :3        NAs    :23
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
#>                   Clean Major issues (2+ flags)   Minor issues (1 flag) 
#>                     240                       8                      32
```

The thresholds are choices, so sleepcleanr offers a check that they are
not tighter than the diary’s own noise.
[`bland_altman()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/bland_altman.md)
compares the sleep-onset latency a participant reported with the one
computed from their timestamps:

``` r
ba <- bland_altman(cleaned,
                   reported_col = "duration_totalmin_sol_estimate_am_mincalc",
                   computed_col = "self_diffcalc_sol_minutes",
                   label = "SOL (min)")
round(c(bias = ba$bias, lower = ba$lower_loa, upper = ba$upper_loa), 1)
#>  bias lower upper 
#>   0.5 -17.3  18.2
plot(ba)
```

![](workflow_files/figure-html/bland-altman-1.png)

[`validate_thresholds()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_thresholds.md)
turns that into a verdict for each threshold in the configuration. A
threshold well above the 95% limits of agreement is safe; one close to
them would flag measurement noise:

``` r
validate_thresholds(cleaned, cfg)
#> 
#> === Threshold Validation via Bland-Altman ===
#> 
#>    Bland-Altman threshold validation summary 
#>    -------------------------------------------------- 
#>    SOL BA:  bias +0.5 min,  95% LoA [-17.3, +18.2],  half-width 17.8 min,  n = 260 
#>    WASO BA: bias -12.9 min, 95% LoA [-42.2, +16.4], half-width 29.3 min, n = 257 
#>    -------------------------------------------------- 
#>    Rule: threshold / half-width >= 3 means safe (above measurement noise). 
#>    SE and ratio thresholds have no self-report counterpart and are shown 
#>    for completeness but cannot be validated by Bland-Altman alone. 
#> 
#>   Threshold                      Value    LoA HW   Ratio   Assessment
#> -----------------------------------------------------------------------------------------------
#>   SOL excessive (error)         120 min  17.8 min    6.8x   CONSERVATIVE -- flags only extreme outliers
#>   SOL high (severity)            60 min  17.8 min    3.4x   SAFE -- well above measurement noise
#>   WASO high (severity)           90 min  29.3 min    3.1x   SAFE -- well above measurement noise
#>   SE poor (severity)             70 %          --      --   N/A -- no BA data
#>   TST/TIB ratio min            0.50 ratio        --      --   N/A -- no BA data
#>   TST/TIB ratio max            1.00 ratio        --      --   N/A -- no BA data
```

The comparison is advisory. Both quantities come from the same
self-report, so the bias is agreement between two ways of processing one
source, not accuracy against a device.

## 6. The full pipeline

The chain covers the parts that are data in, data out.
[`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
adds loading, the review worksheets, the automatic detection step, the
cross-participant check, the figures and the delivered datasets.
[`run_synthetic_demo()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_synthetic_demo.md)
runs it on the bundled data in a directory you choose (it takes about 20
seconds):

``` r
proj <- file.path(scratch, "project")
dir.create(proj, showWarnings = FALSE)
ok <- quiet(run_synthetic_demo(project_dir = proj, verbose = FALSE))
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
in the configuration:

``` r
review_verdict()
#> Review DONE (done when needs_review <= 0)
#>   needs_review      0
#>   not_incorporated  0
#>   incorporated      0
#>   Manual corrections were not applied in this run: nothing could be incorporated.
```

The step ledger records, after every step, how many nights fall in each
category. It is the place to look when you need to say what the pipeline
did to the data and in what order:

``` r
ledger <- get_step_ledger_wide("data_category")
ledger[!is.na(ledger$skipped_na), c("step_id", "label", "clean", "equal_time_ok",
                                    "error", "skipped_na")]
#>     step_id                   label clean equal_time_ok error skipped_na
#> 93        4      Normalize sequence     0             0     0         14
#> 116       5        Classify records     0             0     0         14
#> 139    5.75 Second-review consensus     0             0     0         14
#> 162       6      Manual corrections     0           266     0         14
#> 185     6.5    Duration corrections     0           266     0         14
#> 208       7         Compute metrics     0           266     0         14
#> 231       8             Auto-detect     0           266     0         14
#> 254     8.5 Cross-participant check     0           266     0         14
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
