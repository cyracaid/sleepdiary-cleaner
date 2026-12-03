<!-- Rewrite draft, 2026-12-03. Would replace, in METHODS_REVISION_2026-11-24_en.md / _zh.md, the sections
     "## Data Cleaning Pipeline" and "## Human Review and Individual-level Anomaly Detection" (en lines ~59-81),
     and add one sentence to "## Impact of Data Cleaning". NOT merged. No participant numbers.
     "## Silent-error Audit and Correction Provenance" is left as it is.

     What changed against the current text (everything else is the current wording, moved):
       1. The flags are grouped by purpose (parsing / order and plausibility / consistency and individual baseline)
          and every group says what the flag does and does not do. The suggested labels and the MAD step move into it.
       2. Review is told in order: worksheets -> joint review and decision rule -> later misread-item check ->
          what is left in the delivered data (correction files, source labels, rows still labelled waiting, version).
       3. New sentences: why nothing is imputed (sleep reason); rows still labelled waiting (226 of 2,848);
          the 123 impossible records and how many of them have a computable TST after cleaning (56; 25 before).
       5. 2026-12-03 user instruction: limitation paragraphs, defensive explanations and "not X but Y" sentences removed
          (DST ambiguity, no-ground-truth premise, why nothing is imputed, "not a reliability coefficient", "not a sample we chose", ...).
       4. Removed as repeated: the second "set to missing rather than guess" (kept once, in the decision rule).
     Numbers:
       75 / 37, 48/75 (64.0%), 33/37 (89.2%), 232 / 200 / 235, 35 / 11, 15 min, 7 h / 3 h / 24 h / 15 h, 5 MAD / 4x: current text.
       226 of 2,848 labelled waiting: checked 2026-11-24 (Methods notes) and unchanged after the 2026-12-03 re-delivery
         (227 of 13,990 in output/cleaned_data_final.csv, checked 2026-12-03).
       123 / 25 / 56 / 122: work_logs/before_after_summary.R lines 1-100 on the delivered output, run 2026-12-03 (read only):
         "impossible before: 123 | TST computable before: 25 | TST computable after: 56 | still impossible after: 0 |
          four times complete after: 122". (The one record no longer complete is one of the five set to missing.)
       [[ ]] = still to be decided (same two points as in the Data section). -->

# Pipeline and human review (rewrite draft)

## English

### Data Cleaning Pipeline

We implemented a structured, auditable correction pipeline using `sleepcleanr`, an R package for non-destructive sleep diary processing with human review. The pipeline keeps every original response next to any changed value, and nights that are unusual for the sample but internally consistent are kept as reported. Each changed value carries a source label (algorithm, manual, or both); algorithmic changes also carry the name of the rule. The pipeline changes a value only in the cases described in this section; everything else it finds is flagged for a person, as described in the next section.

**Timestamps.** Clock times and AM/PM marks, recorded in separate fields, were combined into full timestamps. Evening bedtime and sleep-onset entries at or after 16:00 were assigned to the preceding calendar day. All calculations used the study time zone, `America/Los_Angeles`, so that local clock differences across daylight saving changes were kept.

**Durations (SOL, WASO).** These were typed as free text, so the same duration arrived in many forms. Each entry was read in three steps: invalid strings were set aside, the format was repaired, and the result was converted to minutes. Entries that are empty or contain only letters were treated as missing. A missing colon was restored from the number of digits ("0130" became 01:30, that is, 1 hour 30 minutes; "45" became 45 minutes). A misplaced colon was moved ("1:2:34" or ":0000" became a standard hh:mm form), and minutes of 60 or more were carried into hours. "90:00" was read as 90 minutes. An entry such as "10:30" could mean 10 hours 30 minutes or 10 minutes 30 seconds; we read it as minutes and seconds only when the hours-and-minutes reading would give 4 hours or more, so "01:30" stayed 90 minutes. Missing or untrusted WASO values stayed missing, and no timestamp or duration was imputed.

**Order of the four times.** The order bedtime, sleep onset, final awakening, time out of bed was enforced in two stages on records that had all four times. Stage 1 handles AM/PM and cross-day slips: if the get-up time was 12 hours or more after the final awakening, 12 hours were subtracted (repeatedly, until the gap was below 12 hours), and the same was done for sleep onset after bedtime. The sleep-to-awakening span has no such rule. Stage 2 handles reversed neighbours: if two adjacent times were in the wrong order by less than 3 hours, which suggests they were typed into each other's field, the two values were exchanged. Sleep onset and final awakening were exchanged only if bedtime was not later than the awakening and the awakening was not exactly 00:00 (some participants typed 0 for "none"). Identical neighbouring times were kept as entered. The thresholds and the full rule list are in the package documentation (vignette `pipeline-architecture` and `THRESHOLDS.md`).

### Flags, Human Review and the Final Record State

**What the flags are for.** Flags mark a record for a person to look at and leave its values as entered. They are of three kinds.

- *Parsing flags* mark duration entries that could not be read with confidence. Entries that allowed both readings described above were labeled ambiguous (35 SOL and 11 WASO entries). Entries that could not be converted at all, such as strings of five or more digits, were flagged for manual check.
- *Order and plausibility flags* mark records whose times were still out of order after the two stages above, or whose intervals were outside what a night can plausibly be (the thresholds are given with the worksheets below).
- *Consistency and individual-baseline flags* mark values that disagree with another report of the same night or with the participant's usual values. A self-reported duration that disagrees with the duration derived from the timestamps was flagged: for example, SOL longer than the bedtime-to-sleep-onset interval by more than 15 minutes, or self-reported WASO longer than the sleep period. Each participant was also compared with their own usual values: an observation was flagged when it was far above the participant's median (at least 5 median absolute deviations, at least four times the median, and above a minimum for that measure). After excluding manually modified records and records confirmed as not errors, 232 participants had enough observations for this comparison for SOL, 200 for WASO, and 235 for naps. In a later review stage, flagged SOL and WASO values also showed a suggested label based on the other sleep metrics of the same night; for instance, `likely_false_positive` marked an unusually long SOL on a night whose sleep efficiency and total sleep time looked ordinary. The label lets the reviewer see at once whether the rest of the night supports the value. Reviewers could accept or overrule it.

**Worksheets.** After the automatic corrections, each record was classified, and two worksheets were written for the reviewers. A record was an *error* if its times were still out of order, if sleep onset was more than 7 hours after bedtime, if get-up was more than 7 hours after the final awakening, or if the sleep period was longer than 24 hours. A record that was not an error was *atypical* if the sleep period was shorter than 3 or longer than 15 hours, or if sleep onset was more than 3 hours after bedtime, or get-up more than 3 hours after the final awakening. The error worksheet held 75 records and the atypical worksheet 37; these are all the rows the rules produced on this dataset.

**Joint review and the decision rule.** Two members of the research team went through both worksheets together, comparing each value with the same participant's other diary entries. For each record they could give a corrected value, exchange adjacent times, change AM/PM, keep the entry as written, or set it to missing. A value was replaced only when one reading was clearly supported by the participant's own entries; when it could not be read with confidence, the reviewers set it to missing and kept one possible reading as a note in the correction file. Before discussing, they agreed on 48 of 75 error records (64.0%) and 33 of 37 atypical records (89.2%); the rest were settled by discussion, and the agreed decision was written to the correction file. These figures describe agreement before discussion on one shared worksheet.

**Later check for misread items.** A separate, later check looked for entries in which a participant appeared to have misread an item, for example a final-awakening entry that held the time of a night waking. These records were reviewed in the same way and under the same rule.

**What is left in the delivered data.** Every review decision was stored in a correction file and applied when the pipeline was re-run, so each manually changed value can be traced to a file row and carries the manual source label. A record that still carries a flag and has no recorded review decision is labelled as waiting for review; in the delivered dataset this applies to 226 of the 2,848 records with all four times. These records are delivered unchanged, with their flags, so that analysts can decide how to treat them. The delivered dataset was generated with `sleepcleanr` 1.9.0 plus later development commits (Git commit d144820, recorded in the run information file). It differs from the previous deliverable (commit 2cee827) only in five times that were set to missing after the later check for misread items.

## 中文（对照，以英文为准）

### 数据清洗管线

我们用 `sleepcleanr` 实现了一条结构化、可审计的修正管线。`sleepcleanr` 是为带人工审核的、非破坏性睡眠日记处理而设计的 R 包。管线把每个原始回答保存在任何修正值旁边；在样本里少见、但自身前后一致的夜晚按原样保留。每个被改动的值都带有来源标签（算法、人工或两者）；算法改动还带有规则名。管线只在本节描述的情形下改值；它发现的其他问题都标记出来交给人看，见下一节。

**时间戳。** 分开记录的钟点和 AM/PM 标记被合并成完整的时间戳。晚上 16:00 及以后的上床和入睡条目被归到前一个日历日。所有计算都使用研究所在的时区 `America/Los_Angeles`，以便保留跨夏令时转换日的本地钟点差异。

**时长（SOL、WASO）。** 这些是自由文本，所以同一个时长会以很多种形式出现。每个条目分三步读：先把无效字符串放到一边，再修复格式，最后换算成分钟。空白或只含字母的条目被当作缺失。缺失的冒号按位数补回（"0130" 变成 01:30，即 1 小时 30 分钟；"45" 变成 45 分钟）。错位的冒号被挪正（"1:2:34" 或 ":0000" 被整理成标准的 hh:mm 形式），60 分钟及以上的分钟数进位到小时。"90:00" 被读作 90 分钟。像 "10:30" 这样的条目既可能是 10 小时 30 分钟，也可能是 10 分 30 秒；只有当按"小时:分钟"读会得到 4 小时或更长时，我们才把它读作"分钟:秒"，所以 "01:30" 仍是 90 分钟。缺失或不可信的 WASO 值保持缺失，任何时间戳或时长都没有插补。

**四个时间的顺序。** 对四个时间齐全的记录，分两个阶段强制执行"上床、入睡、最终醒来、起床"的顺序。第一阶段处理 AM/PM 和跨日的失误：如果起床时间比最终醒来晚 12 小时或更多，就减去 12 小时（反复进行，直到间隔小于 12 小时）；入睡晚于上床 12 小时或更多时同样处理。"入睡到醒来"这一段没有这条规则。第二阶段处理相邻两个时间颠倒：如果相邻两个时间顺序反了、且相差不到 3 小时，说明可能是填进了对方的字段，就把两个值互换。入睡和最终醒来只有在上床时间不晚于醒来、并且醒来不是恰好 00:00 时才互换（有些参与者在"没有"时填 0）。相邻的相同时间按原样保留。阈值和完整的规则清单见包的文档（vignette `pipeline-architecture` 和 `THRESHOLDS.md`）。

### 标记、人工审核与记录的最终状态

**标记是做什么的。** 标记让人去看这条记录，记录里的值保持原样。标记分三类。

- *解析标记*：标出无法有把握读出的时长条目。允许上面两种读法的条目被标为含糊（35 条 SOL 和 11 条 WASO）。完全无法换算的条目，例如五位及以上的数字串，被标记交人工检查。
- *顺序与合理性标记*：标出经过上面两个阶段后时间仍然顺序错乱，或间隔超出一晚可能范围的记录（阈值见下文的工作表）。
- *一致性与个人基线标记*：标出与同一晚另一份报告、或与参与者自己的常态不一致的值。自报时长与由时间戳推出的时长不一致时被标记：例如，SOL 比上床到入睡的间隔多出 15 分钟以上，或自报 WASO 超过睡眠时段。每位参与者还与自己的常态做了对照：当一个观测值远高于该参与者的中位数时被标记（至少 5 个中位数绝对偏差、至少是中位数的 4 倍，并且高于该指标的最低值）。排除被人工修改的记录和被确认为非错误的记录后，SOL 有 232 名参与者、WASO 有 200 名、小睡有 235 名有足够的观测值做这一对照。在后来的审核阶段，被标记的 SOL 和 WASO 还显示一个基于同一晚其他睡眠指标的建议标签；例如，`likely_false_positive` 标出的是：SOL 异常长，但这一晚的睡眠效率和总睡眠时间看起来都正常。标签让审核者立刻看到这一晚的其余部分是否支持这个值。审核者可以接受，也可以推翻。

**工作表。** 自动修正之后，每条记录被分类，并为审核者写出两张工作表。如果一条记录的时间仍然顺序错乱，或入睡比上床晚了 7 小时以上，或起床比最终醒来晚了 7 小时以上，或睡眠时段超过 24 小时，它就是*错误*。不是错误的记录，如果睡眠时段短于 3 小时或长于 15 小时，或入睡比上床晚 3 小时以上，或起床比最终醒来晚 3 小时以上，就是*非典型*。错误工作表有 75 条记录，非典型工作表有 37 条；这是规则在这份数据上产生的全部行。

**共同审核与决策规则。** 两名研究团队成员一起过了这两张工作表，把每个值与同一参与者的其他日记条目对照。对每条记录，他们可以给出修正值、对调相邻时间、改 AM/PM、保留原条目，或设为缺失。只有当参与者自己的记录清楚地支持某一种读法时才替换数值；无法有把握地读出时，审核者把它设为缺失，并在修正文件里把一种可能的读法记为备注。讨论之前，他们在 75 条错误记录里一致的有 48 条（64.0%），在 37 条非典型记录里一致的有 33 条（89.2%）；其余经讨论达成一致后写入修正文件。这些数字描述的是两人在同一张工作表上讨论前的一致程度。

**后来对误读题目的检查。** 之后另做的一次检查，专门寻找参与者似乎误解了题目的条目，例如"最终醒来"一栏填的是夜里醒来的钟点。这些记录按同样的方式、同样的规则审核。

**交付数据里留下了什么。** 每个审核决定都存进修正文件，并在管线重新运行时并入，所以每个被人工改动的值都能追溯到文件里的一行，并带有"人工"来源标签。仍带有标记、但没有记录到审核决定的记录被标为等待审核；在交付数据里，2,848 条四个时间齐全的记录中有 226 条属于这种情况。这些记录原样交付并保留标记，由分析者决定如何处理。交付数据集是用 `sleepcleanr` 1.9.0 加上之后的开发提交生成的（Git 提交 d144820，记录在运行信息文件里）。它与上一版交付数据（提交 2cee827）的区别只有五个时间：它们在后来对误读题目的检查之后被设为缺失。

## Notes for the authors (not for the paper)

0. The planned Impact addition (56 of 123 with TST) was dropped: the Methods already says it (line 139). When merging, the waiting sentence
   in "What is left in the delivered data" (226 of 2,848) duplicates the Validation paragraph (line 135, 226 vs 297): keep one.

1. **Is "waiting" the right sentence?** It says the 226 rows are delivered unchanged with their flags. Check this matches how the delivered dataset is meant to be used (are waiting rows to be excluded or kept by analysts?). If the study has a rule, state it instead of "analysts can decide".
2. **"most of the others lacked a usable WASO".** 123 - 56 = 67 records without TST after cleaning. That WASO is the reason for most of them follows from the TST definition, but the split (WASO missing / untrusted / other) was not counted. Count it before keeping "most".
3. **Two [[ ]] in the Data section** (interface; what to call `time_sleep`) are not touched here. If `time_sleep` is renamed, "sleep onset" in this draft changes with it.
4. Merging this replaces two whole sections. The A1 two-sentence version (set to missing rather than guess; misread items reviewed the same way) is contained in "Joint review" and "Later check".
