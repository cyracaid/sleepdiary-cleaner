# 输入数据与配置（中文）

[English
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/column-mapping.md)

sleepcleanr 通过 YAML
配置文件完全可配置：把数据集的列名映射到管线内部变量、
调整阈值，无需修改任何 R 代码。

``` r
library(sleepcleanr)
```

## 术语

下文的列映射表与阈值表里用到两个睡眠日记指标缩写：**SOL**（入睡潜伏期，Sleep
Onset Latency）、**WASO**（睡后觉醒，Wake After Sleep Onset）。

## 安装与运行

``` r
# 从 GitHub 安装
renv::install("cyracaid/sleepdiary-cleaner")

# 加载并运行
library(sleepcleanr)
run_pipeline()
```

## 适配自己的数据集

``` r
# 第 1 步：复制配置模板
library(sleepcleanr)
file.copy(system.file("config_template.yaml", package = "sleepcleanr"),
          "my_study.yaml")
```

**第 2 步：编辑 `my_study.yaml`**

文件开头是 `data` 部分。四项都要检查：

``` yaml
data:
  tag: "real"                    # real（参与者数据）、synth（合成或测试数据）或 unknown
  timezone: "America/Los_Angeles" # 日记时间填写时所在的 IANA 时区
  files:
    main: "your_data.rds"        # 你的睡眠日记文件（.rds 或 .csv）
    extra: ""                    # 除非 StartDate 在单独文件里，否则留空
```

- `tag` 决定图写到哪里：只有 `real` 写到 `output/`
  下。为空时，交互运行会询问，脚本运行会带着提示停下。
- `timezone` 是解析每个日记时间所用的时区（1.9.0
  起）。在美国太平洋时区以外收集的研究必须设置它，否则时间会被当作太平洋时间读取。

三种常见场景： -
**全部在一个文件**（大多数数据集）：`main: "my_data.rds"`，`extra: ""` -
**数据分两个文件**：`main: "ema_vars.rds"`，`extra: "dates.csv"` -
**你的数据是 CSV**：`main: "my_data.csv"`，`extra: ""` — `.csv`
扩展名自动检测

### 列映射

把数据集的列名映射到管线的内部变量：

``` yaml
column_mapping:
  identifiers:
    pid: "subject_id"          # 你的参与者 ID 列
    day_num: "study_day"       # 你的研究日数列
  timestamp:
    time_bed_hhmm: "bedtime"   # 你的就寝时间 HH:MM 列
    time_bed_ampm: "bed_ampm"  # 你的就寝 AM/PM 列
    time_sleep_hhmm: "sleeptime"
    time_sleep_ampm: "sleep_ampm"
  duration:
    sol: "sleep_onset_latency" # 你的 SOL 列（分钟）
    waso: "wake_after_onset"   # 你的 WASO 列（分钟）
  substance:
    caffeine: "caffeine_cups"
    alcohol: "alcohol_drinks"
```

### 阈值

按你的研究人群调整检测灵敏度：

``` yaml
classification:
  metric_validation:
    sol:
      excessive_minutes: 120   # SOL > 2h → 标记
    se:
      min_valid_percent: 0
      max_valid_percent: 100
    tst_tib_ratio:
      min_ratio: 0.5
      max_ratio: 1.0
  flag_severity:
    poor_efficiency_threshold_pct: 70   # SE < 70% → 标记
    high_sol_threshold_hours: 1         # SOL > 1h → 标记
    high_waso_threshold_hours: 1.5      # WASO > 1.5h → 标记
```

阈值依据见
`THRESHOLDS.md`——默认值对健康成人样本故意宽松；临床人群需重审。

### 时间戳格式

时钟时间按 12 小时制的 `HH:MM` 读取，每个时间有自己的 AM/PM
列（`time_bed_am_hhmm` +
`time_bed_am_ampm`，依此类推）。代码只读取一个时间格式键：

``` yaml
timestamp:
  ampm:
    enabled: true   # false：schema 检查不再要求 AM/PM 列
```

只有 schema 检查读取它。时间解析器仍会跳过缺少 AM/PM 列的时间，所以设为
`false` 并不能让 24 小时制数据可用。包自带默认配置里仍有的
`timestamp.input_format`、`timestamp.ampm.pm_keywords` 和
`timestamp.ampm.am_keywords` 不被任何代码读取。

**第 3 步：用你的配置运行**

``` r
run_pipeline(config = "my_study.yaml")
```

所有管线脚本自动读取配置；无需改 R 代码。

## 输入数据结构

**本仓库不含原始参与者数据。** 所有含参与者数据的 CSV 都被 gitignore。
含合成数据的模板在 `templates/`。

| 列组 | 变量 | 说明 |
|----|----|----|
| 标识符 | pid, day_num, row_id, participant | 参与者和记录 ID |
| 日期 | StartDate | EMA 会话的日历日期 |
| 原始时间戳（HH:MM） | time_bed_am_hhmm, time_sleep_am_hhmm, time_awake_am_hhmm, time_getup_am_hhmm | 自报就寝/入睡/醒来/起床时钟时间 |
| 原始时间戳（AM/PM） | time_bed_am_ampm, time_sleep_am_ampm, time_awake_am_ampm, time_getup_am_ampm | 每个时间戳的 AM/PM 指示 |
| 原始时长 | duration_totalmin_sol_estimate_am, duration_totalmin_waso_estimate_am | 自报 SOL 和 WASO（分钟） |
| 小睡/运动 | duration_totalmin_napstoday_PM, exercisetoday_PM_totalmin\_\[Light\|Moderate\|Vigorous\|Strength\] | 自报小睡和运动时长 |
| 物质使用 | caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1, alcoholtoday_PM_NumAlcoholicDrinks_1, nicotine_amount_pm_doses, cannabis_amount_pm_doses | 自报物质使用 |
| WASO 次数 | num_waso_estimate_am, num_waso_am | 醒来次数 |

## 人工修正 CSV 模板

| 模板文件 | 正式文件 | 用途 |
|----|----|----|
| `templates/template_manual_error_corrections.csv` | `manual_error_corrections.csv` | 时间戳修正（AM/PM、顺序） |
| `templates/template_manual_unusual_corrections.csv` | `manual_unusual_corrections.csv` | 接受的异常模式 |
| `templates/template_manual_nap_exercise_corrections.csv` | `manual_nap_exercise_corrections.csv` | 小睡/运动时长修正 |
| `templates/template_manual_sleep_metric_duration_corrections.csv` | `manual_sleep_metric_duration_corrections.csv` | SOL/WASO 指标修正 |
| `templates/template_manual_metric_review_acceptances.csv` | `manual_metric_review_acceptances.csv` | 人工接受的指标标记 |
| `templates/template_second_review_checklist.csv` | `second_review_checklist.csv` | 第二人验证决定 |

引擎从两个时间戳文件里读取这些列：

- **错误文件**：`column_to_correct` 和
  `correct_value`；同一行要做第二处修改时，再加 `column_to_correct_2` 和
  `correct_value_2`。
- **unusual 文件**：`column_to_adjust` 和 `correction_value`，以及
  `column_to_adjust_2` 和 `correction_value_2`。

Step 5 的 `[NEW]` 审核表已经带有第一组列。要把某个时间清空，值写
`Set to missing`。不要写
`NA`：[`read.csv()`](https://rdrr.io/r/utils/read.table.html) 会把写着
NA
的单元格变成空值，而空值不会被应用。完整格式和所有可接受的值见[读懂输出与审核循环
§2](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output-zh.md)。

## 你可以修改的规则

决定哪些记录进入审核的规则是配置，不是代码。下面是默认值；只设你想改的。每次运行都会打印它用到的值，并保存在
`output/effective_rules.csv`。

``` yaml
classification:
  step5:
    error:                          # 符合任何一条就是 ERROR
      bed_to_sleep_max_hours: 7     # |sleep - bed| 超过这个值
      awake_to_getup_max_hours: 7   # |getup - awake| 超过这个值
      sleep_to_awake_max_hours: 24  # |awake - sleep| 超过这个值
    unusual:                        # 可疑但可能
      sleep_to_awake_min_hours: 3
      sleep_to_awake_max_hours: 15
      bed_to_sleep_max_hours: 3
      awake_to_getup_max_hours: 3
review:
  clean_categories: ["clean", "equal_time_ok", "reasonable_unusual"]   # 状态表里"现在通过"的含义
timestamp:
  interval:                         # 自报时长超过上限就送去审核
    max_plausible_minutes: 10000    # 任何时长
    max_nap_minutes: 720            # 小睡（12 小时）
    max_exercise_minutes: 360       # 每个运动列（6 小时）
manual_corrections:
  manual_overrides_parser: false    # true：人工睡眠指标时长修正优先于区间解析器
second_review:
  on_invalid_rows: skip             # skip：排除 pid/day_num 不是数字的二审行并列出；stop：直接停止
```

值存在但不是单个数字时，运行会停下并给出提示，绝不会被悄悄替换。

这些默认值的来历：Step 5 的限制（错误：7、7、24
小时；unusual：3、15、3、3 小时）记录在项目 2026 年 3
月的逻辑文档里，代码从第一次发布（2026 年 7
月）起一直使用同样的数值，直到它们变成配置项。要复现研究的结果，保留默认值。所有阈值及其依据见[Thresholds](https://cyracaid.github.io/sleepdiary-cleaner/THRESHOLDS.html)页。

三个 `timestamp.interval` 上限从 1.10.0 起生效；之前 Step 3 用固定的
10000、720、360
分钟，忽略这些键。默认值与固定值相同，所以用默认配置的运行结果不变。

旧版默认配置里的 `classification.temporal.*` 从未被代码读取，已经删除。

## 输出

| 文件 | 内容 |
|----|----|
| `output/correction_status_final.csv` | 每次运行摘要（每次运行追加一行）：n_total；第一个与最后一个检查点上的 n_clean、n_error（`*_first`、`*_last`、`delta_*`，见 interpreting-output §4）；n_corrected；标记计数；平均 TST、SOL |
| `output/appendix_step_ledger.csv` | 逐步标记追踪账本 |
| `output/flagged_records_self_reported.csv` | 标为 SELF_REPORTED_FLAG 的记录 |
| `latest_visualization_*/figure_index.png` | 所有生成图的总览 |
| `output/verification/real_n13990/`, `verification/synth_n280/` | 稳定、永不被覆盖的验证产物 |

### 项目根目录的工作文件（与 `output/` 同级，不在其中）

这些文件在运行中写在 `output/`
文件夹旁边。含真实参与者行，不要提交。详见 `interpreting-output` §2.2。

| 文件 | 写出于 | 内容 |
|----|----|----|
| `cross_participant_field_misentries.csv` | Step 1.5 | 把时钟时间（SOL 栏里的就寝或入睡时间，WASO 栏里的醒来或起床时间）填进 SOL 或 WASO 栏的行。在原始数据上检测 |
| `[NEW]manual_error_correction_review.csv` | Step 5 写出，Step 8.5 之后重写 | 一张状态表：Step 5 的每条 `error` 行，加上修正之后才变成错误的记录，每行有 `status_after_corrections`、`in_manual_file`、修正前后类别和 Step 8 标记 |
| `[NEW]manual_unusual_review.csv` | Step 5 | 给人填写的 `unusual` 记录 |
| `review_status.csv` | Step 8.5 之后 | 两张待审表合成一张，每行按配置里的 `review:` 规则标为 `needs_review` / `not_incorporated` / `incorporated` |
| `manual_error_correction_updated.csv` | Step 6 | 已应用修正的记录：你的 `manual_error_corrections.csv` 被流水线纳入后的副本，`manually_corrected` 标明实际用上的行 |
| `reasonable_unusual_records.csv` | Step 6 | 被接受为”reasonable unusual record”的 `unusual` 行 |
| `cross_participant_flagged_rows.csv` | Step 8.5 | SOL/WASO 偏离此人自己中位数的日子 |
| `cross_participant_suspicious_slices.csv` | Step 8.5 | 上一个文件中参与者的全部天数，作上下文 |

输出结构的关键规则： - `latest_visualization_<tag>_n<rows>/`
是”最新”而非”历史”——每次可视化运行清空重建。 -
`verification/<tag>_n<rows>/` 是同级目录，永不被清空逻辑触碰。 -
真实数据输出只落在 `output/`（gitignore）；合成输出路由到 `output/`
之外。
