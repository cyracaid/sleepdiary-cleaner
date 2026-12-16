# 完整工作流：用自带的合成数据（中文）

[English
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/workflow.md)

本页从原始日记一直跑到审查结论，把 sleepcleanr
完整走一遍，每个代码块在构建页面时都会被执行。它只用包自带的一份合成日记，所以你可以自己运行每个代码块，得到同样的输出。不涉及任何真实被试数据。

步骤如下：

1.  看数据和配置，
2.  检查列能否对上管线预期的名字，
3.  跑清洗链，读懂它做了什么，
4.  看注入的错误里，规则标出、修正和漏掉了哪些，
5.  读睡眠指标，并用日记自身的数据检验阈值，
6.  跑完整管线，读它的审查结论和审计轨迹。

## 1. 数据和配置

合成日记每个被试每晚一行，列与真实研究日记相同。它是为了让规则有东西可检测而造的：280
晚里注入了 32
个错误，另有一个文件准确列出了哪一晚被注入了哪种错误。（包里的另一份合成日记
`synthetic_sleep_data.rds`
把醒来时间和起床时间记成同一个值，几乎每晚都属于允许的”时间相同”，里面什么也检测不出来。）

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

时间由钟点（`hhmm`）和一列由被试自己填的 `ampm` 组成，所以 AM/PM
填错是时间戳出错的一种方式。

配置是一个 YAML
文件。规则用到的每个阈值都在里面，所以研究可以改动界限而不改代码：

``` r
cfg_get("classification.metric_validation.sol.excessive_minutes", cfg = cfg)
#> [1] 120
cfg$data$tag
#> [1] "synth"
```

## 2. 列对得上吗？

[`guess_column_mapping()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/guess_column_mapping.md)
为你自己的列名提出到管线列名的映射，并记录每一次判断。它从不悄悄猜测：一个列同时符合两个字段时，会标为
`ambiguous` 且不映射。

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

接着
[`validate_schema()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_schema.md)
检查必需的列是否都在。缺列时它会停下并写出缺了哪些列，而不是让后面的某一步因不清楚的原因失败。自带数据本来就用管线的列名，所以它不输出任何信息就返回：

``` r
validate_schema(raw, cfg)
```

## 3. 清洗链

[`run_cleaning_chain()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_cleaning_chain.md)
依次跑六个”数据进、数据出”的步骤：时间戳、区间、顺序规范化、人工修正、时长修正和指标。结果是一个
`sleep_diary` 对象，它记得每一步做了什么。

``` r
diary <- quiet(in_dir(scratch, run_cleaning_chain(raw, cfg = cfg, verbose = FALSE)))
class(diary)
#> [1] "sleep_diary"
```

[`summary()`](https://rdrr.io/r/base/summary.html)
是这次运行的审计轨迹，每步一行：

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

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
返回清洗后的行。每一晚都有一个 `data_category`：

``` r
cleaned <- as.data.frame(diary)
table(cleaned$data_category)
#> 
#>         clean equal_time_ok         error    skipped_na       unusual 
#>           241            10             8            11            10
```

多数夜晚是 `clean`。`error` 和 `unusual`
的夜晚是需要人去看的。`equal_time_ok`
的夜晚有相邻两个时间相同（比如上床到入睡之间一分钟也没有），这是允许的；`skipped_na`
的夜晚时间太少，无法判断。

## 4. 规则发现了什么

因为这些错误是注入的，所以可以把每一个都拿来和规则的处理结果对照。下面把注入错误的清单与清洗后的数据连起来：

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

一个注入的错误会遇到三种结果之一：

- **被标出。** 把上床时间的 PM 写成 AM，会使上床时间比入睡时间晚约 12
  小时，这些夜晚全部是 `error`。醒来时间的 AM/PM
  写反，或者睡下两小时就醒来的夜晚，是
  `unusual`。清洗链只负责标出，不决定真实时间是什么。
- **被自动修正。** 醒来和起床时间互换时，自动步骤会把它们换回来：

``` r
table(truth$fixed_by[truth$error_type == "awake_getup_swapped"], useNA = "ifany")
#> 
#> awake_getup_swap_3h 
#>                   5
```

- **在这里没有被标出。**
  自报的入睡潜伏期特别长并不是时间戳问题，所以清洗链仍把它记为
  `clean`；第 6 节的完整管线用指标检查把它找出来。入睡时间的 AM/PM
  写反共 5
  个，无论在这里还是完整管线里都没有被标出。这是规则的一个局限，值得知道，也是保留注入错误清单的原因。

被标出的夜晚由人来审查。真实运行时，管线把它们写进审查工作表，由人把修正写进一个文件，文件的列如下：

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

这些修正会在下一次运行时应用，步骤台账（第 6
节）会统计每一步修正了多少条记录。

## 5. 指标与标记标准

清洗链最后用修正后的时间算出标准睡眠指标。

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
一次性按每个标准给每一晚打标签：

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

SOL 和 WASO 的严重度标记只是描述性的：`flag_severity`
不进入任何修正路径，这些标记只把记录送去人工审核。日记里 SOL 和 WASO
都没有第二个独立的测量可以用来检验阈值（睡觉时间这一题问的是开始尝试入睡的时间，所以上床到睡觉的间隔不是
SOL）。[`bland_altman()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/bland_altman.md)
留给有第二个测量的研究，例如活动记录仪。

## 6. 完整管线

清洗链只覆盖”数据进、数据出”的部分。[`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
还加上了读取数据、生成审查工作表、自动检测步骤、跨被试检查、图表和交付数据集。把配置指向这份演示日记，关掉人工审查文件（这里没有），在你指定的目录里运行，约需
20 秒：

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

最近一次运行的结果保存在包里，不在你的全局环境中，[`pipeline_results()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/pipeline_results.md)
把它们取回：

``` r
res <- pipeline_results()
names(res)
#> [1] "corrected_ema_data"     "review_output"          "checkforerrors_summary"
#> [4] "pipeline_config"        "review_status"          "review_verdict"
dim(res$corrected_ema_data)
#> [1] 280 112
```

[`review_verdict()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/review_verdict.md)
回答审查者最先问的问题：人工审查完成了吗？它把仍需审查的记录数与配置里的上限比较。这里没有完成，因为被标出的夜晚还没有审查，也没有提供修正：

``` r
review_verdict()
#> Review NOT DONE (done when needs_review <= 0)
#>   needs_review      8
#>   not_incorporated  10
#>   incorporated      0
#>   Manual corrections were not applied in this run: nothing could be incorporated.
```

这 32 个注入的错误里，有多少会摆到审查者面前？管线自己的审查标记能回答：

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

步骤台账记录了每一步之后各类别有多少晚。要说明管线对数据做了什么、顺序如何时，就看这里：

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

流程图为方法部分总结同一次运行，它同时保存在项目目录的 `figures/` 下：

``` r
in_dir(proj, quiet(print(figure_pipeline_workflow())))
```

![](workflow-zh_files/figure-html/figure-1.png)![](workflow-zh_files/figure-html/figure-2.png)

## 下一步

- 要在自己的数据上运行，先读[快速开始](https://cyracaid.github.io/sleepdiary-cleaner/articles/getting-started-zh.md)和[输入数据与配置](https://cyracaid.github.io/sleepdiary-cleaner/articles/column-mapping-zh.md)。
- [错误目录](https://cyracaid.github.io/sleepdiary-cleaner/articles/error-catalog-zh.md)列出规则查找的每一类错误及其修正方式。
- [解读输出](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output-zh.md)和[输出文件](https://cyracaid.github.io/sleepdiary-cleaner/articles/output-files-zh.md)说明完整管线写出的每个文件。
