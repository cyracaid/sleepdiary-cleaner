# For Maia: wording checks on the agreed Methods text, and three questions

Draft written 2026-12-16 for Cai to send. Not sent. English, because Maia reads English.

---

Hi Maia,

We are moving the Methods into the R Journal article. I copied the part we read together (Data, Data cleaning pipeline, and the Flags section up to the sentence about the personal-baseline thresholds) word for word. Before we finalise, I checked each statement against the current code. Everything matches except the six points below. I have not overwritten your text: the attached Word file shows each fix as a tracked change with the reason in a comment, your 10 comments are all still there, and the part we read together is in blue. In our working copy of the article I applied the six fixes so that it matches the code. Please accept or reject each one in the Word file.

## A. Six places where the text and the code differ

**1. Order of the clock time entries, stage 1 (12-hour rule).**
Now: "12 hours were subtracted (repeatedly, until the gap was >12 hours)".
Code: the step repeats while the gap is at least 12 hours, so it stops when the gap is under 12 hours.
Suggested: "until the gap was under 12 hours".

**2. Same sentence, time tried to sleep.**
Now: "the same was done if time tried to sleep clock time was reported as occurring after bedtime".
Code: it only applies when the time tried to sleep is 12 hours or more after bedtime.
Suggested: "the same was done if the time tried to sleep was 12 hours or more after bedtime".

**3. Durations: minutes and seconds.**
Now: "only when the hours-and-minutes total would give a value of >4 hours".
Code: the entry is recoded at 4 hours or more (240 minutes), so "04:00" is also read as minutes and seconds.
Suggested: "of at least 4 hours".

**4. TST (Data section).**
Now: "The sleep period is the duration calculated between sleep onset clock time and final awakening clock time. ... TST was calculated from the sleep period duration minus the self-reported SOL and WASO."
Code: sleep onset is already the time tried to sleep plus SOL, so the sleep period already excludes SOL. TST = sleep period minus WASO (Carney et al., 2012). Read literally, the current text subtracts SOL twice. This changed on 2026-12-09, after v5 was written.
Suggested: "TST was calculated from the sleep period duration minus the self-reported WASO."

**5. Flags, consistency bullet: the 15-minute example.**
Now: "SOL longer than the bedtime-to-time-tried-to-sleep interval by more than 15 minutes" (red in your file; your comment 11 says remove it as a flag).
Code: the pipeline no longer flags this (NEWS, 2026-12-09: a SOL longer than that interval is not an error, because the item is the time the person tried to sleep). So deleting it is consistent with the code. The sentence would then give only the WASO example.

**6. Flags, individual-baseline flag: median of at least 5 minutes.**
Now: "if their median values were at least 5 min".
Code: 5 minutes for SOL, but 3 minutes for WASO (`cross_participant.metrics.waso.min_baseline_for_spike`).
Suggested: "at least 5 min for SOL and 3 min for WASO".

## B. Your comments that are still open

I left these unapplied. Where a code check helps, it is noted.

| # | On | Your comment | Status |
|---|---|---|---|
| 2 | "Sleep time" (item list) | maybe clearer to call it try-sleep time | open, wording choice |
| 3 | "in hours and minutes" | check that this is correct | I did not find a check that decides this; the prompt wording is in the survey, not the code. Please confirm against the survey |
| 4 | the counts 2,848 / 2,860 / 2,857 | re-check after re-running the pipeline | open; needs a re-run on the study data (not done) |
| 6 | "untrusted" | more detail needed | open; item 4 above is related (what makes a TST part untrusted is in the code: missing, flagged by the parser, or longer than its interval) |
| 8, 13 | "entry" / "record" | use one word | open |
| 9 | "manual checking" | one phrase: human review or manual checking | open |
| 10 | "Worksheets [below]" | or Supplementary Materials? | open |
| 11 | the 15-minute SOL example | remove | agrees with code, see A5 |
| 12 | the low-baseline backup rule | move to the supplement | open |

## C. Where we stopped

Our read-through stopped inside the third flag bullet, right after the sentence ending "WASO: 60 min).". Everything after that (the sentence on the number of participants and the suggested label, Worksheets, joint review, the misread-item check, what is left in the delivered data, the audit, the validation tables, impact, availability) has not been read together. I did not copy any of it into the article.

Also, since v5 was frozen (2026-12-04), the code changed in ways that affect the later parts: TST follows Carney et al. (2012); the benchmark no longer has the "SOL longer than the window" error type (13 types, 5,110 errors instead of 14 and 5,391); `validate_thresholds()` and Figure F09 were removed. The numbers in the later sections of v5 therefore need to be re-run before we read them.

## D. Three questions about the 2023 scripts and the licence

The package grew out of scripts from 2023. The package licence (MIT) lists you and me as copyright holders, and CRAN will ask us to stand behind that.

1. Did you write all of the 2023 scripts yourself, or did anyone else in the lab write or edit parts of them?
2. Do you agree that the code is released under the MIT licence with you as a copyright holder?
3. Was the code written as part of a job or lab position, and does your university or the lab have a rule that gives it rights over code you write? If so, is the PI fine with it being released, and with the lab and study being named (the package description already names them)?

Thanks,
Cai
