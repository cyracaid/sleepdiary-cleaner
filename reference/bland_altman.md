# Bland-Altman agreement between two measures of the same sleep metric

`bland_altman()` compares two measures of the same quantity using the
Bland-Altman (1986) method: bias, 95% limits of agreement and a
proportional-bias test. It is advisory only: it does not modify data and
is never fed back into the pipeline decision tree.

The pipeline no longer runs it (2026-12-10). The two columns must
measure the same quantity independently. In a diary that asks when the
person *tried* to go to sleep, reported SOL and the
bedtime-to-sleep-time interval (`self_diffcalc_sol_minutes`) are
different spans, and the average awakening length
(`avg_waso_estimate_am_minutes`) is derived from the reported WASO, so
neither is a valid pair. Use it where a second measure exists, such as
actigraphy against the diary. Limits of agreement describe consistency,
never accuracy against a gold standard.

## Usage

``` r
bland_altman(data, reported_col, computed_col,
             label = "Metric", loa_ci = FALSE)
```

## Arguments

- data:

  A data frame holding both measures.

- reported_col:

  Name of the column with the first measure, usually the self-report.

- computed_col:

  Name of the column with the second, independent measure.

- label:

  Human-readable metric name for plot titles.

- loa_ci:

  Logical. Compute 95% CI for limits of agreement.

## Value

A list with components `bias`, `lower_loa`, `upper_loa`, `prop_bias_p`,
`n_pairs` and `plot`.

## References

Bland, J. M. and Altman, D. G. (1986). Statistical methods for assessing
agreement between two methods of clinical measurement. *The Lancet*,
327(8476), 307-310.

## Examples

``` r
# Diary TST against a second, independent measure (simulated here).
set.seed(1)
diary  <- round(rnorm(200, 420, 60))
device <- round(diary - 25 + rnorm(200, 0, 30))
d <- data.frame(tst_diary = diary, tst_device = device)
ba <- bland_altman(d, reported_col = "tst_diary", computed_col = "tst_device",
                   label = "TST (min)")
ba$bias
#> [1] -23.835
c(ba$lower_loa, ba$upper_loa)
#> [1] -83.31908  35.64908
```
