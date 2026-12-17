# Maia's comments on the v5 meeting snapshot (2026-12-03)

Extracted from the .docx next to this file. `Anchored text` is what each comment was attached to.

## Comment 2 (2026-12-03)

- Anchored text: "Sleep time"
- Comment: maybe clearer to call it try-sleep time or something?

## Comment 3 (2026-12-03)

- Anchored text: "in hours and minutes"
- Comment: check that this is correct

## Comment 4 (2026-12-03)

- Anchored text: "2,848 contained entries for all four clock times, 2,860 contained a self-reported SOL, and 2,857"
- Comment: after re-running the pipeline, re-check these numbers

## Comment 6 (2026-12-03)

- Anchored text: "untrusted"
- Comment: more detail needed

## Comment 8 (2026-12-03)

- Anchored text: "entry"
- Comment: try to use this phrase consistently

## Comment 9 (2026-12-03)

- Anchored text: "manual checking"
- Comment: stick with one phrase: human review, or manual checking

## Comment 10 (2026-12-03)

- Anchored text: "Worksheets [below]"
- Comment: or Supplementary Materials?

## Comment 11 (2026-12-03)

- Anchored text: "SOL longer than the bedtime-to-time-tried-to-sleep interval by more than 15 minutes,"
- Comment: remove this as a flag

## Comment 12 (2026-12-03)

- Anchored text: "; see Supplementary Materials"
- Comment: this detail can go into the supplementary material:This rule is a backup for participants whose values are usually very low.Why it is needed: the main rule only runs when the participant's own median is at least 5 minutes. For someone who usually reports an SOL of 0–5 minutes, the main rule never applies. If that person enters 240 minutes one day, nothing flags it, even though it is most likely an entry error (240 typed for 24, or a clock time typed into the duration field).What the backup rule does:A value is flagged when the participant's median is below 15 minutes (they usually fall asleep almost at once) and that day's value is above 180 minutes (over 3 hours).It does not use the MAD or the "times the median" condition. It looks only at these two numbers.Example: a participant's SOL over 10 days is 2, 3, 5, 0, 5, 3, 2, 240, 4, 3. The median is 3 minutes.The main rule does not apply, because the median (3) is below 5.The backup rule flags the 240 day, because 3 < 15 and 240 > 180.The "consistent pattern" exclusion still applies: if the participant has at least 3 days above the minimum value (120 minutes for SOL), and those days are at least half of their days, this is how they usually are, and nothing is flagged. Someone with a median below 15 minutes would rarely meet this in practice.The code is in inst/scripts/cross_participant_global_check.R:259-263, 282. Both cut-offs can be changed in the config, separately for each measure (low_baseline_median_lt, low_baseline_value_gt).

## Comment 13 (2026-12-03)

- Anchored text: "record"
- Comment: change "record" to "entry"
