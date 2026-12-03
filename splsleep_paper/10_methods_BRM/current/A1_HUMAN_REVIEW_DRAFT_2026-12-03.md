<!-- A1 draft, 2026-12-03. Replaces the paragraph that begins "Two members of the research team went through both
     worksheets together" in METHODS_REVISION_2026-11-24_en.md (line ~63) and adds two paragraphs after it.
     Long (record) version. No participant numbers in this file.
     [[...]] marks a number or wording that is NOT confirmed; see "Open questions" at the end.
     Sources:
       75 / 37, 48/75, 33/37: existing Methods text (checked earlier against the manual correction files: 75 and 37 rows).
       Decision rule: 2026-12-02 meeting (stated by MTB), recorded in work_logs/2026-12-02_WORKLOG_week.md section 3 and P3.
       20 records / 10 participants, mechanism counts, 6 consensus rows: the merged 20-row review file (local only), counted 2026-12-02/03.
       Applied outcome (5 set to missing, 1 shifted by 12 h): manual_error_corrections.csv after the 2026-12-03 edit;
       re-delivered output/ 2026-12-03 (HEAD d144820) shows exactly these five values missing.
       Earlier decision kept for one participant: user decision 2026-12-03; two of its days double-confirmed 2026-10-29. -->

# A1. Human review (draft)

## English

**Review of the flagged records.** Two members of the research team (CD and MTB) reviewed both worksheets together, comparing each value with the same participant's other diary entries. For each record they could give a corrected value, exchange adjacent times, change AM/PM, keep the entry as written, or set it to missing. Before discussion they agreed on 48 of 75 error records (64.0%) and 33 of 37 atypical records (89.2%); the remaining records were settled by discussion. Because both reviewers worked on one shared worksheet, these figures describe agreement before discussion, not inter-rater reliability. Decisions were stored in correction files and applied when the pipeline was re-run, so every changed value can be traced to a file row.

**Decision rule: set to missing rather than guess.** A value was replaced only when one reading was clearly supported by the participant's own entries, for example when the AM/PM mark put the get-up time exactly 12 hours before the final awakening and both reviewers agreed. When a value could not be read with confidence, because the participant's other days showed no stable pattern, because the entry allowed more than one plausible reading, or because the two reviewers disagreed, the time was set to missing and the correction file kept one possible reading as a note. No value was imputed from a participant's typical pattern. This rule was stated explicitly during the follow-up review described below. One earlier decision made under a different convention was kept: for one participant who answered the final-awakening item as the time of a night waking on every study day, the final awakening had been set to the get-up time, and both reviewers had confirmed this on the days they checked. For that participant the time between final awakening and getting up is therefore zero by construction, and derived measures that depend on it should be read with that in mind.

**Follow-up review of misread items.** A later check looked for entries in which a participant appeared to have misread what an item asked. The most common form was a final-awakening entry that held the clock time of a night waking, with 00:00 when there had been no waking. Other forms were a get-up time whose hour had been lost (for example 00:15) and a probable AM/PM slip. This check produced 20 records from 10 participants. One reviewer (CD) read each record against the participant's full diary and listed those that remained uncertain [[AI-assistance disclosure, if any: see open question 3]]; the uncertain records were then decided jointly with the second reviewer (MTB). Joint decisions were recorded for 6 records from 4 participants. In five, the misread time (three final awakenings and two get-up times) was set to missing under the rule above, with a note giving the likely intended value; in one, the get-up time was moved by 12 hours to correct an AM/PM slip. [[What happened to the remaining 14 records: see open question 2.]] After the pipeline was re-run with these decisions, the five values were missing in the delivered dataset and no other record changed.

## 中文（对照，以英文为准）

**被标记记录的审核。** 研究团队的两名成员（CD 与 MTB）一起审核两张工作表，把每个值与同一参与者其他天的日记对照。对每条记录，他们可以给出修正值、对调相邻的两个时间、改 AM/PM、保留原样，或设为缺失。讨论之前，他们在 75 条错误记录中有 48 条（64.0%）、在 37 条非典型记录中有 33 条（89.2%）判断一致；其余记录经讨论解决。因为两人在同一张共享工作表上工作，这些数字描述的是讨论前的一致程度，不是评分者间信度。决定保存在修正文件里，重跑管线时应用，因此每个被改动的值都能追溯到文件里的一行。

**决策规则：宁可设为缺失，不猜。** 只有当参与者自己的记录清楚地支持某一种读法时才替换数值，例如 AM/PM 使起床时间正好比最终醒来早 12 小时、且两位审核者一致同意。如果一个值无法有把握地读出——参与者其他天没有稳定的规律，或这个值有不止一种合理读法，或两位审核者意见不一——就把该时间设为缺失，并在修正文件里把一种可能的读法记为备注。没有用参与者的典型规律去填补任何数值。这条规则是在下文的后续审核中明确提出的。有一项更早、按不同惯例做出的决定被保留：一名参与者在每个研究日都把"最终醒来"一题答成夜里醒来的时刻，他的最终醒来被设为起床时间，两位审核者在核对过的日子上确认了这一处理。因此该参与者"最终醒来到起床"的间隔在构造上为零，依赖这个间隔的派生指标要据此解读。

**对误读题目的后续审核。** 之后的一次检查专门寻找参与者似乎误解了题目含义的条目。最常见的形式是"最终醒来"一栏填的是夜里醒来的钟点，没醒时填 00:00。其他形式包括起床时间丢了小时（例如 00:15），以及疑似 AM/PM 选错。这次检查找出 10 名参与者的 20 条记录。一位审核者（CD）对照参与者的完整日记逐条阅读，并列出仍不确定的记录 [[如有 AI 协助，在此披露：见待确认 3]]；这些不确定的记录随后与第二位审核者（MTB）共同决定。有共同决定的是 4 名参与者的 6 条记录。其中 5 条按上述规则把误读的时间（3 个最终醒来、2 个起床时间）设为缺失，并在备注里写出可能的原意；1 条把起床时间移动 12 小时，纠正 AM/PM 选错。[[其余 14 条怎样处理：见待确认 2。]] 按这些决定重跑管线后，这 5 个值在交付数据里为缺失，其他记录没有变化。

## Open questions (resolve before this goes into the Methods)

1. **CLOSED 2026-12-03: "97 cases originally" and "an additional 5".** Both came from the speech-to-text transcript of the 2026-12-02 meeting and match no file; the user decided to treat them as transcription errors and use the file counts: 112 worksheet records (75 + 37); 6 joint decisions from 4 participants in the follow-up review (5 set to missing, 1 shifted by 12 h).
2. **The other 14 of the 20 records.** In the review file, 6 are marked "not judged: full record not read"; 7 belong to the participant whose earlier decision was kept; 1 has the status `answered_question` (a question was answered, no change recorded). Checked 2026-12-03: 6 + 7 + 6 + 1 = 20. Before the text can say what happened to them, confirm: were the 6 unjudged records looked at later, and what was decided?
3. **AI assistance.** In the review file, 14 of the 20 records carry the status `judged_by_claude_user_agrees_2026-11-20`: the judgement was drafted by an AI assistant and accepted by CD. Whether and how to disclose this is for CD and MTB to decide (paper.md already has an open item on AI disclosure). The draft leaves a placeholder.
4. **Reviewer initials.** The draft names the reviewers as CD and MTB, as the correction files do (`cd_mtb`). Change if the paper uses other names or roles.
5. **Related stale sentence elsewhere in the Methods.** The paragraph that says the delivered dataset was generated at Git commit 2cee827 and "differs from the earlier 1.7.1 deliverable in one record" is out of date: the 2026-12-03 re-delivery used commit d144820 and differs from the 2026-11-24 delivery in five values. Not changed by this draft.
