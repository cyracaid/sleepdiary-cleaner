<!-- Data section draft, 2026-12-03. Would replace the "## Data" paragraph in METHODS_REVISION_2026-11-24_en.md (line ~44-46)
     and the matching paragraph in _zh.md. Not merged. No participant numbers.
     [[...]] marks wording or facts NOT confirmed; see "Open questions" at the end.
     Sources:
       Item wording: Maia's e-mail (to be printed in the paper: user, 2026-12-03), saved in work_logs/maia_questionnaire_wording_2026-11-25.md (verbatim item text).
       13,990 rows / 237 participants / 15 days / 2,848 / 2,860 / 2,857: existing Methods text (checked 2026-11-24/25).
       Entry shapes (checked 2026-12-03 on sber_ema_anon_20260227.csv, 2,860 non-blank morning entries per item):
         the four clock-time items: "hh:mm" or "h:mm" in all but 2-12 entries per item (bare "9" or "99" shapes);
         the AM/PM fields hold a word in all 2,860; SOL duration "hh:mm"/"h:mm" in all 2,860;
         WASO duration "hh:mm"/"h:mm" in all 1,730 non-blank; number of awakenings an integer in all 2,860.
       The SOL/WASO forms that the Methods "Durations" paragraph lists ("0130", "1:2:34", ":0000") do not appear in this CSV;
       they come from the other input file (the .rds). Not resolved here, see open question 3. -->

# Data section (draft)

## English

**Data.** The study dataset contained 13,990 EMA submission rows from 237 participants, with a maximum of 15 days of data per participant. Sleep was reported each morning in a diary that asked about the previous night. The items used in this paper were worded as follows:

- Bedtime: "What time did you get into bed?"
- Sleep onset: "What time did you try to go to sleep?"
- Sleep onset latency (SOL, self-reported): "How long did it take for you to fall asleep?"
- Number of night awakenings: "How many times did you wake up, not counting your final awakening?"
- Wake after sleep onset (WASO, self-reported): "In total, how long did these awakenings last?"
- Final awakening: "What time was your final awakening?"
- Time out of bed: "What time did you get out of bed for the day?"

Each clock time was answered as one item with two inputs: [[the hour and minutes, typed by the participant, and AM or PM, chosen from a list]]. SOL and WASO were entered as durations [[in hours and minutes]]. The diary did not ask for total sleep time, so total sleep time was derived from the clock times. [[Because the sleep-onset item asks when the participant tried to go to sleep, the interval from bedtime to this time is not a sleep onset latency, and the interval from this time to the final awakening still contains the time taken to fall asleep; see open question 1.]] Among the morning diary records, 2,848 contained entries for all four clock times, 2,860 contained a self-reported SOL, and 2,857 of these could be converted to minutes. The diary also asked about sleepiness, how rested the participant felt and sleep quality; these items were not cleaned and are not used here.

## 中文（对照，以英文为准）

**数据。** 研究数据包含 237 名参与者的 13,990 行 EMA 提交，每名参与者最多 15 天。睡眠由每天早上的日记报告，问的是前一晚。本文用到的题目原文如下：

- 上床："What time did you get into bed?"
- 入睡："What time did you try to go to sleep?"
- 入睡潜伏期（SOL，自报）："How long did it take for you to fall asleep?"
- 夜里醒来次数："How many times did you wake up, not counting your final awakening?"
- 入睡后清醒时间（WASO，自报）："In total, how long did these awakenings last?"
- 最终醒来："What time was your final awakening?"
- 起床："What time did you get out of bed for the day?"

每个钟点是一道题、两个输入：[[时和分由参与者填写，AM 或 PM 从列表里选]]。SOL 和 WASO 以时长填写 [[时和分]]。日记没有问总睡眠时间，所以总睡眠时间由钟点推出。[[由于"入睡"一题问的是参与者什么时候尝试入睡，上床到这个时刻的间隔不是入睡潜伏期，而这个时刻到最终醒来的间隔仍包含入睡所用的时间；见待确认 1。]] 在早晨日记记录中，2,848 条四个钟点齐全，2,860 条有自报 SOL，其中 2,857 条能换算成分钟。日记还问了困倦程度、醒来时是否感到休息充分以及睡眠质量；这几题没有清洗，本文不使用。

## Open questions (resolve before this goes into the Methods)

1. **What to call `time_sleep`.** The item asks "What time did you try to go to sleep?", but the pipeline and the whole manuscript call this time "sleep onset". This changes the meaning of three quantities: the bedtime-to-sleep-onset interval (timestamp mean 28.9 min) is time in bed before trying to sleep, not SOL (self-reported mean 15.8 min); the sleep period runs from trying to sleep to the final awakening; and total sleep time (sleep period minus self-reported WASO) does not subtract self-reported SOL, so it includes the time taken to fall asleep. Options: (a) keep "sleep onset" and add the bracketed sentence above plus a limitation; (b) rename it throughout (for example "lights-out" or "attempted sleep time"); (c) subtract self-reported SOL from TST, which is a code change and changes the delivered numbers. Ask Maia how the study used this item. The draft only adds the bracketed sentence; it renames nothing.
2. **Interface.** The item wording does not say how answers were entered. The data fit typed hour:minute plus a chosen AM/PM word (AM/PM is a word in all 2,860 entries; a few clock entries are bare digits such as "9"), but this is inferred, not confirmed. Ask Maia or the survey export which input types were used, and whether the questionnaire changed during the study.
3. **"Free text" for durations.** The current Methods says durations were typed as free text and lists forms such as "0130" and "1:2:34". The CSV input has only hh:mm forms for SOL and WASO; the odd forms come from the other input file. Before the text says how participants entered durations, confirm which file holds what participants typed.
4. **Column name.** Maia's mapping names the SOL column `duration_totalmin_sol_estimate_am`; the CSV has `duration_sol_estimate_am_hhmm`. Same item, different export name; not used in the text.
