# 完整工作流：用自带的合成数据（中文）

[English
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/workflow.md)

本页从原始日记一直跑到审查结论，把 sleepcleanr
完整走一遍，每个代码块在构建页面时都会被执行。它只用包自带的合成日记，所以你可以自己运行每个代码块，得到同样的输出。不涉及任何真实被试数据。

步骤如下：

1.  看数据和配置，
2.  检查列能否对上管线预期的名字，
3.  跑清洗链，读懂它做了什么，
4.  看日记里有时间错误时规则会标出什么，
5.  读睡眠指标，并用日记自身的数据检验阈值，
6.  跑完整管线，读它的审查结论和审计轨迹。

## 1. 数据和配置

合成日记每个被试每晚一行，列与真实研究日记相同。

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

时间由钟点（`hhmm`）和一列由被试自己填的 `ampm` 组成，所以 AM/PM
填错是时间戳出错的一种方式。

这份合成日记里能检测到的错误很少，所以第 4 节会自己加几个。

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
#> equal_time_ok    skipped_na 
#>           266            14
```

这份小数据里的多数夜晚是
`equal_time_ok`：相邻两个日记时间相同（比如醒来和起床是同一时刻）是允许的，不算错误。`skipped_na`
的行时间太少，无法判断。

## 4. 时间错误长什么样

没有任何错误的日记什么也展示不了，所以这一节加三个。它取三个被试把上床时间写成
PM 的夜晚，改成
AM，这是自填日记容易出现的那种笔误。原始对象不会被修改，改动是在副本上做的。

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

这三晚现在是 `error`：上床时间比入睡时间晚了约 11.6
小时，规则把它读作顺序颠倒的一晚。清洗链只负责标出，不决定真实时间是什么。那个决定属于人工审查这一步。真实运行时，管线会把被标出的夜晚写进审查工作表，由人把修正写进一个文件，文件的列如下：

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

## 5. 指标，以及对阈值的检验

清洗链最后用修正后的时间算出标准睡眠指标。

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
一次性按每个标准给每一晚打标签：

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

阈值是人为选定的，所以 sleepcleanr
提供一项检验，确认它们没有比日记自身的噪声更严。[`bland_altman()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/bland_altman.md)
把被试自己报告的入睡潜伏期和由时间戳算出的入睡潜伏期做比较：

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

![](workflow-zh_files/figure-html/bland-altman-1.png)

[`validate_thresholds()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_thresholds.md)
把这个比较变成配置里每个阈值的结论。远高于 95%
一致性界限的阈值是安全的；贴近界限的阈值会把测量噪声也标出来：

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

这个比较只作参考。两个量来自同一份自我报告，所以偏差反映的是对同一来源的两种处理方式之间的一致程度，不是相对于仪器的准确度。

## 6. 完整管线

清洗链只覆盖”数据进、数据出”的部分。[`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
还加上了读取数据、生成审查工作表、自动检测步骤、跨被试检查、图表和交付数据集。[`run_synthetic_demo()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_synthetic_demo.md)
在你指定的目录里用自带数据运行它（约需 20 秒）：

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
回答审查者最先问的问题：人工审查完成了吗？它把仍需审查的记录数与配置里的上限比较：

``` r
review_verdict()
#> Review DONE (done when needs_review <= 0)
#>   needs_review      0
#>   not_incorporated  0
#>   incorporated      0
#>   Manual corrections were not applied in this run: nothing could be incorporated.
```

步骤台账记录了每一步之后各类别有多少晚。要说明管线对数据做了什么、顺序如何时，就看这里：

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

流程图为方法部分总结同一次运行，它同时保存在项目目录的 `figures/` 下：

``` r
in_dir(proj, quiet(print(figure_pipeline_workflow())))
```

![](workflow-zh_files/figure-html/figure-1.png)![](workflow-zh_files/figure-html/figure-2.png)

## 下一步

- 要在自己的数据上运行，先读[快速开始](https://cyracaid.github.io/sleepdiary-cleaner/articles/getting-started-zh.md)和[输入数据与配置](https://cyracaid.github.io/sleepdiary-cleaner/articles/column-mapping-zh.md)。
- [错误目录](https://cyracaid.github.io/sleepdiary-cleaner/articles/error-catalog-zh.md)列出规则查找的每一类错误及其修正方式。
- [解读输出](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output-zh.md)和[输出文件](https://cyracaid.github.io/sleepdiary-cleaner/articles/output-files-zh.md)说明完整管线写出的每个文件。
