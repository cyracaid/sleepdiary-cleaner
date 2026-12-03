# Supplementary Methods

*Version 5, 2026-12-04 (repository commit f063170). Goes with METHODS_v5_2026-12-04.*

*Draft, 2026-11-25. Written from the code (`R/`, `inst/scripts/`, `inst/config_default.yaml`) and the v4 method draft. Thresholds are the defaults used for the study run; every one can be set in the configuration file. One definition (S4, box) is still to be confirmed with the study team.*

## S1. What the pipeline does, in order

| Step | What it does | Changes a value? |
|---|---|---|
| 1, 1.5 | Loads the data and checks the columns exist; screens for clock times typed into a duration field | No |
| 2 | Rebuilds each time from its hour-minute and AM/PM fields | Yes (format only) |
| 3 | Reads SOL, WASO, nap and exercise durations and converts them to minutes | Yes (format only) |
| 4 | Puts the four times in order (12-hour slips, reversed neighbours) | Yes, by rule |
| 5, 5.75 | Classifies each record as error, atypical or clean and writes the review worksheets | No |
| 6, 6.5 | Applies the manual corrections, duration corrections and accepted metrics | Yes, from files written by people |
| 7 | Computes the sleep metrics | Adds columns |
| 8 | Flags what is left | No |
| 8.5 | Compares each day with the participant's own usual values | No (adds review flags) |
| 9, 10 | Draws the figures and writes the two delivered datasets | No |

Every automatic change carries the name of its rule, and the value as typed is kept beside the corrected one.

## S2. Timestamps (Step 2)

Each time is rebuilt from its hour-minute field and its AM/PM field. Periods and semicolons become a colon; a single-digit hour is padded ("7:30" becomes "07:30"); an hour with no minutes gets ":00"; an hour above 12 is read as a 24-hour entry and no AM/PM conversion is made; an hour above 24 is invalid. A text-to-number conversion that fails leaves the value missing and flags it, so an unreadable entry never becomes a plausible number.

For the two evening variables, bedtime and the time the participant tried to go to sleep, a parsed time whose hour is **greater than 15 (16:00 or later)** is moved to the previous calendar day, so that 11:30 PM belongs to the night before the morning the diary was written. Entries from 01:00 to 05:59 are treated as AM and are not flagged. All times are interpreted in `America/Los_Angeles` (configuration key `data.timezone`). A time inside the spring-forward gap is kept, at the first instant that exists; the repeated hour in autumn stays ambiguous.

## S3. Durations (Step 3)

SOL, WASO, naps and exercise are typed as free text and are read as follows.

1. **Invalid entries.** Empty entries and entries containing only letters are treated as missing. The placeholder "p" is read as zero.
2. **Already hh:mm.** A string of the form `dd:dd` is kept. Minutes of 60 or more (up to three digits) are carried into hours. A minute field longer than three digits goes to manual check. When the hours are 10 or more and the minutes are `00`, the two are exchanged, so "90:00" is read as 90 minutes, not 90 hours.
3. **No colon.** Four digits get a colon after the second ("0130" becomes 01:30); "000" becomes 00:00; two digits become 00:dd ("45" is 45 minutes); one digit becomes 00:0d. Five or more digits, and any three-digit string other than "000", go to manual check.
4. **Misplaced colon.** Strings such as `d:d:dd`, `:0000`, `d:ddd`, `ddd:d`, `dddd:` and `0:dd:dd` are rewritten to `dd:dd`.
5. **Decimal hours.** A decimal number is read as hours when its integer part is 0 or it starts with a point, or when its decimal part is not exactly two digits: "1.5" becomes 90 minutes and ".5" becomes 30 minutes ("decimal hours -> minutes" is recorded as the correction). A decimal part of exactly two digits, such as "1.30", is read as a mistyped colon (1:30).
6. **Minutes and seconds.** "10:30" may mean 10 hours 30 minutes or 10 minutes 30 seconds. An entry is re-read as minutes and seconds only when the hours-and-minutes reading would be 240 minutes or more, the first part is between 1 and 59 and the second part is below 60. The row is then labelled ambiguous and flagged. In the study data this applied to 35 SOL and 11 WASO entries. An ordinary "01:30" stays 90 minutes.
7. **Review flags.** A result is flagged when it is negative or above 10,000 minutes, when SOL is above 360 minutes, WASO above 240, a nap above 720 or exercise above 360 minutes, or when a non-empty string could not be converted.

Each row keeps three things: the minute value, a review flag, and the list of corrections made.

## S4. Order of the four times (Step 4)

The order bedtime ≤ time tried to go to sleep ≤ final awakening ≤ get-up is enforced on records that have all four times, in two stages.

**Stage 1: AM/PM and cross-day slips.** Only two intervals have this rule.

- If get-up is 12 hours or more after the final awakening, 12 hours are subtracted from get-up, repeatedly, until the gap is below 12 hours.
- If the time tried to go to sleep is 12 hours or more after bedtime, the same is done to it.
- The interval from the time tried to go to sleep to the final awakening has **no** 12-hour rule.

**Stage 2: reversed neighbours.** If two adjacent times (bedtime and the sleep time, the sleep time and the final awakening, the final awakening and get-up) are in the wrong order by **less than 3 hours**, which suggests they were typed into each other's field, the two values are exchanged. Exceptions and limits:

- A pair reversed by 3 hours or more is **not** exchanged; it is left for the order check and for human review.
- The sleep time and the final awakening are exchanged only if bedtime is not later than the final awakening, and **never** when the final awakening is exactly 00:00 (some participants type 0 for "none"; this guard was added in version 1.9.0).
- Identical adjacent times are not errors: equal entries can be valid.

Records whose order cannot be resolved, or whose derived intervals are implausible, are flagged for review, not changed.

> **Open definition, to confirm with the study team.** The questionnaire asks "What time did you **try to go to sleep**?" for this field (reply from the study team, 2026-11-25), but the pipeline code and several documents call the same time "sleep onset". The code then computes *SOL (from the times)* as this time minus bedtime, the *sleep period* as the final awakening minus this time, and *TST* as the sleep period minus WASO, **without subtracting the self-reported SOL**. If the field is the time the person tried to go to sleep, then "SOL (from the times)" is the interval from getting into bed to trying to sleep, not the time taken to fall asleep, and TST as computed includes the time taken to fall asleep. In the delivered data the self-reported SOL has a mean of about 16 minutes (median 10). The SOL-window flag in S7 ("self-reported SOL exceeds the bed-to-sleep window") assumes the other reading. Until this is settled, the wording "sleep onset" in this document should be read as "the time the participant tried to go to sleep".

## S5. Classification and review worksheets (Step 5)

After Step 4, each record is classified. A record is an **error** and is written to the error worksheet if at least one of these holds: the times are still out of order; the time tried to go to sleep is more than 7 hours after bedtime; get-up is more than 7 hours after the final awakening; or the sleep period (final awakening minus the sleep time) is longer than 24 hours. A record that is not an error is **atypical** and is written to a second worksheet if the sleep period is shorter than 3 or longer than 15 hours, or the sleep time is more than 3 hours after bedtime, or get-up is more than 3 hours after the final awakening. A record with identical adjacent times is classed *equal time* and is not an error. In the study data the two worksheets held 75 and 37 records.

## S6. Sleep metrics (Step 7)

Computed only after all corrections: time in bed = get-up minus bedtime; sleep period = final awakening minus the sleep time; TST = sleep period minus WASO; sleep efficiency = TST divided by the sleep period. A self-reported WASO that is negative, flagged by the duration parser, or longer than the sleep period is not used, and TST is then missing. A self-reported SOL longer than the sleep period is marked untrusted.

## S7. Flags (Step 8)

Four groups of flags are assigned, and a record can carry several: timestamp (order or range violations), duration (a format problem in an interval string, including the minute:second reinterpretation of S3), amount (substance entries) and self-report (metric checks). The metric checks flag: SOL above 120 minutes; sleep efficiency below 0% or above 100%; TST divided by time in bed below 0.5 or above 1.0; self-reported SOL longer than the bedtime-to-sleep interval by more than 15 minutes; and self-reported WASO longer than the sleep period (see the open definition in S4 for the first of the two interval rules). A severity grade counts efficiency below 70%, SOL above 1 hour and WASO above 1.5 hours as one flag each: one flag is minor, two or more are major. These limits are lenient on purpose; they were set on a healthy young-adult sample to catch entry errors and gross outliers, not to diagnose insomnia.

## S8. Comparison with the participant's own values (Step 8.5)

For a participant with at least 3 usable days, the median and the median absolute deviation (MAD; never taken as less than 1) of SOL, WASO, naps and each exercise type are computed. Days already accepted by a reviewer as not an error, and days a person has corrected, are left out. A day is flagged as a spike if **all** of these hold: its value is at least 5 MADs from the participant's median; the median is at least the minimum baseline for that measure; the value reaches the absolute floor for that measure; and the value is at least 4 times the median. A value above a second limit from a participant whose median is below a low limit is also flagged without the other conditions. A participant who is above the floor on at least 3 days and on at least half of their days is treated as consistently high and is not flagged by either rule.

This step does **not** change any value, but it adds the flagged days to the review queue (their review flag is set and the note names the cross-participant check).

*Table S5. Step 8.5 limits (minutes; `cross_participant` in `inst/config_default.yaml`).*

| Measure | Minimum median | Absolute floor | Low-baseline median below | Low-baseline value above |
|---|---|---|---|---|
| SOL | 5 | 120 | 30 | 240 |
| WASO | 3 | 60 | 15 | 120 |
| Naps | 5 | 360 | 10 | 360 |
| Light exercise | 5 | 240 | 15 | 270 |
| Moderate exercise | 5 | 180 | 10 | 210 |
| Vigorous exercise | 5 | 120 | 5 | 180 |
| Strength exercise | 5 | 120 | 5 | 150 |

Common to all: at least 3 days, at least 5 MADs from the median, at least 4 times the median.

## S9. Other thresholds in effect for the study run

*Table S6.* Values with a configuration key can be changed in the configuration file; values marked "in code" are fixed.

| Step | Rule | Value | Configuration key |
|---|---|---|---|
| 2 | Evening time parsed with hour above this is moved to the previous day | 15 (i.e. 16:00 and later) | in code (`timestamp_parse.R`) |
| 3 | `dd:00` with dd at least this is read as `00:dd` | 10 | in code |
| 3 | hh:mm read as mm:ss when it would otherwise be at least | 240 min | in code |
| 3 | Duration review flags: SOL / WASO above | 360 / 240 min | in code |
| 3 | Duration review flags: nap / exercise above | 720 / 360 min | `timestamp.interval.max_nap_minutes` / `max_exercise_minutes` |
| 4 | Gap that triggers the 12-hour correction | 12 h | `timestamp.sequence.max_gap_hours` |
| 4 | Adjacent times reversed by less than this are exchanged | 3 h | `normalize.swap_threshold_hours` |
| 5 | Error: sleep time after bedtime by more than | 7 h | `classification.step5.error.bed_to_sleep_max_hours` |
| 5 | Error: get-up after awakening by more than | 7 h | `classification.step5.error.awake_to_getup_max_hours` |
| 5 | Error: sleep period longer than | 24 h | `classification.step5.error.sleep_to_awake_max_hours` |
| 5 | Atypical: sleep period shorter / longer than | 3 / 15 h | `classification.step5.unusual.sleep_to_awake_min_hours` / `_max_hours` |
| 5 | Atypical: sleep time after bedtime by more than | 3 h | `classification.step5.unusual.bed_to_sleep_max_hours` |
| 5 | Atypical: get-up after awakening by more than | 3 h | `classification.step5.unusual.awake_to_getup_max_hours` |
| 6.5 | Clock-time rule for SOL / WASO text the parser reinterpreted | on | `duration_clock_rule.enabled` |
| 6.5 | SOL typed as a clock time: must be within this of the recorded sleep onset (12-hour dial) | 5 min | `duration_clock_rule.tolerance_min` |
| 6.5 | SOL typed as a clock time: must fall this far or less after the recorded bedtime | 60 min | `duration_clock_rule.window_min` |
| 6.5 | A typed time this close to the bedtime or sleep onset counts as clock-like | 15 min | `duration_clock_rule.near_min` |
| 8 | SOL flagged above | 120 min | `classification.metric_validation.sol.excessive_minutes` |
| 8 | Self-reported SOL flagged when longer than the bedtime-to-sleep-onset interval by more than | 15 min | `classification.metric_validation.sol.window_tolerance_minutes` |
| 8 | Efficiency flagged outside | 0 to 100% | `classification.metric_validation.se.min_valid_percent` / `max_valid_percent` |
| 8 | TST / time in bed flagged outside | 0.5 to 1.0 | `classification.metric_validation.tst_tib_ratio.min_ratio` / `max_ratio` |
| 8 | Severity: efficiency below / SOL above / WASO above | 70% / 1 h / 1.5 h | `classification.flag_severity.*` |
| 8 | Suggested label `likely_false_positive`: SOL above 120 min, efficiency within 0 to 100%, TST / time in bed normal | 120 min; 0 to 100%; normal or normal-low ratio | `review.suggestions` |
| 8.5 | Days needed; MADs from the median; multiple of the median | 3; 5; 4 | `cross_participant.*` |

## S10. Provenance of changed records

*Table S7. Where each changed value in the delivered dataset comes from (169 records with a changed value).*

| Source of the change | Records | Traced by |
|---|---|---|
| Algorithm only | 84 | rule name (84) |
| Algorithm and manual | 8 | rule name (8), of which 6 also have a review receipt |
| Manual only | 77 | review receipt (11); a row in a manual correction file only (66) |
| **Total** | **169** | rule name or review receipt: 103 (60.9%); manual correction file only: 66 |

Of the 66 records traced only to a manual correction file, 50 are older decisions made before the review-status system existed; they are in the review queue with the resolution marked as unknown. The other 16 were never entered in the review queue: 10 from the nap and exercise file, 4 from the sleep-metric duration file and 2 from the error file. One of the 66 file rows has no row number and is matched by participant and day, as the pipeline applies it.

The rule names, for the 92 records changed by a rule: exchange of bedtime and sleep onset (39), 12-hour reduction of sleep onset (39), exchange of final awakening and get-up (9), exchange of sleep onset and final awakening (3), 12-hour reduction of get-up (2).
