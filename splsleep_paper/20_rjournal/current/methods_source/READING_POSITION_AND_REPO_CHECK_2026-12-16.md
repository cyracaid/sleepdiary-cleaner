# Methods v5 meeting snapshot: where we stopped, and what the repository does now

Written 2026-12-16. Source: `~/Downloads/METHODS_v5_2026-12-04_en.docx` (file dated 2026-12-04; Maia's comments in it are dated 2026-12-03). It is stored unchanged next to this note. Nothing in `splsleep_paper/10_methods_BRM/current/` was overwritten.

This file is not the same as the repository's `METHODS_v5_2026-12-04_en.docx`. The Downloads copy has Maia's wording edits (for example "time tried to sleep" instead of "sleep onset" for the item, "entry" instead of "record"), her 10 comments, the AI-disclosure list at the top and the reading marker below. The repository copy has none of these. The Downloads copy is therefore the later one for wording.

## 1. Where the two of you stopped

The marker in the document reads "START HERE REVIEWING NEXT TIME". It sits inside the section **Flags, Human Review and the Final Record State**, in the third flag bullet (consistency and individual-baseline flags), right after the sentence that gives the three conditions for the personal-baseline flag (at least 5 absolute deviations from the participant's median, at least four times the median, above a minimum of 120 min for SOL or 60 min for WASO).

- **Read and agreed (treat as settled wording):** AI disclosure, Data, Data Cleaning Pipeline (Timestamps, Durations, Order of the clock time entries), and the Flags section up to and including the sentence above.
- **Not yet read together (still open):** the paragraph that starts "After excluding manually modified records..." (the participant counts and the `likely_false_positive` label), Worksheets, Joint review and the decision rule, Later check for misread items, What is left in the delivered data, Silent-error Audit and Correction Provenance, Validation (Tables 1 and 2), Impact of Data Cleaning, Availability.
- **Maia's open comments in the settled part:** comment 3 ("check that this is correct", on "in hours and minutes"), comment 4 (re-check the 2,848 / 2,860 / 2,857 counts after re-running the pipeline), comment 6 ("more detail needed", on "untrusted"), comment 10 (Worksheets: main text or Supplementary Materials), comment 11 (remove the SOL-longer-than-interval example as a flag), comment 12 (move the low-baseline rule detail to the Supplement), comment 13 (change "record" to "entry"). Comments 2, 8 and 9 are wording requests (use "try-sleep time"; one phrase for "entry"; one phrase for "human review" or "manual checking"). The full list is in `MAIA_COMMENTS_2026-12-03.md`.
- **Also open at the top of the file:** "Remaining tasks: numbers need to be updated, since the pipeline was updated."

Formatting in the .docx (checked 2026-12-16): the marker is highlighted yellow; the phrase "SOL longer than the bedtime-to-time-tried-to-sleep interval by more than 15 minutes," is in red, which is the text Maia's comment 11 says to remove as a flag.

## 2. Is the repository already implemented the way the settled text says?

Checked on 2026-12-16 against the code at HEAD (`30bde24`). The study data were not run; all counts and means in the text still have to be regenerated from the pipeline (this is Maia's comment 4 and the "Remaining tasks" line).

| Statement in the settled text | In the code | Verdict |
|---|---|---|
| Evening bedtime and try-sleep entries at or after 16:00 belong to the previous day | `R/timestamp_parse.R:241`, `hour > 15` then minus one day | Matches |
| Order, stage 1: get-up 12 h or more after final awakening, subtract 12 h repeatedly "until the gap was >12 hours" | `R/normalize_sequence.R:149-155`, loops while the gap is **at least** 12 h, so it stops when the gap is **under** 12 h | **Text is wrong**: should say "until the gap was under 12 hours" |
| Same for time tried to sleep "reported as occurring after bedtime" | `R/normalize_sequence.R:173-179`, only when sleep is 12 h or more after bed | **Text is incomplete**: the rule is "12 hours or more after bedtime", not "after bedtime" |
| Stage 2: adjacent times in the wrong order and less than 3 h apart are exchanged; sleep and awakening only if bed is not later than awakening and awakening is not exactly 00:00; equal times kept | `R/normalize_sequence.R:225-278` (`swap_threshold_hours: 3`; midnight guard at 251) | Matches |
| SOL/WASO "10:30" read as minutes:seconds only when the hours-and-minutes total would be "> 4 hours" | `R/interval_parse.R:537`, `mincalc >= 240`, so exactly 4 h is also recoded | **Text should say "at least 4 hours"** |
| TST = sleep period minus the self-reported SOL and WASO, where sleep period runs from sleep onset (try-sleep + SOL) to final awakening | `R/sleep_time_metrics.R:208-241`: TST = sleep period minus WASO. SOL is already inside the sleep period | **Text subtracts SOL twice** if read literally; should say "sleep period minus WASO" (Carney et al., 2012). The code changed to this on 2026-12-09, after v5 was written |
| Personal-baseline flag: at least 3 days, median at least 5 min, at least 5 absolute deviations, at least 4 times the median, minimum 120 min (SOL) / 60 min (WASO) | `inst/scripts/cross_participant_global_check.R:243-249`, `inst/config_default.yaml:308-325` | Matches for SOL. For WASO the minimum median is **3 min**, not 5 |
| SOL longer than the bedtime-to-try-sleep interval by more than 15 minutes is flagged (the example Maia's comment 11 wants removed) | Not found in `R/` or `inst/scripts`. `NEWS.md` (2026-12-09) says a SOL longer than that interval is not an error, because the item is the time the person tried to sleep | **Remove the example**, which agrees with Maia's comment 11 |
| Worksheet limits: errors at 7 h, 7 h, 24 h; unusual at 3 h and 15 h, 3 h, 3 h | `THRESHOLDS.md` table and `inst/config_default.yaml` | Matches (this part is after the marker, so not yet read together) |

Short answer to "has the repository been implemented the way we wrote it": yes for the timestamp rule, the order stages, the duration parser and the baseline flag, with four wording fixes needed in the settled text (12-hour loop, 12-hour sleep rule, the 4-hour boundary, WASO median) and two content fixes (TST formula; the SOL-versus-interval example). None of these needs a code change.

## 3. Repository changes after the v5 text (2026-12-04) that touch the Methods

- 2026-12-09, `823cddf`: TST follows Carney et al. (2012); a clock time typed as SOL or WASO is flagged.
- 2026-12-09, `43fc48c`: the benchmark no longer injects "SOL longer than the bedtime-to-sleep window" (so Table 1 in v5, with 14 types and 5,391 errors, is out of date; the new run has 13 types and 5,110 errors).
- 2026-12-10, `c2c2a22`: Dataset B's sleep-onset pair is the try-to-sleep time before and after correction. `19d9c6c` removes `validate_thresholds()` and Figure F09; `d1b861d` retires the Bland-Altman step from the validation write-up.
- The repository's working text `METHODS_REVISION_2026-11-24_en.md` already carries the 2026-12-09 numbers (for example 5,110 errors, "TST changed in 14"). The v5 snapshot still has the old ones (5,391; "TST changed in 27").

## 4. For the R Journal article

Reuse the settled part (Data through the baseline-flag sentence) after the six fixes above. Do not reuse anything after the marker until it has been read together. The article is about the package, so the study-specific counts (13,990 rows, 237 participants, review agreement) belong in a short example at most. Everything in the article that is a number must come from a run of the pipeline on the demo data, which the article can execute itself.
