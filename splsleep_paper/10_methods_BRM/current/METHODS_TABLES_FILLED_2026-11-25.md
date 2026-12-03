<!-- 用来填空：把另一版 Methods 里的 [待填入...] 占位符和两张空表，换成下面核实过的内容。
     Fill-ins for the placeholders and the two empty tables in the pasted Methods version.
     Table 1: validation/synthetic/results/benchmark_table.csv (rows sum to 5,391 / 2,619 / 2,746 / 26).
     Table 2: 2026-11-24 worklog, section 3 (run_real_mix.R output; rows sum to 350 / 259 / 91).
     Criteria text: BRM_METHODS_v4_2026-10-29.md, Step 5 (thresholds in THRESHOLDS.md). -->

# 1. 占位符 / Placeholders

**`[待填入错误表触发条件]`** →
时间仍然顺序错乱；或入睡比上床晚 7 小时以上；或起床比最终醒来晚 7 小时以上；或睡眠时段（醒来减入睡）超过 24 小时

**`[待填入非典型表触发条件]`** →
不是错误，但睡眠时段短于 3 小时或长于 15 小时；或入睡比上床晚 3 小时以上；或起床比最终醒来晚 3 小时以上

**`[insert error-table criteria]`** →
times still out of order; or sleep onset more than 7 hours after bedtime; or get-up more than 7 hours after final awakening; or a sleep period (awakening minus sleep onset) longer than 24 hours

**`[insert atypical-table criteria]`** →
not an error, but a sleep period shorter than 3 or longer than 15 hours; or sleep onset more than 3 hours after bedtime; or get-up more than 3 hours after final awakening

# 2. 表 1（中文）

**表 1. 合成基准中 14 种注入错误类型的检出与修正表现（总计 5,391 条注入错误）**

| 注入错误类型 | 注入描述 | 注入条数（n） | 正确修正 | 仅标记待审 | 修成错误值 |
| --- | --- | --- | --- | --- | --- |
| 上床与入睡对调 | 两个时间填进了对方的字段，相差不到 3 小时 | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| 入睡与最终醒来对调 | 同上，针对这一对 | 400 | 0 (0%) | 400 (100%) | 0 (0%) |
| 最终醒来与起床对调 | 同上，针对这一对 | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| 相邻一对颠倒超过 3 小时 | 颠倒幅度超出对调规则的范围 | 400 | 243 (60.8%) | 157 (39.3%) | 0 (0%) |
| AM/PM 错误 | 上床或入睡的 AM/PM 填错，产生 12 小时或更大的间隔 | 400 | 226 (56.5%) | 174 (43.5%) | 0 (0%) |
| AM/PM 错误加对调 | 一条记录上同时有两种错误 | 400 | 152 (38.0%) | 248 (62.0%) | 0 (0%) |
| 把钟点填进 SOL | 例如把睡觉时间 "10:30" 填进 SOL 字段 | 400 | 7 (1.8%) | 393 (98.3%) | 0 (0%) |
| 把钟点填进 WASO | 同上，填进 WASO 字段 | 400 | 13 (3.3%) | 387 (96.8%) | 0 (0%) |
| 时长没有冒号 | 用 "130" 代替 "1:30" | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| 冒号错位 | "1:2:34"、":1234"、"123:4" | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| 短时长被读成分钟:秒 | 真实的 "15 分钟" 写成看起来像 mm:ss 的形式 | 400 | 378 (94.5%) | 18 (4.5%) | 4 (1.0%) |
| 不合理地长的 SOL 或 WASO | 例如 SOL = 200 分钟，与这个人的基线无关 | 400 | 0 (0%) | 400 (100%) | 0 (0%) |
| 某一天远离本人基线 | SOL 或 WASO 远高于该参与者通常的范围，但单看是合理的 | 236 | 0 (0%) | 214 (90.7%) | 22 (9.3%) |
| SOL 长于上床到入睡的窗口 | 自报 SOL 放不进上床和入睡之间 | 355 | 0 (0%) | 355 (100%) | 0 (0%) |
| **合计** | — | **5,391** | **2,619 (48.6%)** | **2,746 (50.9%)** | **26 (0.5%)** |

# 3. 表 2（中文）

**表 2. 按本研究观测比例注入的 8 种错误形式的处理表现（总计 350 条注入错误）**

| 错误形式 | 注入描述 | 注入条数（n） | 正确处理：标记或修对 | 修成错误值 |
| --- | --- | --- | --- | --- |
| 入睡时间差 12 小时 | 入睡时间被移动 12 小时 | 102 | 102 (100%) | 0 |
| 上床与入睡对调 | 两个时间对调 | 106 | 106 (100%) | 0 |
| 最终醒来与起床对调 | 两个时间对调 | 25 | 25 (100%) | 0 |
| 起床时间差 12 小时 | 起床时间被移动 12 小时 | 17 | 17 (100%) | 0 |
| 上床时间差 12 小时 | 上床时间被移动 12 小时 | 40 | 7 (17.5%) | 33 (82.5%) |
| 整夜差 12 小时 | 整夜的几个时间整体移动 12 小时 | 40 | 2 (5.0%) | 38 (95.0%) |
| 最终醒来早于上床 | 最终醒来时间早于上床时间 | 17 | 0 (0%) | 17 (100%) |
| 最终醒来差 12 小时 | 最终醒来时间被移动 12 小时 | 3 | 0 (0%) | 3 (100%) |
| **合计** | — | **350** | **259 (74.0%)** | **91 (26.0%)** |

# 4. Table 1 (English)

**Table 1. Detection and correction performance across the 14 injected error types in the synthetic benchmark (total = 5,391 injected errors)**

| Injected Error Type | Description | Injected (n) | Correctly Corrected | Flagged Only | Misrepaired |
| --- | --- | --- | --- | --- | --- |
| Bedtime and sleep onset swapped | the two times typed into each other's field, gap under 3 h | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| Sleep onset and final awakening swapped | same, for this pair | 400 | 0 (0%) | 400 (100%) | 0 (0%) |
| Final awakening and get-up swapped | same, for this pair | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| Neighbouring pair reversed by more than 3 h | a reversal too large for the swap rule | 400 | 243 (60.8%) | 157 (39.3%) | 0 (0%) |
| Wrong AM/PM | AM/PM wrong on bedtime or sleep onset, creating a gap of 12 h or more | 400 | 226 (56.5%) | 174 (43.5%) | 0 (0%) |
| Wrong AM/PM and a swap together | both errors on one record | 400 | 152 (38.0%) | 248 (62.0%) | 0 (0%) |
| Clock time typed as SOL | for example a sleep time "10:30" typed in the SOL field | 400 | 7 (1.8%) | 393 (98.3%) | 0 (0%) |
| Clock time typed as WASO | the same, in the WASO field | 400 | 13 (3.3%) | 387 (96.8%) | 0 (0%) |
| Duration without a colon | "130" instead of "1:30" | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| Misplaced colon | "1:2:34", ":1234", "123:4" | 400 | 400 (100%) | 0 (0%) | 0 (0%) |
| Short duration read as minutes:seconds | a true "15 min" typed so that it looks like mm:ss | 400 | 378 (94.5%) | 18 (4.5%) | 4 (1.0%) |
| Implausibly long SOL or WASO | for example SOL = 200 min, unrelated to the person's baseline | 400 | 0 (0%) | 400 (100%) | 0 (0%) |
| One day far from the person's own baseline | SOL or WASO far above that participant's usual range, but plausible in isolation | 236 | 0 (0%) | 214 (90.7%) | 22 (9.3%) |
| SOL longer than the bedtime-to-sleep window | reported SOL cannot fit between bedtime and sleep onset | 355 | 0 (0%) | 355 (100%) | 0 (0%) |
| **Total** | — | **5,391** | **2,619 (48.6%)** | **2,746 (50.9%)** | **26 (0.5%)** |

# 5. Table 2 (English)

**Table 2. Handling performance across 8 error forms injected at empirical study proportions (total = 350 injected errors)**

| Error Form | Description | Injected (n) | Flagged or Correctly Corrected | Misrepaired |
| --- | --- | --- | --- | --- |
| Sleep onset 12 h off | sleep onset shifted by 12 hours | 102 | 102 (100%) | 0 |
| Bedtime and sleep onset swapped | the two times exchanged | 106 | 106 (100%) | 0 |
| Final awakening and get-up swapped | the two times exchanged | 25 | 25 (100%) | 0 |
| Get-up 12 h off | get-up shifted by 12 hours | 17 | 17 (100%) | 0 |
| Bedtime 12 h off | bedtime shifted by 12 hours | 40 | 7 (17.5%) | 33 (82.5%) |
| Whole night 12 h off | all times of the night shifted together by 12 hours | 40 | 2 (5.0%) | 38 (95.0%) |
| Final awakening before bedtime | awakening earlier than bedtime | 17 | 0 (0%) | 17 (100%) |
| Final awakening 12 h off | final awakening shifted by 12 hours | 3 | 0 (0%) | 3 (100%) |
| **Total** | — | **350** | **259 (74.0%)** | **91 (26.0%)** |
