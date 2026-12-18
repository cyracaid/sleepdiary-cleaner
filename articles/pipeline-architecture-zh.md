# 管线架构（中文）

[English
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/pipeline-architecture.md)

本文档说明 sleepcleanr
管线的结构：清洗步骤、真正干活的规则族、以及给每条记录
打标签的分类体系。

``` r
library(sleepcleanr)
```

## 术语

本页全篇使用的睡眠日记指标缩写：**SOL**（入睡潜伏期）、**WASO**（睡后觉醒）、**TST**（总睡眠时间，Total
Sleep Time）、**SE**（睡眠效率，Sleep Efficiency）。下文的 **QC**
指质量控制。

## 管线步骤

    原始数据 ──→ Step 1: 加载数据 ──→ Step 2: 解析时间戳 ──→ Step 3: 解析区间 ──→ Step 4: 序列标准化
                                                                                                          │
                                                                                                          ▼
                                                                                                 Step 5: 分类记录
                                                                                                 (生成审阅 CSV)
                                                                                                          │
                                                                                                 Step 5.75: Second Review
                                                                                                          │
                                                                                                 Step 6: 应用人工修正
                                                                                                 (读取 manual_error_corrections.csv)
                                                                                                          │
                                                                                                 Step 6.5: 应用时长修正
                                                                                                 (nap, exercise, SOL/WASO corrections,
                                                                                                  SOL/WASO 文本的时钟时间规则)
                                                                                                          │
                                                                                                 Step 7: 计算睡眠指标
                                                                                                 (TST, SOL, WASO, SE, TIB)
                                                                                                          │
                                                                                                 Step 8: 自动检测
                                                                                                 (TIMESTAMP/DURATION/AMOUNT/SELF-REPORTED)
                                                                                                          │
                                                                                                 Step 8.5: 跨被试检查
                                                                                                          │
                                                                                                  Step 9: 生成图表

**10 步**（来源：`inst/steps.yaml`）：

| 步骤 | 标签 | 说明 |
|----|----|----|
| 1 | 加载数据 | .rds/.csv 自动检测；模式校验；可选合并补充文件 |
| 1.5 | 字段错填检查 | 原始数据上 SOL/WASO 时钟时间 vs 时长字段错填检测 |
| 2-4 | 解析与标准化（S3 链） | 解析时间戳 → 解析区间 → 序列标准化 |
| 5 | 分类记录 | 生成人工审阅 CSV |
| 5.75 | 二次审阅共识 | 应用二次审阅清单共识 |
| 6-7 | 修正与计算指标（S3 链） | 人工 + 时长修正；TST/SOL/WASO/SE 指标；has_correction 枚举 |
| 8 | 自动检测剩余问题 | TIMESTAMP/DURATION/AMOUNT/SELF-REPORTED flag 分类 |
| 8.5 | 跨被试一致性检查 | 全局一致性审计 |
| 9 | 生成诊断图表 | 36 张图（20 QC + 16 research） + figure_index.png 总览 + RUN_INFO.txt |
| 10 | 构建交付数据集 | finalize_columns() 按列字典选择/重命名到 Dataset A/B |

## 检测规则族

清洗逻辑组织为八个规则族。每族针对自由文本自报的一种失效模式，有明确的决策
行为（见下方三态），并由一个合成错误类验证（见验证方法学
vignette）。这是管线 真正干活的部分——上面的步骤是围绕它的脚手架。

| 规则族 | 针对的失效模式 | 命中时决策 |
|----|----|----|
| **时间戳标准化** | 不统一的原始字符串（`10.30`、`7:30`、裸小时、hms/difftime 类型）可能静默误解析（如分钟被读成秒） | FLAG（仅格式风险） |
| **时间顺序验证** | 就寝晚于入睡；午夜附近 AM/PM 翻转；跨日混淆 | AUTO_FIX（需佐证）/ FLAG |
| **自由文本时长解析** | SOL/WASO 以文本输入（`90:00` 意为 90 分钟、`0130`、`p` 表 0） | FLAG；自 1.8.0 起，Step 6.5 的时钟时间规则会处理其中一小部分像时钟时间的条目（见下） |
| **内部一致性检查** | 派生 SOL 与自报 SOL 矛盾；派生时长超过 bed→sleep 窗口 | AUTO_FIX 组成元 / AUDIT |
| **冗余确认检查** | “校正”让值*远离*自报（静默恶化） | **对 AUTO_FIX 有否决权** |
| **跨日稳定性筛查** | 参与者内部 SOL/WASO 逐日不可信的跳变 | AUDIT-only（可能是真实信号） |
| **校正溯源审计** | 无代码路径理解的人工校正备注（盲点） | AUDIT-only |
| **校正后验证** | 校正后时间戳仍与自报时长不一致 | FLAG / PASS（发布闸门） |

**时钟时间规则（Step 6.5，自 1.8.0 起）。**
只看解析器已经重新解读过（MM:SS 或 `dd:00`）的 SOL/WASO
文本，人工修正过的行一律不碰。SOL 填的钟点按”开始尝试睡”的
时间来读：填的钟点减开始尝试睡的时间，如果落在这个人自己平时 SOL
的范围内（取他 按普通分钟填写的那些夜晚的最小值到最大值），SOL
就取这个差值；如果正好等于开始 尝试睡的时间，SOL = 0；其余像钟点的 SOL
保持解析值，并标记给人看。整点（`1:00`、`12:00`）两种读法都算，只有钟点读法单独符合本人习惯时才替换，说不清的交给人看。看起来是时钟
时间的 WASO 置为缺失；以 `:00` 结尾的文本仍按分钟读。每个判定写入
`output/duration_clock_rule_log.csv`。设置项：`duration_clock_rule.near_min`、
`min_own_nights`；`duration_clock_rule.enabled = FALSE` 可关闭。

**决策三态：**

| 决策 | 含义 |
|----|----|
| **AUTO_FIX** | 确定性、可逆、无需人工审查即应用。时间顺序需佐证：顺序违反 ∧ 内部一致性 ∧ 冗余确认。 |
| **FLAG** | 送人工审查队列（CSV 工作流）；不自动动作。 |
| **AUDIT-only** | 计数并报告；从不修改数据。 |

每个规则族都是确定性的（同输入 → 同输出，snapshot
验证），因此评分者间信度
统计不适用——没有评分者变异。改为报告人工共同审查一致性（见验证方法学
vignette 第 7 步）。

## 分类体系

| 系统 | 来源 | 类别 |
|----|----|----|
| `data_category` | Step 6（时序） | clean, error, unusual, equal_time_ok, skipped_na |
| `has_correction` | Step 7（追溯） | none, algorithmic, manual, both |
| `flag_severity` | Step 7（指标） | `Clean`, `Minor issues (1 flag)`, `Major issues (2+ flags)` |
| `checkforerrors_summary` | Step 8（自动） | TIMESTAMP_ISSUE, DURATION_ISSUE, AMOUNT_FLAG, SELF_REPORTED_FLAG, CLEAN |

## 图表

生成的图表分两个文件夹，让管线质检视图（每次运行都有）和分析视图（仅当研究包含相关变量时）不混淆。

| 文件夹 | 内容 |
|----|----|
| `pipeline_cleaning/` | F01–F21：管线流程图、数据质量仪表板、标记构成、逐被试标记率、步骤标记账本（F01–F16）；按机制分的顺序颠倒夜晚及修正前后（F17、F21）、时钟时间规则结果（F18、F19）、合成测试中的颠倒形式（F20） |
| `research_ready/` | F22–F37：修正影响（前后对比）、睡眠变量分布、知觉偏差、物质使用、睡眠规律性、相关矩阵 |

## 非破坏性模型

**管线从不删除任何记录。** 清洗的意思是*打标记 +
增加修正列*，不是删行。`corrected_ema_data` 的行数永远等于你输入的行数。

    输入：N 条原始记录
    输出：N 条记录，每条多了分类列（data_category, flag_severity）
         和修正列（time_*_corrected）。原始列原样保留。

- **什么都不丢。** 原始时间戳（`time_bed_am_hhmm_ampm`
  等）留在数据里，修正版新增为 `time_bed_corrected`
  列——每条修正都能和原值对照。
- **每条记录被打标记，不是被删除。** 验证失败的记录标上
  `data_category = "error"` 或
  `"unusual"`，但仍然在数据集里。你之后自己决定分析时是否包含它们。
- **“最终干净数据集”是推荐的分析子集，不是一个物理上独立的文件。** 它 =
  `data_category` 为 `clean` 或 `equal_time_ok` 的记录：

``` r
clean_data <- corrected_ema_data[corrected_ema_data$data_category %in% c("clean", "equal_time_ok"), ]
```

**一个例外：**
四个睡眠时间戳（就寝、入睡、醒来、起床）中任一缺失的记录（`data_category = "skipped_na"`）保留在文件里，但
TST/SOL/WASO 指标是
`NA`——时间戳缺失无法计算睡眠指标。它们可用于依从性/流失分析（如”每个被试完成了多少天”），但不能用于睡眠指标分析。

| 记录类型                  | 还在数据里？ | 有睡眠指标？ |  适合睡眠分析？  |
|---------------------------|:------------:|:------------:|:----------------:|
| clean / equal_time_ok     |      是      |      是      |  **是**（推荐）  |
| error / unusual（被标记） |      是      |      是      | 谨慎——研究者决定 |
| skipped_na（时间戳缺失）  |      是      |   否（NA）   | 否——仅依从性分析 |
