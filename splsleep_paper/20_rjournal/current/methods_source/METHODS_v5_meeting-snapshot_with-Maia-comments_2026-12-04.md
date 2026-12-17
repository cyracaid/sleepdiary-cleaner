# AI disclosure:

-   Cyra wrote a first draft in Chinese

-   Cyra had AI translate to English -- Claude Opus

-   Had multiple AI agents (Gemini Student, ChatGPT 6, Claude Opus) read through the methods to make sure no steps were missing or incorrectly described

    -   Claude Opus checked local files

    -   The other two read the sleepcleanr github

    -   ChatGPT mostly edited the writing style

-   Claude Opus and Gemini Student updated the numbers

-   Then ran pipeline multiple times and checked to ensure that numbers in methods matched pipeline output

# Remaining tasks: 

-   Numbers need to be updated, since the pipeline was updated

# Methods

*Version 5, 2026-12-04 (repository commit f063170). Supersedes BRM_METHODS_v4_2026-10-29.*

## Data

The study dataset contained 13,990 EMA submission rows from 237 participants, with a maximum of 15 days of data per participant. Sleep was reported each morning in a diary that asked about the previous night. The items used in this paper were worded as follows:

-   Bedtime: "What time did you get into bed?"
-   Sleep time: "What time did you try to go to sleep?"
-   Sleep onset latency (SOL, self-reported): "How long did it take for you to fall asleep?"
-   Number of night awakenings: "How many times did you wake up, not counting your final awakening?"
-   Wake after sleep onset (WASO, self-reported): "In total, how long did these awakenings last?"
-   Final awakening: "What time was your final awakening?"
-   Time out of bed: "What time did you get out of bed for the day?"

Each clock time was answered as one item with two inputs: \[\[the hour and minutes, typed by the participant, and AM or PM, chosen from a list\]\]. SOL and WASO were typed as free text, where the prompt instructed them to enter duration in hours and minutes. Sleep onset time is a clock time calculated as sleep time plus self-reported sleep onset. The sleep period is the duration calculated between sleep onset clock time and final awakening clock time. Diary-derived total sleep time (TST) was calculated from the sleep period duration minus the self-reported SOL and WASO. If no awakenings during sleep were reported, WASO was set to 0. Otherwise, if any of the parts of this TST calculation were missing or could not be trusted (for example, when it was longer than the interval itself), then TST was left missing.

Among the morning diary records, 2,848 contained entries for all four clock times, 2,860 contained a self-reported SOL, and 2,857 of these could be converted to minutes.

## Data Cleaning Pipeline

We implemented a structured, auditable correction pipeline called `sleepcleanr`, an R package we created for non-destructive automated sleep diary processing with human review. The pipeline keeps every original response next to any changed value, and nights that are unusual for the sample but internally consistent are kept as reported. Each changed value carries a source label (algorithm, manual, or both); algorithmic changes also carry the name of the rule. The pipeline changes a value only in the cases described in this section; everything else it finds is flagged for a person to review, as described in the next section.

**Timestamps.** Clock times and AM/PM marks, recorded in separate fields, were combined into full timestamps. Evening bedtime and time tried to sleep entries at or after 16:00 were assigned to the preceding calendar day. All calculations used the study time zone, `America/Los_Angeles`, so that local clock differences across daylight saving changes were kept.

**Durations (SOL, WASO).** These were typed as free text, so the same duration arrived in many forms. Each entry was read in three steps: invalid strings were set aside, the format was repaired, and the result was converted to minutes. Entries that are empty or contain only letters were treated as missing. A missing colon was restored based on the number of digits (e.g., "0130" became 01:30, that is, 1 hour 30 minutes; "45" became 45 minutes). A misplaced colon was moved ("1:2:34" or ":0000" became a standard hh:mm form), and entries of greater than 60 minutes changed to hours (e.g., "90:00" was read as 90 minutes). An entry such as "10:30" could mean 10 hours and 30 minutes or 10 minutes and 30 seconds. We interpreted the entry as minutes and seconds only when the hours-and-minutes total would give a value of \>4 hours. Thus, an entry of "01:30" remained interpreted 90 minutes. Missing or untrusted WASO values stayed missing, and no timestamp or duration was imputed.

**Order of the clock time entries.** A common error was mis-entering the clock time for one item in place of another, which results in impossible calculations for TST and other sleep metrics. Therefore, the successive order of clock time entries for bedtime, time tried to sleep, final awakening, and time out of bed was enforced in two stages on records that had all four times. Stage 1 handles AM/PM and cross-day slips: if the get-up time was 12 hours or more after the final awakening, 12 hours were subtracted (repeatedly, until the gap was \>12 hours), and the same was done if time tried to sleep clock time was reported as occurring after bedtime. The sleep-to-awakening period had no such rule. Stage 2 handles reversed neighbors: if two adjacent time entries were in the wrong order but differed by less than 3 hours, suggesting that they were typed into each other's field, then the two values were exchanged. Time tried to sleep and final awakening were exchanged only if bedtime was not later than the awakening and the awakening was not exactly 00:00 (some participants typed 0 for "none"). Identical neighboring times were kept as entered. The thresholds and the full rule list are in the package documentation (vignette `pipeline-architecture` and `THRESHOLDS.md`).

## Flags, Human Review and the Final Record State

**What the flags are for.** Flags were used to mark an entry for a human to examine and make a determination about cleaning, imputing, or dropping. The automated pipeline added flags but left underlying values unchanged. Three kinds of flags were added:

-   *Parsing flags* mark duration entries (e.g., SOL, WASO) that could not be read with confidence. Entries that allowed both readings described above were labeled ambiguous (35 SOL and 11 WASO entries). Entries that could not be converted at all, such as strings of five or more digits, were flagged for manual checking.
-   *Order and plausibility flags* mark entries whose clocks times were still out of order after the two stages above, or whose intervals were too short or too long (see Worksheets \[below\] for the thresholds).
-   *Consistency and individual-baseline flags* mark values that disagree with another report of the same night or with the participant's usual values. A self-reported duration (e.g., SOL, WASO) that disagrees with the duration derived from the timestamps was flagged: for example, SOL longer than the bedtime-to-time-tried-to-sleep interval by more than 15 minutes, or self-reported WASO longer than the sleep period. Each participant was also compared with their own usual values, if they had at least 3 days of data and if their median values were at least 5 min (if the median value is \<5 min, an alternative flagging rule is used; see Supplementary Materials). An observation was flagged when it was far above the participant's median. Specifically, three conditions needed to be satisfied for an entry to be flagged: it had to be at least 5 absolute deviations from the median, at least four times higher than the participant's median, and above a minimum threshold for a given metric \[SOL: 120 min; WASO: 60 min).\
    \
    START HERE REVIEWING NEXT TIME:\
    After excluding manually modified records and records confirmed as not errors, 232 participants had enough observations for this comparison for SOL, 200 for WASO, and 235 for naps. In a later review stage, flagged SOL and WASO values also showed a suggested label based on the other sleep metrics of the same night; for instance, `likely_false_positive` marked an unusually long SOL on a night whose sleep efficiency and total sleep time looked ordinary. The label lets the reviewer see at once whether the rest of the night supports the value. Reviewers could accept or overrule it.

**Worksheets.** After the automatic corrections, each record was classified, and two worksheets were written for the reviewers. A record was an *error* if its times were still out of order, if sleep onset was more than 7 hours after bedtime, if get-up was more than 7 hours after the final awakening, or if the sleep period was longer than 24 hours. A record that was not an error was *atypical* if the sleep period was shorter than 3 or longer than 15 hours, or if sleep onset was more than 3 hours after bedtime, or get-up more than 3 hours after the final awakening. The error worksheet held 75 records and the atypical worksheet 37; these are all the rows the rules produced on this dataset.

**Joint review and the decision rule.** Two members of the research team went through both worksheets together, comparing each value with the same participant's other diary entries. For each record they could give a corrected value, exchange adjacent times, change AM/PM, keep the entry as written, or set it to missing. A value was replaced only when one reading was clearly supported by the participant's own entries; when it could not be read with confidence, the reviewers set it to missing and kept one possible reading as a note in the correction file. Before discussing, they agreed on 48 of 75 error records (64.0%) and 33 of 37 atypical records (89.2%); the rest were settled by discussion, and the agreed decision was written to the correction file. These figures describe agreement before discussion on one shared worksheet.

**Later check for misread items.** A separate, later check looked for entries in which a participant appeared to have misread what an item asked. The most common form was a final-awakening entry that held the clock time of a night waking, with 00:00 when there had been no waking; other forms were a get-up time whose hour had been lost (for example 00:15) and a probable AM/PM slip. This check produced 20 records from 10 participants. One reviewer read each record against the participant's full diary and listed those that remained uncertain \[\[AI-assistance disclosure, if any\]\]; these were decided jointly with the second reviewer under the rule above. Joint decisions were recorded for 6 records from 4 participants. In five, the misread time (three final awakenings and two get-up times) was set to missing, with a note giving the likely intended value; in one, the get-up time was moved by 12 hours to correct an AM/PM slip. Of the remaining 14 records, 7 were covered by the earlier decision described next, and 7 were reviewed and kept as entered. One earlier decision made under a different convention was kept: for one participant who answered the final-awakening item as the time of a night waking on every study day, the final awakening had been set to the get-up time, and both reviewers had confirmed this on the days they checked. For that participant the time between final awakening and getting up is zero by construction.

**What is left in the delivered data.** Every review decision was stored in a correction file and applied when the pipeline was re-run, so each manually changed value can be traced to a file row and carries the manual source label. A record that still carries a flag and has no recorded review decision is labelled as waiting for review; in the delivered dataset this applies to 226 of the 2,848 records with all four times (297 when the review files are not applied). These records are delivered unchanged, with their flags, so that analysts can decide how to treat them according to their research aims. As a descriptive reference, excluding them changes mean TST from 462.8 minutes (SD 76.5; n = 1,717) to 461.6 minutes (SD 75.0; n = 1,542), and mean self-reported SOL from 15.7 minutes (SD 18.3; n = 2,840) to 13.5 minutes (SD 15.2; n = 2,614). The delivered dataset was generated with `sleepcleanr` 1.9.0 plus later development commits (Git commit d144820, recorded in the run information file). It differs from the previous deliverable (commit 2cee827) only in five times that were set to missing after the later check for misread items.

## Silent-error Audit and Correction Provenance

**Audit of unflagged values.** After cleaning, we looked for errors that the pipeline might have passed without a flag. An automatic screen of self-reported SOL listed 188 participant-days whose value had not been flagged but looked suspicious: 78 with SOL of at least 60 minutes and 110 with SOL clearly longer than the bedtime-to-sleep-onset interval. The screen set aside 98 of them (89 because the value lay within the participant's own usual range, 9 because a manual correction file already held a decision on that day) and sent 90 to a person. Decisions from this audit were recorded in a ledger, one row per participant-day and item: 57 decisions, 52 on SOL, 4 on WASO and 1 on a timestamp. In 53 the original value was kept, in 2 it was corrected by hand, and in 2 it was set to missing. The four changed values were applied through the manual correction files and are in the delivered dataset.

**Correction provenance.** We then checked whether every changed value in the delivered dataset can be traced to its source. Of the 169 records with a changed value, 103 (60.9%) can be traced to a named algorithmic rule or a record-level review receipt. The other 66 each match a row in a manual correction file; 50 of them are older decisions made before the review-status system existed (Table S7).

## Validation

We tested the pipeline in five ways: a synthetic benchmark with injected errors, the same pipeline under other error rates and error mixes, an injection that copies the error forms found in this study, the study data itself, and two public diary datasets.

**Synthetic benchmark.** We generated 7,000 clean, plausible records (500 simulated participants, 14 days each, fixed random seed) and injected 5,391 errors of 14 types, each stored with its true value so that we could check both whether the pipeline reacted and whether the value it produced was right. Each type was injected at its own target count (400 for most types), independent of how common it is in real diaries, so that rare types could be measured. The other 1,609 records were left untouched as controls. Table 1 lists the types.

*Table 1. Injected error types and what the pipeline did with them.*

  Error type                                    What was injected                                                                  n           Corrected to the true value   Flagged for review only   Corrected to a wrong value
  --------------------------------------------- ---------------------------------------------------------------------------------- ----------- ----------------------------- ------------------------- ----------------------------
  Bedtime and sleep onset swapped               the two times typed into each other's field, gap under 3 h                         400         400                           0                         0
  Sleep onset and final awakening swapped       same, for this pair                                                                400         0                             400                       0
  Final awakening and get-up swapped            same, for this pair                                                                400         400                           0                         0
  Neighbouring pair reversed by more than 3 h   a reversal too large for the swap rule                                             400         243                           157                       0
  Wrong AM/PM                                   AM/PM wrong on bedtime or sleep onset, creating a gap of 12 h or more              400         226                           174                       0
  Wrong AM/PM and a swap together               both errors on one record                                                          400         152                           248                       0
  Clock time typed as SOL                       for example a sleep time "10:30" typed in the SOL field                            400         7                             393                       0
  Clock time typed as WASO                      the same, in the WASO field                                                        400         13                            387                       0
  Duration without a colon                      "130" instead of "1:30"                                                            400         400                           0                         0
  Misplaced colon                               "1:2:34", ":1234", "123:4"                                                         400         400                           0                         0
  Short duration read as minutes:seconds        a true "15 min" typed so that it looks like mm:ss                                  400         378                           18                        4
  Implausibly long SOL or WASO                  for example SOL = 200 min, unrelated to the person's baseline                      400         0                             400                       0
  One day far from the person's own baseline    SOL or WASO far above that participant's usual range, but plausible in isolation   236         0                             214                       22
  SOL longer than the bedtime-to-sleep window   reported SOL cannot fit between bedtime and sleep onset                            355         0                             355                       0
  **All injected errors**                                                                                                          **5,391**   **2,619 (48.6%)**             **2,746 (50.9%)**         **26 (0.5%)**

Of the 5,391 injected errors, 2,619 (48.6%) were restored to their true values, 2,746 (50.9%) were flagged for review without a change, and 26 (0.5%) were changed to a wrong value; none was left unchanged and unflagged. The types that are only flagged are flagged on purpose: for a long SOL, a person decides, because the pipeline cannot know the true value. The 26 wrong corrections come from two types: the short-duration entries read as minutes:seconds (4) and the one-day deviations (22). None of the 1,609 control records was flagged or changed, although these records were built to meet the benchmark's own validity criteria. When we repeated the benchmark with 2% to 20% of all rows corrupted, recall stayed between 98.6% and 100%, and no clean record was flagged or changed. As baselines on the same benchmark, leaving the data uncleaned detects none of the injected errors (0%), and a simple rule that flags a record when a duration entry is not a plain number or exceeds 720 minutes, when a clock time cannot be read, or when the four times are out of order detects 62.3% (pipeline: 99.5%); the simple rule flagged no control record.

**Mixes taken from the literature.** In two further injections we used the error proportions reported in published studies of sleep diaries. All 282 injected reversals of final awakening and get-up were corrected, and all 68 AM/PM errors were corrected or flagged. One form was not caught: when the get-up time was typed into the wake-time field, so that the two are equal, 0 of 236 were flagged. The pipeline treats equal neighbouring times as valid by design, so this error is invisible to it.

**Injection in the proportions of this study.** The overall figures hide large differences between error forms. We therefore injected 350 order errors in the forms and proportions we found in this study's data (Table 2).

*Table 2. Study-proportion injection (7,000 records, 350 injected, 6,650 clean).*

  Injected form                        n         Corrected or flagged   Corrected to a wrong value
  ------------------------------------ --------- ---------------------- ----------------------------
  Sleep onset 12 h off                 102       100%                   0
  Bedtime and sleep onset swapped      106       100%                   0
  Final awakening and get-up swapped   25        100%                   0
  Get-up 12 h off                      17        100%                   0
  Bedtime 12 h off                     40        17.5%                  33
  Whole night 12 h off                 40        5.0%                   38
  Final awakening before bedtime       17        0%                     17
  Final awakening 12 h off             3         0%                     3
  **Total**                            **350**   **74.0%**              **91**

Overall, 74.0% were corrected or flagged and 91 were corrected to a wrong value; none of the 6,650 clean records was altered. The three forms that are mostly repaired wrongly are bedtime 12 h off, whole night 12 h off, and final awakening before bedtime. Performance therefore depends on the form of the error.

**Study data.** The pipeline's bedtime-to-sleep-onset corrections never use the self-reported SOL, so the self-report can serve as an independent check. In the delivered dataset, 80 records were changed by one of three correction types acting on the bedtime and sleep-onset pair (exchange of bedtime and sleep onset, 12-hour reduction of sleep onset, or exchange of sleep onset and final awakening) and had a comparable self-reported SOL; the corrected interval was closer to the self-report in 79 (98.8%). Across all 100 records with a changed interval and a comparable SOL, 99 were closer, and all 75 changed by the algorithm alone were closer. We also ran the pipeline, without changing any threshold, on two public datasets (1,372 entries from 49 adults and 478 entries from 59 adults). These runs show that the pipeline handles other diary formats. Further benchmark results and threshold-sensitivity analyses are in the package vignette `validation-methodology` and in the validation report.

## Impact of Data Cleaning

Among the 2,848 records with complete timestamp entries, 123 contained physically impossible values before cleaning, defined as negative durations or sleep efficiency outside the 0--100% range; none remained after cleaning. All time arithmetic used `America/Los_Angeles`. Among the 1,685 records for which TST was computable both before and after cleaning, mean TST was essentially unchanged (mean change −0.02 minutes; 462.7 minutes both before and after). TST changed in 27 of these records (median absolute change 35 minutes, IQR 10 to 60); 14 changed by more than 30 minutes, including 4 by more than 120 minutes. To assess record retention, we compared the cleaned dataset with a conservative baseline that excluded records containing physically impossible values without correcting them. Mean TST was 462.32 minutes in this restricted baseline (n = 1,664) and 462.84 minutes after cleaning (n = 1,717), a difference of approximately 0.52 minutes. Cleaning therefore yielded 53 additional records with computable TST while producing little change in mean TST relative to the restricted baseline. Of the 123 records with physically impossible timestamp-derived values, 56 had a computable TST after cleaning. Mean SOL decreased from 34.9 (SD = 108.6) to 28.9 minutes (SD = 36.2).

## Availability

The R package, vignette, and fixed-seed scripts used to reproduce the benchmark tables are openly available (Zenodo DOI: 10.5281/zenodo.23077702). The 1.9.0 release is archived at Zenodo (version DOI: 10.5281/zenodo.24408732); the delivered dataset was generated using a subsequent development version. Participant-level study data are not publicly available. A synthetic dataset capable of running the complete pipeline is distributed with the package.
