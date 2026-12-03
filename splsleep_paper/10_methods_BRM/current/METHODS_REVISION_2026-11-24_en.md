# Methods

## Data

The study dataset contained 13,990 EMA submission rows from 237 participants, with a maximum of 15 days of data per participant. Sleep was reported each morning in a diary that asked about the previous night. The items used in this paper were worded as follows:

- Bedtime: "What time did you get into bed?"
- Sleep onset: "What time did you try to go to sleep?"
- Sleep onset latency (SOL, self-reported): "How long did it take for you to fall asleep?"
- Number of night awakenings: "How many times did you wake up, not counting your final awakening?"
- Wake after sleep onset (WASO, self-reported): "In total, how long did these awakenings last?"
- Final awakening: "What time was your final awakening?"
- Time out of bed: "What time did you get out of bed for the day?"

Each clock time was answered as one item with two inputs: [[the hour and minutes, typed by the participant, and AM or PM, chosen from a list]]. SOL and WASO were typed as free text. The diary did not ask for total sleep time, so total sleep time was derived from the clock times: the interval from the sleep-onset time to the final awakening, minus the self-reported WASO. Self-reported SOL was not subtracted, and total sleep time was left missing when the WASO entry was missing or could not be trusted (for example, when it was longer than the interval itself). [[Because the sleep-onset item asks when the participant tried to go to sleep, the interval from bedtime to this time is not a sleep onset latency, and the interval from this time to the final awakening still contains the time taken to fall asleep; open question 1 in DATA_SECTION_DRAFT_2026-12-03.md.]] Among the morning diary records, 2,848 contained entries for all four clock times, 2,860 contained a self-reported SOL, and 2,857 of these could be converted to minutes. The diary also asked about sleepiness, how rested the participant felt and sleep quality; these items were not cleaned and are not used here.

## Data Cleaning Pipeline

We implemented a structured, auditable correction pipeline using `sleepcleanr`, an R package for non-destructive sleep diary processing with human review. Because free-text diary entries have no absolute ground truth, the pipeline keeps the original response, and it does not treat a sleep pattern as an error just because it is unusual for the sample. Each changed value carries a source label (algorithm, manual, or both); algorithmic changes also carry the name of the rule.

**Timestamps.** Clock times and AM/PM marks, recorded in separate fields, were combined into full timestamps. Evening bedtime and sleep-onset entries at or after 16:00 were assigned to the preceding calendar day. All calculations used the study time zone, `America/Los_Angeles`, so that local clock differences across daylight saving changes were kept. The repeated hour at the autumn change remains ambiguous, because entries carry no time-zone offset.

**Durations (SOL, WASO).** These were typed as free text, so the same duration arrived in many forms. Each entry was read in three steps: invalid strings were set aside, the format was repaired, and the result was converted to minutes. Entries that are empty or contain only letters were treated as missing. A missing colon was restored from the number of digits ("0130" became 01:30, that is, 1 hour 30 minutes; "45" became 45 minutes). A misplaced colon was moved ("1:2:34" or ":0000" became a standard hh:mm form), and minutes of 60 or more were carried into hours. "90:00" was read as 90 minutes, not 90 hours. An entry such as "10:30" could mean 10 hours 30 minutes or 10 minutes 30 seconds. We read it as minutes and seconds only when the hours-and-minutes reading would give 4 hours or more; "01:30" stayed 90 minutes. Such entries were labeled ambiguous (35 SOL and 11 WASO entries) and flagged. Entries that could not be converted, such as strings of five or more digits, were flagged for manual check rather than guessed. Missing or untrusted WASO values stayed missing; none were set to zero, and no timestamp or duration was imputed.

**Order of the four times.** The order bedtime, sleep onset, final awakening, time out of bed was enforced in two stages on records that had all four times. Stage 1 handles AM/PM and cross-day slips: if the get-up time was 12 hours or more after the final awakening, 12 hours were subtracted (repeatedly, until the gap was below 12 hours), and the same was done for sleep onset after bedtime. The sleep-to-awakening span has no such rule. Stage 2 handles reversed neighbours: if two adjacent times were in the wrong order by less than 3 hours, which suggests they were typed into each other's field, the two values were exchanged. Sleep onset and final awakening were exchanged only if bedtime was not later than the awakening and the awakening was not exactly 00:00 (some participants typed 0 for "none"). Identical neighbouring times were not treated as errors, because equal entries can be valid. Records whose order could not be resolved, or whose derived intervals were implausible, were flagged for review instead of being changed or dropped. The thresholds and the full rule list are in the package documentation (vignette `pipeline-architecture` and `THRESHOLDS.md`).

## Human Review and Individual-level Anomaly Detection

After the automatic corrections, each record was classified, and two worksheets were written for the reviewers. A record was an *error* if its times were still out of order, if sleep onset was more than 7 hours after bedtime, if get-up was more than 7 hours after the final awakening, or if the sleep period was longer than 24 hours. A record that was not an error was *atypical* if the sleep period was shorter than 3 or longer than 15 hours, or if sleep onset was more than 3 hours after bedtime, or get-up more than 3 hours after the final awakening: such nights are possible but need a look. The error worksheet held 75 records and the atypical worksheet 37; these are simply the numbers of rows the rules produced on this dataset, not a sample we chose.

Two members of the research team went through both worksheets together, comparing each value with the same participant's other diary entries. For each record they could give a corrected value, swap adjacent times, change AM/PM, keep the entry as written, or set it to missing (`NA`). Before discussing, they agreed on 48 of 75 error records (64.0%) and 33 of 37 atypical records (89.2%); the rest were settled by discussion. Because they worked on one shared worksheet, this is agreement before discussion, not a reliability coefficient. Their decisions were stored in correction files and applied when the pipeline was re-run. When a value could not be read with confidence, the reviewers set it to missing rather than guess, and kept one possible reading as a note in the correction file. Records found later in which a participant appeared to have misread an item (for example, a final-awakening entry holding the time of a night waking) were reviewed in the same way.

A self-reported duration that disagrees with the duration derived from the timestamps was flagged, not corrected. For example, SOL longer than the bedtime-to-sleep-onset interval by more than 15 minutes, or self-reported WASO longer than the sleep period, was sent to review. In a later review stage, the worksheet also showed a suggested label based on the other sleep metrics of the same night. For instance, `likely_false_positive` marked an unusually long SOL on a night whose sleep efficiency and total sleep time (TST) looked ordinary. We added these labels because a long SOL may be a real long night or a typing error, and the timestamps alone cannot tell which; the labels let the reviewer see at once whether the rest of the night supports the value. Reviewers could accept or overrule them.

We also checked each participant against their own usual values. An observation was flagged when it was far above the participant's median: at least 5 median absolute deviations (MAD), at least four times the median, and above a minimum for that measure. This step only flagged records; it changed no values. After excluding manually modified records and records confirmed as not errors, 232 participants had enough observations for SOL, 200 for WASO, and 235 for naps.

The delivered dataset was generated with `sleepcleanr` 1.9.0 plus later development commits (Git commit d144820, recorded in the run information file). It differs from the previous deliverable (commit 2cee827) only in five times that were set to missing after the follow-up review described above.

## Silent-error Audit and Correction Provenance

We separately audited records that had passed the pipeline without a flag. For SOL, an automatic screen listed 188 participant-days: 78 with SOL of at least 60 minutes and 110 with SOL clearly longer than the bedtime-to-sleep-onset interval. Of these, 98 were set aside as needing no review and 90 were sent to a person. This list is distinct from the 56-row review worksheet. The audit ledger recorded 57 row-level decisions: 52 on SOL, 4 on WASO and 1 on a timestamp. In 53 the original value was kept, 2 were corrected by hand, and 2 were set to missing.

The ledger records decisions; the four decisions that changed a value were applied through the manual correction files, so they are in the delivered dataset. Of the 169 modified records, 103 (60.9%) can be traced to a named algorithmic rule or a record-level review receipt. Of the other 66, 65 match a manual correction file, 49 of those being older decisions made before the review-status system existed, and one older decision matches no available file.

## Validation

We tested the pipeline in five ways: a synthetic benchmark with injected errors, the same pipeline under other error rates and error mixes, an injection that copies the error forms found in this study, the study data itself, and two public diary datasets.

**Synthetic benchmark.** We generated 7,000 clean, plausible records (500 simulated participants, 14 days each, fixed random seed) and injected 5,391 errors of 14 types, each stored with its true value so that we could check both whether the pipeline reacted and whether the value it produced was right. Each type was injected at its own target count (400 for most types), independent of how common it is in real diaries, so that rare types could be measured. The other 1,609 records were left untouched as controls. Table 1 lists the types.

*Table 1. Injected error types and what the pipeline did with them.*

| Error type | What was injected | n | Corrected to the true value | Flagged for review only | Corrected to a wrong value |
|---|---|---|---|---|---|
| Bedtime and sleep onset swapped | the two times typed into each other's field, gap under 3 h | 400 | 400 | 0 | 0 |
| Sleep onset and final awakening swapped | same, for this pair | 400 | 0 | 400 | 0 |
| Final awakening and get-up swapped | same, for this pair | 400 | 400 | 0 | 0 |
| Neighbouring pair reversed by more than 3 h | a reversal too large for the swap rule | 400 | 243 | 157 | 0 |
| Wrong AM/PM | AM/PM wrong on bedtime or sleep onset, creating a gap of 12 h or more | 400 | 226 | 174 | 0 |
| Wrong AM/PM and a swap together | both errors on one record | 400 | 152 | 248 | 0 |
| Clock time typed as SOL | for example a sleep time "10:30" typed in the SOL field | 400 | 7 | 393 | 0 |
| Clock time typed as WASO | the same, in the WASO field | 400 | 13 | 387 | 0 |
| Duration without a colon | "130" instead of "1:30" | 400 | 400 | 0 | 0 |
| Misplaced colon | "1:2:34", ":1234", "123:4" | 400 | 400 | 0 | 0 |
| Short duration read as minutes:seconds | a true "15 min" typed so that it looks like mm:ss | 400 | 378 | 18 | 4 |
| Implausibly long SOL or WASO | for example SOL = 200 min, unrelated to the person's baseline | 400 | 0 | 400 | 0 |
| One day far from the person's own baseline | SOL or WASO far above that participant's usual range, but plausible in isolation | 236 | 0 | 214 | 22 |
| SOL longer than the bedtime-to-sleep window | reported SOL cannot fit between bedtime and sleep onset | 355 | 0 | 355 | 0 |
| **All injected errors** | | **5,391** | **2,619 (48.6%)** | **2,746 (50.9%)** | **26 (0.5%)** |

Every injected error was either corrected or flagged (99.5%); none went unnoticed. The types that are only flagged are flagged on purpose: for a long SOL, a person decides, because the pipeline cannot know the true value. The 26 wrong corrections come from two types: the short-duration entries read as minutes:seconds (4) and the one-day deviations (22). None of the 1,609 control records was flagged or changed, although these records were built to meet the benchmark's own validity criteria. When we repeated the benchmark with 2% to 20% of all rows corrupted, recall stayed between 98.6% and 100%, and no clean record was flagged or changed.

**Mixes taken from the literature.** In two further injections we used the error proportions reported in published studies of sleep diaries. All 282 injected reversals of final awakening and get-up were corrected, and all 68 AM/PM errors were corrected or flagged. One form was not caught: when the get-up time was typed into the wake-time field, so that the two are equal, 0 of 236 were flagged. The pipeline treats equal neighbouring times as valid by design, so this error is invisible to it.

**Injection in the proportions of this study.** The overall figures hide large differences between error forms. We therefore injected 350 order errors in the forms and proportions we found in this study's data (Table 2).

*Table 2. Study-proportion injection (7,000 records, 350 injected, 6,650 clean).*

| Injected form | n | Corrected or flagged | Corrected to a wrong value |
|---|---|---|---|
| Sleep onset 12 h off | 102 | 100% | 0 |
| Bedtime and sleep onset swapped | 106 | 100% | 0 |
| Final awakening and get-up swapped | 25 | 100% | 0 |
| Get-up 12 h off | 17 | 100% | 0 |
| Bedtime 12 h off | 40 | 17.5% | 33 |
| Whole night 12 h off | 40 | 5.0% | 38 |
| Final awakening before bedtime | 17 | 0% | 17 |
| Final awakening 12 h off | 3 | 0% | 3 |
| **Total** | **350** | **74.0%** | **91** |

Overall, 74.0% were corrected or flagged and 91 were corrected to a wrong value; none of the 6,650 clean records was altered. The three forms that are mostly repaired wrongly are bedtime 12 h off, whole night 12 h off, and final awakening before bedtime. Performance therefore depends on the form of the error.

**Study data.** The pipeline's bedtime-to-sleep-onset corrections never use the self-reported SOL, so the self-report can serve as an independent check. In the delivered dataset, 80 records were changed by one of three correction types acting on the bedtime and sleep-onset pair (exchange of bedtime and sleep onset, 12-hour reduction of sleep onset, or exchange of sleep onset and final awakening) and had a comparable self-reported SOL; the corrected interval was closer to the self-report in 79 (98.8%). Across all 100 records with a changed interval and a comparable SOL, 99 were closer, and all 75 changed by the algorithm alone were closer. After the review files were applied, 226 of the 2,848 complete records still carried a `waiting` label, against 297 when the review files were not applied. `waiting` means that a flag remains that no reviewer has accepted as a non-error. We also ran the pipeline, without changing any threshold, on two public datasets (1,372 entries from 49 adults and 478 entries from 59 adults). These runs show that the pipeline handles other diary formats. Further benchmark results and threshold-sensitivity analyses are in the package vignette `validation-methodology` and in the validation report.

## Impact of Data Cleaning

Among the 2,848 records with complete timestamp entries, 123 contained physically impossible values before cleaning, defined as negative durations or sleep efficiency outside the 0–100% range; none remained after cleaning. All time arithmetic used `America/Los_Angeles`. Among the 1,685 records for which TST was computable both before and after cleaning, mean TST was essentially unchanged (mean change −0.02 minutes; 462.7 minutes both before and after). Fourteen records showed TST changes exceeding 30 minutes, including four exceeding 120 minutes. To assess record retention, we compared the cleaned dataset with a conservative baseline that excluded records containing physically impossible values without correcting them. Mean TST was 462.32 minutes in this restricted baseline (n = 1,664) and 462.84 minutes after cleaning (n = 1,717), a difference of approximately 0.52 minutes. Cleaning therefore yielded 53 additional records with computable TST while producing little change in mean TST relative to the restricted baseline. Of the 123 records with physically impossible timestamp-derived values, 56 had a computable TST after cleaning. Mean SOL decreased from 34.9 (SD = 108.6) to 28.9 minutes (SD = 36.2).

## Availability

The R package, vignette, and fixed-seed scripts used to reproduce the benchmark tables are openly available (Zenodo DOI: 10.5281/zenodo.23077702). The 1.9.0 release is archived at Zenodo (version DOI: 10.5281/zenodo.24408732); the delivered dataset was generated using a subsequent development version. Participant-level study data are not publicly available. A synthetic dataset capable of running the complete pipeline is distributed with the package.
