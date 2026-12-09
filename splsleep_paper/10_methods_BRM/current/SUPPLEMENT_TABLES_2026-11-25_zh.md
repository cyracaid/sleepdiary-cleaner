# 补充表

*草稿，2026-11-25。所有数字都读自已提交的文件：`validation/synthetic/results/mrr_magnitude.csv`（表 S1；基准于 2026-12-09 重跑）、`validation/synthetic/results/real_mix_outcome.csv`、`validation/synthetic/error_catalog.yaml`，以及 `vignettes/figure-reference.Rmd` 里的图索引。只含计数。*

## 表 S1. 合成基准里注入的 13 种错误，以及管线对每种的处理

基准共 7,000 条记录：5,110 条各注入一个错误，1,890 条原样保留作对照（这 1,890 条没有一条被标记或改动）。每种类型按自己的目标数量注入（多数是 400 条），与它在真实日记里有多常见无关。每条注入错误要么被修正、要么被标记，没有被漏过的。

| 错误类型 | 注入的内容 | 来源 | n | 修成真值 | 仅标记待审 | 修成错值 |
|---|---|---|---|---|---|---|
| 上床与入睡对调 | 两个时间填进了对方的字段，相差不到 3 小时 | 本研究数据里见过; 已发表的日记研究报告过 | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| 入睡与最终醒来对调 | 同上，针对这一对 | 本研究数据里见过; 已发表的日记研究报告过 | 400 | 0 (0.0%) | 400 (100.0%) | 0 (0.0%) |
| 最终醒来与起床对调 | 同上，针对这一对 | 本研究数据里见过; 已发表的日记研究报告过 | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| 相邻一对颠倒超过 3 小时 | 颠倒幅度超出对调规则的范围 | 本研究数据里见过; 加检查之前管线看不到的情形 | 400 | 243 (60.8%) | 157 (39.2%) | 0 (0.0%) |
| AM/PM 错误 | 上床或入睡的 AM/PM 填错，产生 12 小时或更大的间隔 | 本研究数据里见过; 已发表的日记研究报告过 | 400 | 226 (56.5%) | 174 (43.5%) | 0 (0.0%) |
| AM/PM 错误加对调 | 一条记录上同时有两种错误 | 本研究数据里见过; 加检查之前管线看不到的情形 | 400 | 152 (38.0%) | 248 (62.0%) | 0 (0.0%) |
| 把钟点填进 SOL | 例如把睡觉时间 "10:30" 填成 SOL 时长 | 本研究数据里见过; 加检查之前管线看不到的情形 | 400 | 56 (14.0%) | 344 (86.0%) | 0 (0.0%) |
| 把钟点填进 WASO | 同上，填进 WASO 字段 | 加检查之前管线看不到的情形 | 400 | 0 (0.0%) | 400 (100.0%) | 0 (0.0%) |
| 时长没有冒号 | 用 "130" 代替 "1:30" | 本研究数据里见过 | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| 冒号错位 | "1:2:34"、":1234"、"123:4" | 本研究数据里见过 | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| 短时长被读成分钟:秒 | 真实的 "15 分钟" 写成看起来像 mm:ss 的形式 | 本研究数据里见过 | 400 | 363 (90.8%) | 28 (7.0%) | 9 (2.2%) |
| 不合理地长的 SOL 或 WASO | 例如 SOL = 200 分钟，与这个人的基线无关 | 已发表的日记研究报告过 | 400 | 0 (0.0%) | 400 (100.0%) | 0 (0.0%) |
| 某一天远离本人基线 | SOL 或 WASO 远高于该参与者通常的范围，但单看是合理的 | 本研究数据里见过 | 310 | 0 (0.0%) | 257 (82.9%) | 53 (17.1%) |
| **合计** | | | **5,110** | **2640 (51.7%)** | **2408 (47.1%)** | **62 (1.2%)** |

目录里有两项**不在**这 5,110 条里："最终醒来被当成夜里醒来"目前没有注入器；"起床时间被填进醒来字段"是可选项，只出现在另外的压力测试里（236 条里 0 条被标记，因为管线把相邻相等的时间当作有效）[[2026-12-09 基准变更后未重跑]]。"SOL 长于上床到睡觉时间的间隔"不再注入：睡觉时间一题问的是参与者开始尝试入睡的时间（Carney et al., 2012），所以 SOL 不与这个间隔比较。

来源：`validation/synthetic/results/mrr_magnitude.csv` 和 `correction_level_recall_per_category.csv`；描述和来源来自 `validation/synthetic/error_catalog.yaml`。图 S7（F08）用百分比画了同样的结果。

## 表 S2. 按本研究比例注入（7,000 条记录，注入 350 条，6,650 条干净）

| 注入的形式 | n | 被修正或被标记 | 95% 区间 | 修成错值 |
|---|---|---|---|---|
| 入睡时间差 12 小时 | 102 | 102 (100.0%) | 96.4–100% | 0 (0.0%) |
| 上床与入睡对调 | 106 | 106 (100.0%) | 96.5–100% | 0 (0.0%) |
| 最终醒来与起床对调 | 25 | 25 (100.0%) | 86.7–100% | 0 (0.0%) |
| 起床时间差 12 小时 | 17 | 17 (100.0%) | 81.6–100% | 0 (0.0%) |
| 上床时间差 12 小时 | 40 | 7 (17.5%) | 8.7–32% | 33 (82.5%) |
| 整夜差 12 小时 | 40 | 2 (5.0%) | 1.4–16.5% | 38 (95.0%) |
| 最终醒来早于上床 | 17 | 0 (0.0%) | 0–18.4% | 17 (100.0%) |
| 最终醒来差 12 小时 | 3 | 0 (0.0%) | 0–56.2% | 3 (100.0%) |
| **合计** | **350** | **259 (74.0%)** | | **91 (26.0%)** |

6,650 条干净记录没有一条被改动。这个测试里管线是直接修正而不是只标记，所以"修成错值"是真实运行中审核者需要抓住的那部分。来源：`validation/synthetic/results/real_mix_outcome.csv`。

## 表 S3. 补充图：论文编号和管线文件

管线把 37 张图都写进 `latest_visualization_<tag>_n<行数>/`。由研究数据生成的图不提交进仓库。

| 论文编号 | F 号 | 内容 | 文件 |
|---|---|---|---|
| Figure S1 | F02 | Sleep Duration Post-Correction | `pipeline_cleaning/F02.png` |
| Figure S2 | F03 | Flag Composition Stacked | `pipeline_cleaning/F03.png` |
| Figure S3 | F04 | Extreme Sleep Durations | `pipeline_cleaning/F04.png` |
| Figure S4 | F05 | Flag Co-occurrence Heatmap | `pipeline_cleaning/F05.png` |
| Figure S5 | F06 | Error Category Distribution | `pipeline_cleaning/F06.png` |
| Figure S6 | F07 | Adjacent Timestamp Gaps | `pipeline_cleaning/F07.png` |
| Figure S7 | F08 | Detection Outcomes Heatmap | `pipeline_cleaning/F08.png` |
| Figure S8 | F09 | Threshold vs Measurement Noise | `pipeline_cleaning/F09.png` |
| Figure S9 | F10 | Sleep Duration Pre-Correction | `pipeline_cleaning/F10.png` |
| Figure S10 | F11 | Error Timeline | `pipeline_cleaning/F11.png` |
| Figure S11 | F12 | Common Error Patterns | `pipeline_cleaning/F12.png` |
| Figure S12 | F13 | Top Participants by Flag Rate | `pipeline_cleaning/F13.png` |
| Figure S13 | F14 | Auto-Detected Dashboard | `pipeline_cleaning/F14.png` |
| Figure S14 | F15 | Step Flag Ledger | `pipeline_cleaning/F15.png` |
| Figure S15 | F16 | Participants Worth a Second Look | `pipeline_cleaning/F16.png` |
| Figure S16 | F31 | Substance Use Availability | `research_ready/F31.png` |
| Figure S17 | F32 | Substance Use Value Distribution | `research_ready/F32.png` |
| Figure S18 | F33 | Caffeine Consumption | `research_ready/F33.png` |
| Figure S19 | F34 | Alcohol Consumption | `research_ready/F34.png` |
| Figure S20 | F17 | Out-of-Order Nights, by Mechanism | `pipeline_cleaning/F17.png` |
| Figure S21 | F18 | Clock-Time Rule Outcomes (SOL / WASO) | `pipeline_cleaning/F18.png` |
| Figure S22 | F19 | SOL Clock-Like Entries vs Own Times | `pipeline_cleaning/F19.png` |
| Figure S23 | F20 | Reversal Forms in a Synthetic Test | `pipeline_cleaning/F20.png` |
| Figure S24 | F21 | Out-of-Order Nights, Before and After | `pipeline_cleaning/F21.png` |

## 表 S4. 正文里的图

| 论文编号 | F 号 | 用于 | 内容 |
|---|---|---|---|
| Figure 1 | F01 | Methods | Pipeline Record Flow |
| Figure 2 | F22 | Methods | Correction Impact |
| Figure 3 | F23 | Results | Distribution of Sleep Variables |
| Figure 4 | F24 | Results | TST Distribution |
| Figure 5 | F25 | Results | Sleep Duration vs Time in Bed |
| Figure 6 | F26 | Results | SOL vs Sleep Duration |
| Figure 7 | F27 | Results | Variability of Sleep Variables |
| Figure 8 | F28 | Results | Bedtime vs Get-up Distribution |
| Figure 9 | F29 | Results | SOL Perception Bias |
| Figure 10 | F30 | Results | WASO Perception Bias |
| Figure 11 | F35 | Results | Sleep Regularity — Weekday vs Weekend |
| Figure 12 | F36 | Results | Sleep Composition — TIB Breakdown |
| Figure 13 | F37 | Results | Sleep Metrics Correlation Matrix |
