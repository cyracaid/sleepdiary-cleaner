# Changelog

## sleepcleanr (development version)

### Changed

- The Step 6.5 clock-time rule now reads a SOL typed as a clock time
  against the try-to-sleep time, not the bedtime. SOL is the time from
  trying to sleep to falling asleep, so the old recompute (typed time
  minus bedtime) gave the bedtime-to-try-sleep interval, and it only
  fired within 5 minutes of the try-to-sleep time. The new rule, in
  order: when the typed time minus the try-to-sleep time (12-hour dial)
  is above 0 and within the person’s own SOL range, SOL is that
  difference (the person worked out when they fell asleep); when the
  typed time is exactly the try-to-sleep time, SOL is 0; any other
  clock-like SOL keeps the parser’s value and is flagged for a person
  through `duration_totalmin_sol_estimate_am_checkforerrors`, so it
  reaches the Step 8 review list (before, these rows were logged as
  “left for review” but not flagged). The person’s own range is the
  minimum to maximum SOL over their nights whose SOL the parser read as
  plain minutes; reinterpreted or clock-like entries do not count. A
  clock-like SOL is no longer set to missing for matching the bedtime:
  it is flagged, and the log names the clock time it matches. New key
  `duration_clock_rule.min_own_nights` (default 3); `tolerance_min` and
  `window_min` are removed. Step 8 no longer adds
  `SOL_estimate:equals_clock_time` to a row the clock-time rule
  resolved. Outputs change for rows with a clock-like SOL:
  `sol_selfreport_minutes`, `sol_h`, TST, sleep efficiency,
  `flag_severity`, `duration_clock_rule_log.csv`, F18 and F19.
- A SOL typed as a whole hour (“1:00”, “2:00”, “12:00”, …) is no longer
  always read as a duration. Such text can mean “it took an hour” or “I
  fell asleep at 1 o’clock”, and neither reading wins by default. The
  clock reading is possible when, as a fell-asleep time, it comes after
  that night’s try-to-sleep time and lies within the person’s own usual
  fell-asleep times (try-to-sleep time + SOL over their plain-minute
  nights). When it is not possible the written reading is kept, as
  before. When it is, SOL becomes typed time minus try-to-sleep time
  only if that fits the person’s own SOL range and the written reading
  does not; when both give the same minutes the value is kept; anything
  else is flagged for a person. A whole hour within `near_min` of that
  night’s bedtime or try-to-sleep time (for example “1:00” with a
  try-to-sleep time of 01:00) is also flagged, unless on another night
  the person typed an SOL of an hour or more whose typed time cannot be
  a fell-asleep time that night (before the try-to-sleep time or 6 h or
  more after it); such a person reports long durations, so the whole
  hour is kept as written. It is also kept as written when, on another
  night with bedtime or try-to-sleep at that same hour, the person typed
  an ordinary duration: they know the question asks how long. Rows kept
  for either reason carry a `clock-time rule:` note in
  `_correctionsmade` and are not flagged for review. Whole-hour entries
  no longer count toward a person’s own SOL range or usual fell-asleep
  times.

## sleepcleanr 1.11.0

### Changed

- Total sleep time now follows Carney et al. (2012): TST = (get-up −
  try-to-sleep) − SOL − WASO − (get-up − final awakening). The diary’s
  sleep item asks when the person *tried* to go to sleep, so
  `self_diffcalc_sleeponset` is now that time plus the self-reported SOL
  (it used to be the try-to-sleep time itself, so SOL was never
  subtracted and TST was too long by the SOL). The sleep period starts
  at this calculated onset. TST is missing when SOL is missing or
  untrusted, or when the get-up time is missing.
  `self_diffcalc_sol_minutes` keeps its name but is the bed-to-try-sleep
  interval, not SOL.

- WASO is 0, not missing, on a night where the WASO-duration item was
  left blank and the reported number of night awakenings is 0: the diary
  skips the duration item after “0 awakenings”, so the blank means no
  WASO. `waso_duration_for_metrics_status` gets the new value
  `zero_no_awakenings`,
  `duration_totalmin_waso_estimate_am_mincalc_used` and `waso_h` are 0,
  and total sleep time is computed for these nights instead of being
  left missing. A blank WASO with one or more awakenings, a blank
  awakenings count, or a typed entry that could not be read stays
  missing as before. Without a `num_waso_estimate_am` column nothing
  changes.

- A SOL typed exactly as that night’s bedtime or sleep time, or a WASO
  typed exactly as that night’s final awakening or get-up time (for
  example the sleep time “01:23” typed into the SOL field), is now
  flagged for review, with the note `SOL_estimate:equals_clock_time` or
  `WASO_estimate:equals_clock_time`. Only identical text counts; records
  already corrected by hand are not flagged.

- Figures F29, F30 and F36 are redrawn. They read the
  bedtime-to-try-sleep interval as SOL, which it is not (see the TST
  change above). F29 (“SOL perception bias”) is now a correction
  direction check: for each record whose bedtime or try-sleep time an
  algorithmic swap or 12-hour rule changed, it shows whether the
  interval moved closer to the self-reported SOL; SOL is a reference for
  direction only and no record is flagged on the gap. F30 (“WASO
  perception bias”) compared reported WASO with the time from the final
  awakening to getting up, which is not WASO; it now shows reported WASO
  by the reported number of night awakenings. F36 (“TIB = TST + SOL +
  WASO”) is now time in bed in five parts (in bed before trying to
  sleep, SOL, TST, WASO, awake after the final awakening), which add up
  to time in bed. File names and F-numbers are unchanged; the
  figure-reference cards and captions are rewritten.

- “SOL” now always means the self-reported SOL. The contract column
  `sol_h` and the visualization’s `sol_h` are the self-reported SOL in
  hours (they were `self_diffcalc_sol_minutes / 60`, the
  bedtime-to-try-sleep interval), so the `flag_severity` rule “SOL above
  1 h”, `flag_high_sol`, F23, F26 and F27 use it. F37 and the Mean SOL
  in `RUN_INFO.txt` and `correction_status.csv` (`sol_mean_min`) use the
  self-reported SOL that passed its checks.
  `flag_sleep_calculation_issue` (interval and SOL differ by more than
  30 min) is removed, and F05 shows three flags: the two are different
  spans and are not compared.
  [`figure_cleaning_effect()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/figure_cleaning_effect.md)
  panels A and C show the bedtime-to-try-sleep interval before and after
  correction, labelled as such; they used to show self-reported SOL as
  “before” and the interval as “after”.
  [`flag_statistical_outliers()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/flag_statistical_outliers.md)
  labels its default metrics `bed_try_interval` and `waso_per_awakening`
  instead of `sol` and `waso`. The Step 8 interval check
  (`sol_category`, tags `SOL:negative` / `SOL:excessive`) is unchanged;
  its review-suggestion reasons now say bedtime-to-try-sleep interval.
  Outputs change: `flag_severity` counts, F05, F23, F26, F27, F37 and
  `sol_mean_min`.

### Fixed

- The Step 6 recheck after manual corrections
  (`recalculate_and_mark_errors()`) now classifies with the same rule as
  the Step 5 worksheets and
  [`eval_data_category()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/eval_data_category.md):
  a sleep time equal to the awake time is `error`
  (`sleep_awake_equal_error`), not `unusual`; equal bed/sleep or
  awake/get-up times in an otherwise ordered night are `equal_time_ok`
  before the 7 h and 24 h gap checks; equal times are matched within
  0.01 h; `error_type` follows the Step 5 priority order and
  `multiple_errors` is gone. Before, a record could be on the error
  worksheet yet ship as `unusual`, or the other way round. The final
  `data_category` can change for these records.
- A manual instruction aimed at a time that is missing in the data is no
  longer skipped in silence. A full date and time (`YYYY-MM-DD HH:MM`)
  now fills it; any other value (`HH:MM`, `Same day ...`,
  `Plus/Minus 12 hours`) has no date to anchor on, is listed in
  `manual_corrections_not_applied.csv` with the reason, and its record
  is `needs_review`. Before, the row could count as incorporated while
  the time was still missing.
- `manual_error_correction_updated.csv` marks `manually_corrected` by
  the (pid, day_num) pair. It used to mark every corrected pid on every
  corrected day, so rows that were never applied showed `TRUE`.
- [`handle_missing()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/handle_missing.md)
  puts `derived_na` on rows whose timestamps are all present but whose
  metric is missing, as documented. It used to put it on rows with
  partly missing timestamps (overwriting `partial_timestamps_na`) and
  never on the documented case.
- [`figure_pipeline_workflow()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/figure_pipeline_workflow.md):
  the “Final Clean” box no longer subtracts error and unusual records
  twice. With uncorrected error or unusual records it showed too few
  clean records, or a negative number.
- In Dataset B (`cleaned_data_prepostcorrection`),
  `sleeponset_postcorrection` is again the corrected try-to-sleep time,
  the same quantity as `sleeponset_precorrection`. With the TST change
  above it had become the calculated sleep onset (try-to-sleep time plus
  SOL), so the before and after columns differed by the SOL on rows that
  were not corrected. The calculated onset stays in Dataset A as
  `sleeponset_selfreport_ts`. Only the column dictionary changed; column
  names and order are the same.

### Removed

- `validate_thresholds()` and its `print`/`plot` methods, the
  Bland-Altman plots and `threshold_validation.csv` written to the
  verification folder, and Figure F09 (thresholds vs Bland-Altman noise;
  Supplement Figure S8). They compared reported SOL with the
  bedtime-to-sleep-time interval and reported WASO with the average
  awakening length (WASO divided by the number of awakenings). Neither
  pair measures the same quantity twice, and the diary has no second
  measure of SOL or WASO, so there is no noise band to judge the
  thresholds against. The `visualization.threshold_noise` key is gone; a
  config that still sets it is ignored. There are now 36 figures (20
  pipeline-cleaning, 16 research-ready); F-numbers of the other figures
  are unchanged, and Supplement figures S9-S24 become S8-S23.
  [`bland_altman()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/bland_altman.md)
  stays, for studies with a second measure such as actigraphy; its
  example now uses one.

### Validation

- The synthetic benchmark no longer injects `sol_window_contradiction`
  (a SOL longer than the bedtime-to-sleep interval): the sleep item is
  the time the person tried to sleep, so that SOL is not an error.
  Re-run on 2026-12-09: 5,110 injected errors in 13 types plus 1,890
  clean controls; 2,640 (51.7%) restored to the true value, 2,408
  (47.1%) flagged without a change, 62 (1.2%) changed to a wrong value
  (53 one-day deviations, 9 minutes:seconds readings); no control
  flagged or changed; pooled recall 0.988 \[0.985, 0.991\]. The 62 is
  higher than the earlier 26 mainly because the re-injection gave 310
  one-day deviations instead of 236. The prevalence grid, the four-seed
  check and the multiverse were re-run as well: recall 93.2% to 100%
  over the 16 grid cells (97.9% to 99.2% with all types in equal
  numbers), 0.988 to 0.991 across seeds; the threshold sweep was not
  re-run. `downstream_sensitivity.csv` was re-run for its multiverse
  rows; its two real-data rows come from the output re-delivered on
  2026-12-09 (B2: 103 records instead of 1,131, because a blank WASO
  after zero awakenings now counts as 0); B1 no longer matches the
  current TST definition. Mean TST in the multiverse base specification
  is 7.77 h instead of 8.06 h because TST now subtracts the reported
  SOL. Both OAT seeds now keep the AM/PM flip trigger and the
  adjacent-swap threshold, so the main specification curve
  (`spec_curve.csv`) is the full 9-spec grid instead of the 3 AM/PM-flip
  specs; mean TST moves from −9 to +3 min across it.
  `validation/run_all.R` now runs `seed_sensitivity.R` before
  `multiverse.R`, which reads it.
- `validation/synthetic/metric_distortion.R` takes the pipeline arm’s
  sleep time from `time_sleep_corrected`, as for the other arms;
  `sleeponset_selfreport_ts` now includes the SOL.

## sleepcleanr 1.10.0

### Fixed

- `timestamp.interval.max_plausible_minutes`, `max_nap_minutes` and
  `max_exercise_minutes` in the configuration now take effect. Step 3
  used fixed ceilings of 10000, 720 and 360 minutes and ignored these
  keys, so changing them did nothing. The defaults are the same values,
  so a run with the default configuration gives the same results;
  `effective_rules.csv` now lists the three keys.
- The duration comparison columns added to the review data frames
  (`duration_from_data_min`, `duration_calculated_min`,
  `duration_difference_min`, `duration_difference_h`, `duration_match`)
  no longer compare the time-derived sleep period with a self-reported
  SOL, WASO or nap duration. `find_duration_columns()` now accepts only
  a total-sleep-duration column and returns `NULL` otherwise, in which
  case the comparison columns are not added. They are not written to any
  delivered file; no flag or correction used them.

### Added

- Manual correction files accept `Set to missing` as a correction value
  (`correct_value` / `correct_value_2` in the error file,
  `correction_value` / `_2` in the unusual file). It blanks the named
  time column(s) and keeps the column’s class and time zone. Write
  `Set to missing`, not `NA`:
  [`read.csv()`](https://rdrr.io/r/utils/read.table.html) turns a cell
  that says NA into an empty value before the engine sees it. The script
  copy in `inst/scripts/` reads it too.
- Figures F20 and F21 (`pipeline_cleaning/`). F20 shows, for each form
  of an out-of-order night, how often the rules put the time back to the
  true value in a synthetic test (with the number of rows changed to a
  wrong value); it reads `reversal_injection_outcomes.csv`, shipped in
  `inst/extdata/`, and is switched by
  `visualization.detection_outcomes.enabled`. F21 shows this study’s
  out-of-order nights before and after the corrections, by family of
  mechanism. There are now 37 figures (21 pipeline-cleaning, 16
  research-ready).
- `detection_outcomes_v4_current.csv`, the table Figure F08 reads, is
  now shipped in `inst/extdata/`. Before, F08 could only be drawn when
  the run started in a repository checkout, and was skipped from an
  installed package.

### Changed

- Figure F21 now has two panels. Panel A splits the nights put right
  into those the algorithm put right and those put right only after
  human review (it reads `correction_type` and `manually_corrected`,
  which `corrected_ema_data` does carry; the earlier note that the data
  had no such column was wrong). Panel B shows, for each study day, the
  share of complete nights that were out of order, against the overall
  share; it draws counts only and no test. The figure number, file name
  and the 37-figure count are unchanged.
- The figure documentation is now two pages, in both languages.
  `interpreting-output` keeps the terminology and the reading/review
  guide (§1–§7); the new `figure-reference` article holds the figure
  index and all 37 figure cards (§1–§5). Card captions are numbered in
  paper order — Methods 1–2, Results 3–13, Supplement S1–S24 — and the
  index maps each paper number onto the `F` number used everywhere else.
- Every figure writes its `F` number into the in-figure title
  (`Figure F05: …` where it used to say `Figure 11: …`), so the file
  name, the in-figure title and the card heading now agree. That pass
  touched titles only; the numbering change below moved the file names
  too.
- The four newest figure cards (F18–F21) now carry the same two sections
  as the other 33 — the folded *Precise rules* and an *FAQ* — and the
  Chinese cards use one set of section names throughout. The four
  Chinese articles whose English original defines its abbreviations
  (`column-mapping`, `pipeline-architecture`, `testing-coverage`,
  `validation-methodology`) gained the matching 术语 section; the two
  language versions now have the same section list everywhere.
- The `F` numbers now follow the two sections: `F01`–`F21` are the
  pipeline-cleaning figures and `F22`–`F37` the research-ready ones.
  Before, the five figures added last (out-of-order nights, the Step 6.5
  clock-time rule, the before/after view) carried `F33`–`F37` while
  sitting in the pipeline-cleaning section, so the figure index jumped
  from §5 back to §4 at `F33`. File names, in-figure titles, card
  headings, anchors and every cross-reference moved together; what used
  to be `F17`–`F32` is now `F22`–`F37`. Figure PNGs already on disk keep
  their old names and titles until the next run rewrites them.

## sleepcleanr 1.9.0

### Added

- [`classify_reversals()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/classify_reversals.md)
  and
  [`reversal_summary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/reversal_summary.md)
  describe nights whose self-reported times violate bed \<= sleep onset
  \<= awakening \<= get-up. Each reversed night is classed by the
  smallest edit that restores the order while keeping the night
  plausible (two fields exchanged, one field 12 hours away, two fields
  moved together); nights no edit explains are classed by what is
  visibly wrong (an impossible get-up value, an awakening before
  bedtime, a rounding-sized gap). `detail` names the field,
  e.g. `swap:bed-sleep` or `pm12h:sleep-12h`. Nothing is changed by
  these functions; they read the pre-correction columns a run already
  keeps.
- Figure F17 (`pipeline_cleaning/F17.png`) draws these classes: one row
  per mechanism, empty rows included, with the number of nights and the
  share of all out-of-order nights.
- Figures F18 and F19 (`pipeline_cleaning/`) show what the Step 6.5
  clock-time rule did: F18 counts the reinterpreted SOL / WASO entries
  by outcome (kept as minutes, recomputed, set to missing, left for
  review); F19 plots each SOL entry typed like a clock time against the
  person’s own bedtime and sleep onset. Both read
  `output/duration_clock_rule_log.csv` and are skipped when the rule saw
  no entry. There are now 35 figures (19 pipeline-cleaning, 16
  research-ready).

### Changed

- `data.timezone` (default `"America/Los_Angeles"`) now sets the IANA
  zone the diary wall-clock times are parsed in; the zone used to be
  hard-coded, so a study collected elsewhere had its times read as
  Pacific. `process_timestamp()` and
  [`step_process_timestamps()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_process_timestamps.md)
  also take a `tz` argument.
- The minimum R version is now 4.4. R 4.2 writes midnight times as
  “00:00:00” where 4.3 and later write the date only (6 golden-table
  tests failed there), and on R 4.3.3 a diary time inside a
  spring-forward gap is moved an hour earlier instead of being kept at
  the first instant that exists (2 tests failed there). Both pass on R
  4.4.

### Fixed

- The sleep/awake order swap in Step 4 no longer acts on an awake time
  of exactly 00:00. Some participants type 0 (“none”) in that field, and
  the swap turned such a night into a sleep time of 00:00 that nobody
  wrote. The row is now left for the temporal-order check and human
  review. In the study data this changes one row.
- [`sync_human_review_status()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/sync_human_review_status.md)
  runs again. It called its own trace check with no argument
  (`argument "row" is missing, with no default`), so every call raised
  an error before writing anything; the check now uses the
  `has_human_trace` column the same
  [`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html)
  already computes. It also stops restamping `resolved_at` /
  `resolved_by` over values a person already recorded: blanks are
  filled, its own `pending` placeholder is still refreshed, and an ISO
  date column is no longer mixed with character values on write-back.
- A bed, sleep, awake or get-up time inside the spring-forward gap
  (02:00-02:59 on the US switch day) is kept instead of becoming
  missing. Such a wall time names no instant, so the parser returned
  `NA` and the night was counted as “not reported” even though the
  person had entered a time; it now maps to the first instant that
  exists (03:30), the RFC 5545 rule.
- Figure F08 no longer depends on a repository-relative path. It looks
  for `detection_outcomes_v4_current.csv` in the installed package
  (`inst/extdata/`) first, then in `validation/synthetic/results/`; when
  neither exists the skip reason names both locations, so “FIGURES NOT
  GENERATED” says what was searched instead of repeating the path that
  is already known to be missing.

## sleepcleanr 1.8.0

### Changed

- SOL and WASO text that the interval parser had to reinterpret (the
  MM:SS rule and the `dd:00` rule) is now checked for being a clock time
  typed into a duration field, at Step 6.5, before the sleep metrics are
  computed. Only rows the parser already reinterpreted are looked at,
  and rows a person corrected are never touched. A SOL typed as the time
  the participant fell asleep (within 5 minutes of the recorded sleep
  onset and 0 to 60 minutes after the recorded bedtime, on a 12-hour
  dial) is recomputed as that time minus the bedtime; a SOL typed as the
  bedtime and a WASO that looks like a clock time are set to missing;
  text ending in `:00` (for example `5:00`) stays as minutes; everything
  else is left as parsed and still flagged. Each decision is written to
  `output/duration_clock_rule_log.csv` and noted in the
  `*_correctionsmade` column. The thresholds are
  `duration_clock_rule.tolerance_min`, `window_min` and `near_min`;
  `duration_clock_rule.enabled = FALSE` turns the rule off.
- The new rule’s settings are listed with the other rules at the start
  of every run (and in `output/effective_rules.csv`):
  `duration_clock_rule.enabled`, `tolerance_min`, `window_min` and
  `near_min`, with their defaults in the default config and in
  `THRESHOLDS.md`.
- The interval parser keeps the SOL / WASO text exactly as entered,
  before any format repair, in `*_input_orig` (full archive only;
  Dataset A is unchanged).

## sleepcleanr 1.7.3

### Fixed

- The last two `size` deprecations in the figure script are gone: the
  gap-distribution reference lines (`geom_vline`) and the flag
  co-occurrence heatmap tiles (`geom_tile`) now use `linewidth`.
- The data-tag and include-manual “ask” tests no longer depend on how
  the session is run. Both ask sites read interactivity through a thin
  `.is_interactive()` probe that the tests pin to FALSE, so an
  interactive `devtools::test()` sees the same results as CI.

## sleepcleanr 1.7.2

### Fixed

- An algorithmic-only run (`include_manual_corrections = FALSE`) no
  longer stops at Step 10 when an audit ledger with
  `corrected_manual`/`set_na` rows is configured or on disk. A blank
  manual path now means the run deliberately used no human-review file,
  so the audit layer is inactive for that run (`audit_disposition` is
  `"none"`) and the build continues. The consistency guard still stops
  any run that named a manual file whose records cannot corroborate the
  ledger’s movement rows.

### Changed

- A full pipeline run no longer emits the fourteen cosmetic warnings:
  line geoms use `linewidth` (ggplot2 3.4 spelling), the label border
  follows suit, and the four geom families that plot duration data
  declare `na.rm = TRUE` – the dropped rows are the skipped_na
  population, which is structural, and `save_png()` also muffles exactly
  that notice on the save path. Real warnings still surface.

## sleepcleanr 1.7.1

### Changed

- All 32 figure files use one continuous scheme, `F01`-`F37` (was a mix
  of `01`-`12`, `13B`-`13D`, `A1`, `P26`, `R25`-`R27` with gaps). Files
  keep their folder (`pipeline_cleaning/`, `research_ready/`); in-figure
  titles, the expected-figures list, the figure index, README and the
  articles use the same numbers. Old aliases are gone – update any
  external references.
- Dataset A carries the self-reported SOL/WASO raw text
  (`sol_selfreport_raw`, `waso_selfreport_raw`) and a recode flag
  (`sol_selfreport_ambiguous`, `waso_selfreport_ambiguous`) for entries
  the interval parser reinterpreted under the MM:SS rule (a
  clock-looking “12:05” read as 12 min 5 s). 35 -\> 39 columns; see
  SCHEMA.md. Flagged rows are marked, not re-queued for review.
- Figure 1’s class list now includes “Reasonable unusual (accepted)”
  (the 1.6.0 reclassification was missing from the diagram, so the
  counts did not sum to the total), and the error-class wording no
  longer claims every reviewed error was fixed.
- The silent-error audit ledger path is now configurable: set
  `data.files.audit_dispositions` in the YAML config (empty by default,
  so the ledger stays inactive and Dataset B’s `audit_disposition` stays
  “none”).
  [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  passes it, and the manual metric-duration path it actually used, to
  [`finalize_columns()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/finalize_columns.md)
  (new arguments `audit_ledger` and `manual_metric_duration`).
  Precedence: argument, then YAML, then the `sleepcleanr.audit_ledger` /
  `sleepcleanr.audit_manual_corrections` options, then the
  working-directory default.
- A ledger named in the config that does not exist now stops the run
  instead of silently writing “none”. With no ledger named, behaviour is
  unchanged.
- The ledger/manual-corrections consistency check now uses the manual
  file the run used. An algorithmic-only run (manual paths blanked) with
  a ledger that declares `corrected_manual` / `set_na` rows therefore
  stops, since no manual correction was applied. No values move; the
  delivered column dictionary is unchanged.

## sleepcleanr 1.6.2

### Fixed

- Figure 4’s subtitle printed only the first of two correlations it
  computed (sprintf had one placeholder for two arguments); it now shows
  both, labelled “r = X (all records) / Y (clean only)”.
- Figure 5 (flag co-occurrence heatmap) never drew: its column list was
  built from a character label (flag_severity) and an all-NA column
  instead of the binary flag columns, so every row was dropped as
  incomplete. It now uses the four binary quality flags and renders.
- `manually_corrected` is read defensively when computing
  `has_correction`, removing the “Unknown or uninitialised column”
  warning on inputs that lack the column.
- A manual error-correction row whose `correct_value` uses a format the
  parser does not implement (only “Same day …”, “Plus/Minus 12 hours”
  and bare “HH:MM\[:SS\]” are recognized) was silently skipped – on the
  study data this hid an unapplied reviewer swap for months. Such rows
  now print a console note and are listed with their reason in
  `output/manual_corrections_not_applied.csv` (the same ledger the
  sleep-metric-duration applier writes).

### Chore

- Internalised-script copies kept in sync with the R/ versions above
  (parity gates green).

## sleepcleanr 1.6.1

### Fixed

- Figure text is ASCII-only. PNG devices on non-UTF-8 locales (CRAN’s
  Windows check machines) hard-fail on characters they cannot encode;
  every figure title/label/caption/annotate with `<=`, `->` or dashes
  broke the run there. Console markers (check/cross/warning signs,
  `----` rules) are unchanged, and the ten font-substitution warnings
  disappear with the substitutions.
- `effective_rules.csv` no longer certifies two config keys nothing
  reads: `timestamp.midnight_threshold_hour` and
  `timestamp.interval.mmss_threshold_minutes` are removed from the
  registry, the default config, THRESHOLDS.md and the README table. The
  operative values (15:00 evening rollover, 240-minute m:ss gate) are
  hardcoded and now documented as such.
- The rules report no longer claims success it did not have: a failed
  `effective_rules()` computation or CSV write prints a WARNING, and
  “Saved to …” is only printed when the write succeeded.
- An invalid `classification.step5.*` value stops the run at start-up,
  before any data is read or output written (was: at Step 5, after Steps
  1-4).

### Chore

- `renv.lock` records `readxl` and `jsonlite` (with
  `cellranger`/`rematch`), which
  [`clean_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/clean_sleep_diary.md)
  imports; restore-from-lock environments were missing them.
- `LICENSE` is the two-line CRAN stub; the full MIT text moves to
  `LICENSE.md`. `CITATION.cff` gains the archived 1.6.0 DOI. Vignette
  links to the Thresholds page are absolute (the relative link broke
  inside the CRAN tarball).
- New CI job: `R CMD check --as-cran` (offline incoming-feasibility
  mode). \# sleepcleanr 1.7.0

### Added

- `review_status.csv` (project root): one status table for both Step 5
  worksheets and for every record that became an error after the
  corrections. Each row has one `review_state`, `needs_review`,
  `not_incorporated` or `incorporated`, and a `review_state_reason`
  naming the rule that put it there. Rows are ordered needs_review
  first, in a locale-independent order, so the same input gives the same
  file byte for byte.

- User-defined review rules in a new `review:` config block (defaults in
  `inst/config_default.yaml` are the previous behaviour):
  `done_when.max_needs_review` (default `0`), `step8_flags_need_review`
  (default `false`), `fail_if_not_done` (default `false`) and the
  suggestion rules `suggestions` / `suggestion_default`.

- [`review_verdict()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/review_verdict.md):
  DONE / NOT DONE by `review.done_when`, with the three counts. Every
  run prints it;
  [`pipeline_results()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/pipeline_results.md)
  now also returns `review_status` and `review_verdict`. With
  `review.fail_if_not_done: true` a run that is NOT DONE stops with an
  error after all outputs are written.

- `output/review_runs.csv`: one line per run in one file (content hashes
  of the data, the manual files and the config without file paths; hash
  of `review_status.csv`; counts; verdict). The run prints whether
  inputs and result match the previous line, and warns if the same
  inputs gave a different table.

- [`review_rules()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/review_rules.md)
  and
  [`suggest_review_labels()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/suggest_review_labels.md).

- `validation/reproducibility.R`: builds an error-injected synthetic
  diary twice from a fixed seed, runs the pipeline in new R processes
  and new directories, then again in a directory with old outputs left
  in place, then twice with a fixed manual error-correction file
  applied, and compares every output file.

- Works with the 1.5.3 / 1.6.0 rules: the review status table, the
  verdict and Step 8 use `review.clean_categories` for “passes the
  re-check” (one `review:` block in the config holds both), and
  `effective_rules.csv` lists `review.done_when.max_needs_review`,
  `review.missing_times_ok_after_manual`,
  `review.step8_flags_need_review` and `review.fail_if_not_done`.

- Manual-file instructions the correction engine cannot read (a short
  column name such as `time_bed`, free text in `correct_value`, a
  `solution_humanidentified` with no known phrase) are no longer skipped
  in silence: Step 6 prints each one as a WARNING, and its record is
  `needs_review` in `review_status.csv` with the reason. A full
  date-time (`2022-01-15 06:00:00`) is now a valid `correct_value`.

- `include_manual_corrections = "ask"` asks y / n when the run starts.
  It used to apply the manual files without asking; a non-interactive
  session now stops with an error instead.

### Changed

- `inst/scripts/generate_ai_review_csvs.R` takes its suggested labels
  (`ai_label`, `ai_reason`, new `ai_rule`) from `review.suggestions`
  instead of rules written in the script, and recomputes them every run,
  so a rule change always takes effect. Only the human columns
  (`human_decision`, `corrected_value`, `notes`) are carried over from
  the previous file.
- `[NEW]manual_error_correction_review.csv` keeps its 1.5.2 content for
  this release; `review_status.csv` supersedes it as the table to read.

### Fixed

- A record whose `correction_type` names a swap was marked as manually
  corrected even when no manual instruction changed it.
  `correction_type` is written by the algorithm (Step 4), so this
  recorded an automatic swap as a human correction. Such a record is now
  only reported on the console.
- Step 8 labelled every manually corrected row `CLEAN (Manually Fixed)`,
  even when its corrected times still failed the re-check. Step 8’s own
  checks look at formats and metric values, not at the order of the
  corrected times, so those rows also looked clean there. Now a manually
  corrected row is `CLEAN (Manually Fixed)` only when the Step 8 checks
  and its `data_category` after corrections both pass; with a Step 8
  flag it keeps that flag; otherwise it is the new
  `STILL FAILS (Manually Corrected)`. Example: a plain “sleep-awake
  switch” on a PM sleep time swaps the clock times but not the dates, so
  the row stays out of order and is now reported as still failing.
- The Step 8 flag report and the count table in Figure 6 now count each
  row once, by its final status, so the lines add up to the total.
  Before, a manually fixed row was counted both as `CLEAN` and as
  `CLEAN (Manually Fixed)`.
- `flag_distribution.csv` has a new column
  `data_category_after_corrections`.
- A manually corrected row with a time still missing after the
  corrections (for example a bed time the participant never entered) was
  reported by Step 8 as `STILL FAILS`, although its order cannot be
  checked at all. It is now `NOT CHECKABLE (Manually Corrected)`, and in
  `review_status.csv` it is `needs_review` with the reason “a time is
  missing … cannot be re-checked”. New rule
  `review.missing_times_ok_after_manual` (default `false`): when `true`,
  such a row that is in a manual file counts as `incorporated` (Step 8:
  `CLEAN (Manually Fixed)`).
- A manual correction row whose `solution_humanidentified` says “Undo
  correction” and that also has column/value instructions
  (`column_to_correct` / `correct_value`, `column_to_correct_2` /
  `correct_value_2`, or `column_to_adjust` / `correction_value` in the
  unusual file) now gets both: the raw times are restored, then the
  instructions are applied. Before, the case3 and unusual handlers
  stopped right after the undo and ignored the rest of the row without
  saying so (the solution-text handler already did both). **This can
  change results:** where a manual file repeated an undo row’s
  instruction in a second row for the same day (a workaround for this
  bug), the instruction is now applied twice. Check days that have more
  than one row in a manual file.
- Test data could be tagged `real` and have its figures written under
  `output/` (the real-data area): the tag was guessed from the input
  file name, and any name without synthetic/synth/stub/demo/example
  counted as real (for example the benchmark’s `main.rds` or an injected
  `corrupted.rds`). The tag is no longer guessed. It is `data.tag` in
  the config (`real` / `synth` / `unknown`; an invalid value is an
  error). When it is not set and the run makes figures, an interactive
  session asks once when the run starts (r / s / n), for that run only,
  and a non-interactive run stops with an error that says what to add;
  runs with `skip_visualization = TRUE` do not need it. `RUN_INFO.txt`
  and `output/review_runs.csv` (new columns `data_tag`,
  `data_tag_source`) record the tag and where it came from. **Action
  needed:** a config without `data.tag` that is run non-interactively
  with figures now stops; add `data.tag: real` (or `synth`). The bundled
  synthetic config, `validation/synthetic/run_one.R`, `spec_cache.R`,
  `operating_point_sweep.R`, `run_ppv/config.yaml` and
  `validation/reproducibility.R` state `synth`; the config template
  states `real`. New
  [`resolve_data_tag()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/resolve_data_tag.md).

### Known

- The bundled demo data (`data-raw/generate_synthetic_data.R`) set wake
  time equal to get-up time on every row, so every complete demo row is
  `equal_time_ok`; the demo never produces review rows.
  `validation/reproducibility.R` uses error-injected data instead.
- `output/correction_status*.csv` and the `calculation_timestamp`
  attribute of the `.rds` outputs record wall-clock time, so those files
  differ between runs in exactly those fields;
  `validation/reproducibility.R` compares them without those fields.
  claude/stable-repeatable-ai-review-f08cf9

## sleepcleanr 1.6.0

Delivered data change in this release: Dataset A has 35 columns (one
new, `human_review`, in place of `needs_review` and
`is_reasonable_unusual`), and records a reviewer marked “Reasonable
unusual record” now have `record_status` = `reasonable_unusual`. Update
any analysis or text that used the old columns or counts.

### Changed: the delivered data say whether a person looked

- Records a reviewer marked “Reasonable unusual record” are now marked
  in the data that continue through the pipeline. Before, the mark was
  made on a copy used to build the classified tables and never reached
  the delivered datasets: `is_reasonable_unusual` was empty and the
  records stayed `unusual` in `record_status`. They now have
  `data_category` / `record_status` = `reasonable_unusual`, so the
  counts of `unusual` fall and of `reasonable_unusual` rise by the same
  amount (on the study data: 31 `unusual` -\> 0, 33
  `reasonable_unusual`; two of the 33 were `equal_time`).
- Dataset A has one new column, `human_review` (`waiting`, `corrected`,
  `accepted`, `none`), that replaces `needs_review` and
  `is_reasonable_unusual`: 35 columns instead of 36. `accepted` covers
  both reasonable-unusual records and metric warnings marked
  confirmed-not-error, which A could not show before. It reports what
  the review files say and decides nothing.
- Figure 6 draws the accepted records as their own group, “Reasonable
  Unusual (accepted)”, instead of leaving them out now that they are no
  longer `unusual`.
- The output-files article starts with a quick guide to which file and
  column answers which question.

### Changed

- Second-review rows whose `pid` or `day_num` is not a number (for
  example free text that ended up in those columns) can no longer be
  read as records: they are left out, listed with their file line
  numbers on the console and in `output/second_review_rows_skipped.csv`,
  and the run carries on. Set `second_review.on_invalid_rows: stop` to
  stop the run instead.
- The closing line of the rules block says how many rules were set in
  your config and how many by the call (`include_manual_corrections`),
  instead of counting both as “differ from the defaults”.

## sleepcleanr 1.5.3

### Changed: the user defines the rules, the pipeline applies and reports them

- The rules that decide which records go to human review were written
  into the code in four places (7 h, 24 h, 3 h, 15 h). They are now
  configuration, under `classification.step5` (`error` and `unusual`),
  read from one place and used by Step 5, by the recalculation after
  manual corrections and by the category evaluators. The defaults are
  the old values, so results do not change unless you change them. A
  value that is present but not a single number stops the run with a
  message.
- `review.clean_categories` (default `clean`, `equal_time_ok`,
  `reasonable_unusual`) says which final categories count as “now
  passes” in the review status table. It was fixed in the code.
- Every run now prints `=== Rules in effect for this run ===` and saves
  the same list in `output/effective_rules.csv`, saying for each rule
  whether the value is the default or comes from your config.
- Manual sleep-metric-duration rows that are not applied are listed,
  with the reason for each, in
  `output/manual_corrections_not_applied.csv` (header only when all were
  applied). `manual_corrections.manual_overrides_parser` (default
  `false`, the long-standing behaviour) lets the manual row win over the
  interval parser.
- Removed the `classification.temporal.*` keys from the default config:
  no code ever read them, so changing them had no effect.

### Documentation

- New articles, English and Chinese: Getting started, Output files
  (every file a run writes, where it goes, which step writes it), and
  Troubleshooting (symptom, cause, fix).
- The articles are listed in the order a user needs them: getting
  started, input data and configuration, data-first entry, reading the
  output and the review loop, output files, troubleshooting, then
  architecture, validation and testing.
- Two articles were renamed: “Input Data and Configuration” (was “Column
  Mapping, Config & Data Format”) and “Reading the Output and the Review
  Loop” (was “Interpreting the Pipeline Output”). The file names, and so
  the web addresses, are unchanged. \# sleepcleanr 1.5.2

### Changed

- `[NEW]manual_error_correction_review.csv` is now one complete status
  table, replacing the two-file version of 1.5.1 (worksheet plus
  `output/errors_incorporated_still_open.csv`, which is no longer
  written). It has one row for every record on the Step 5 error list and
  for every record the corrections turned into an error, and no row is
  dropped. Columns: `source`, `status_after_corrections`
  (`not_in_manual_file_still_fails`, `in_manual_file_still_fails`,
  `new_after_corrections`, `not_in_manual_file_now_passes`,
  `in_manual_file_now_passes`), `in_manual_file`,
  `category_before_corrections`, `category_after_corrections`,
  `step8_flags_after_corrections`. Rows are ordered by status so the
  ones that still need a person come first, in the same order every run.
  Step 8 flags are reported in their own column and do not change the
  status.

### Documentation

- The documentation site follows the system day/night setting (light or
  dark) on every page, including the navigation bar and the search box,
  and has a toggle in the navbar (pkgdown `light-switch`).
- `interpreting-output` and `column-mapping` (English and Chinese)
  describe the status table and the five values of
  `status_after_corrections`.

## sleepcleanr 1.5.1

### Changed

- `[NEW]manual_error_correction_review.csv` is rewritten after Step 8.5
  so that it lists only what still needs a person: old rows that are not
  yet in a manual file and still fail the re-check (`review_status` =
  `remaining`), and records that became errors only after the
  corrections (`new_after_correction`). Before, it kept listing every
  record flagged before correction and never got shorter. A first run
  with no manual files gives the same list as before.
- Rows that are already in a manual file but still fail the re-check are
  written to `output/errors_incorporated_still_open.csv` and counted in
  the run summary, so a correction that did not work is not lost.
- The run summary prints, for the error worksheet, how many rows now
  pass, how many are not yet incorporated, how many are incorporated but
  still a problem, and how many new errors appeared.
- A relative `config` path that is not found in `project_dir` is also
  looked for in the directory the call came from.

### Documentation

- `interpreting-output` and `column-mapping` (English and Chinese): the
  working files written to the project root and what each is; the
  contents of `latest_visualization_<tag>_n<rows>/`; the columns of
  `correction_status_final.csv` (`*_first`, `*_last`, `delta_*`) and
  what first and last mean; that `include_manual_corrections` is an
  argument, not a YAML setting, and that its default changed in 1.4.7.

## sleepcleanr 1.5.1 (continued)

### New

- [`cleaning_report()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/cleaning_report.md):
  a short factual description of the last run (entries and participants,
  entries corrected by each rule, reviewer corrections, entries left in
  the review queue, the reference thresholds), meant to be adapted for a
  Methods section. It reads only what the run produced and makes no
  claim about accuracy.

### Validation

- `validation/synthetic/prevalence_grid.R` (new;
  `run_all.R --with-grid`): the benchmark over four error rates (2, 5,
  10, 20%) and four error-type mixes. At least 98.6% of injected errors
  were flagged or corrected to the true value in every one of the 16
  cells and no clean row was flagged or altered; the share corrected
  without a person ranged from 14% to 62% and the rows flagged per 1,000
  from 8 to 151, depending on the
  1009. `inject_errors.R` accepts an optional per-category target in the
        catalog; the committed catalog is unchanged, so the main
        benchmark is unchanged.
- `evaluate_detection.R` failed on a ground-truth file with no
  multi-field rows (its `true_value` column was read as numeric); fixed.

## sleepcleanr 1.5.0

The package no longer writes to the global environment (a breaking
change for code that read `corrected_ema_data` or `review_output` from
it); cleaning logic, thresholds and every computed number are unchanged.
Also new in this release: the realistic-error-rate benchmark,
`validation/run_all.R`, the blind-audit tooling, the Zenodo DOI in the
citation files, and corrected validation text.

### Breaking change: the package no longer writes to the global environment

- [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  used to leave `corrected_ema_data`, `review_output`,
  `checkforerrors_summary`, `pipeline_config`,
  `ema_data_release_timecalc`, `reasonable_unusual_df` (and, through the
  correction step, `equal_time_df`, `error_df`, `unusual_df`,
  `clean_df`) in the user’s global environment. CRAN does not allow a
  package to do that, and it could overwrite a user’s own objects of the
  same names. These objects are now kept in the package and returned by
  the new
  [`pipeline_results()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/pipeline_results.md).
- To keep the old behaviour, pass an environment:
  `run_pipeline(..., export_env = globalenv())` copies the same objects
  there.
- [`run_visualization()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_visualization.md)
  still works after a
  [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  in the same session.
- Cleaning logic, thresholds and every computed number are unchanged: on
  the synthetic demo and on the study data (with and without the manual
  files) the corrected data, the review queue and all output files are
  identical to those of 1.4.9, and the ten synthetic benchmark tables
  regenerate identically.
- Tests: a new test checks that no `R/` file assigns into the global
  environment and that a pipeline run leaves it untouched; the
  legacy-entry leakage test now allows only the objects the legacy
  script itself creates.

### Corrections to earlier notes

- The 1.4.6 note “defaults (3, 12) validated as an operating point”
  overstated the sweep: the 20-point grid is flat (recall 0.9949 to
  0.9957, false alarms 0), so the benchmark shows that results are
  *insensitive* to the swap and flip thresholds over that range. It
  cannot tell them apart and does not show that 3 h and 12 h are
  optimal; they are retained as reference values.
- README: the real-data bullet no longer says “0 automatic fixes” (that
  figure described a report-only audit pass) and now gives the
  corrections the rules and the reviewers actually applied.

### Validation

- `validation/run_all.R` (new): regenerates nine synthetic benchmark
  tables from fixed seeds in a temporary copy and compares them with the
  committed ones (all nine identical with 1.4.9).

- The benchmark size is 5,391 injected rows in 14 categories plus 1,609
  clean controls; the “4,736” in earlier notes described an older
  composition. The headline recall 0.995 (flagged or corrected to the
  true value) and the detection recall 1.0 in
  `correction_level_recall.csv` (any action, including 26 wrong repairs)
  come from the same run and are defined in `validation/README.md`.

- `validation/synthetic/low_prevalence.R` (new): the benchmark at about
  5% injected rows (flagged or corrected 99.4%, no clean row flagged or
  altered, 29.7 rows per 1,000 flagged); `validation/run_all.R` now
  regenerates ten tables, all identical.

- `validation/blind_audit/` (new): protocol and scripts for a blind
  audit of the pipeline on real data (stratified sample, two independent
  annotators, kappa, miss rate with intervals, population estimate);
  tested on synthetic data only.

- `THRESHOLDS.md` says explicitly that the defaults are reference
  values: the threshold sweep is flat, so the benchmark is insensitive
  to them.

### Citation

- The package now has a Zenodo DOI (concept DOI 10.5281/zenodo.23077702)
  in `CITATION.cff`, `inst/CITATION` and the README.

## sleepcleanr 1.4.9

Documentation and validation release. No change to the package code, the
cleaning logic, any threshold or any computed number.

### Documentation

- README: new “Status and data availability” section (English and
  Chinese): the study data are not public; the bundled synthetic
  fixture, the seeded synthetic benchmark and two public datasets are.
  The CRAN claim and two directory badges were removed (the package is
  not on CRAN), and a section on running the tests and reporting
  problems was added.
- `validation/README.md` (new): each headline validation number, the
  table and script it comes from, and whether it needs the (non-public)
  study data.
- The redundant-channel result is now reported as 80 of 81 corrections
  improved (98.8%). The first analysis (August 2026) read 81 of 88 (92%)
  because one rule, `sleep_awake_swap_3h`, had not yet been guarded
  (v1.4.3); the validation vignettes (English and Chinese) keep both
  results and say why they differ.

### Validation

- `validation/redundant_channel_check.R` (new) recomputes that
  comparison from a run’s `output/corrected_ema_data.rds`: counts,
  medians, an exact interval and a paired test, in total, by origin
  (algorithmic or manual) and by correction type.

### Repository

- The pre-commit hook also refuses root-level csv/rds/xlsx files and the
  manual\_/sber\_/real_data_config/fasttrack-style file-name shapes.

## sleepcleanr 1.4.8

Review-loop and figure-clarity release. No change to cleaning logic,
thresholds or any computed number; the real-data run gives the same 85
corrections as 1.4.7.

### Review worksheets show where each row was already handled

- The `[NEW]manual_error_correction_review.csv` and
  `[NEW]manual_unusual_review.csv` worksheets still list every row the
  rules flag, and now carry four extra columns taken from the manual
  files: `in_manual_file`, `review_resolution`, `resolved_at`,
  `resolved_by`. A row that is in no manual file yet has all four empty.
- At the end of a run (after the re-check of the corrected data) the
  console prints, per worksheet: rows not yet in a manual file, pending,
  legacy (no record of who or when), corrected, and
  handled-but-still-flagged. The summary is skipped when manual
  corrections were not applied.
- A manual row written without a `row_id` is matched to its worksheet
  row by participant and day.

### Fixed

- Manual correction files are read the same way in every R session. In a
  non-UTF-8 locale `read.csv(fileEncoding = "UTF-8")` silently dropped
  rows; the files are now read as raw bytes and decoded as UTF-8 (BOM
  stripped), and invalid input stops with an error instead of
  truncating.
- The step ledger (Fig 12 / A1) recorded `NA` for the checkforerrors
  standard at every step; it now shows the flag counts.
- Fig 24 crashed on a leftover continuous x scale; Fig 13 no longer
  clips its top; Fig 2 and R25 subtitles no longer overlap or run off
  the figure.
- Step 11 built the figure index from the wrong folder for tagged runs.
- A1 was listed as “not generated” when it had been.

### Figures explain themselves

- Figures carry their own definitions or standards where a reader needs
  them, and fractional-cup substance values are shown as fractions.
- Every figure missing from a run is listed, with a reason, on the
  contact sheet; Fig 13C (no synthetic benchmark files) and Fig 14
  (pending rows have no computable sleep duration) now say so instead of
  “Reason not recorded” or “UNEXPECTED”.
- An odd number of figures in a tier no longer leaves an unexplained
  empty cell on the contact sheet.

### Documentation

- `interpreting-output` (English and Chinese) restructured:
  plain-language rules, terminology, run and inputs first, collapsible
  FAQ and exact rules.
- The pkgdown Articles menu separates English and Chinese; every article
  links to its counterpart.
- `validation/external/` documents two external-dataset checks (KAIST,
  Manchester) with their adaptation scripts. Both are feasibility
  checks, not accuracy evaluations: neither dataset has known diary
  errors.

## sleepcleanr 1.4.7

Robustness and consent release. Fixes found by external-dataset
validation and controlled re-runs; no changes to cleaning logic or
thresholds.

### New: explicit manual-corrections gate

- [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  gains `include_manual_corrections = FALSE` (new default): an
  algorithmic-only run — no human-review file touches the data, a
  prominent banner says so, and Step 5 still writes the `[NEW]` review
  worksheets for inspection. `TRUE` restores the legacy behaviour;
  `"ask"` prompts interactively (reporting flagged-record counts) and
  degrades to FALSE non-interactively; `y/yes/n/no` accepted. A dataset
  can now only be modified by a human-review file when the caller asked
  for it by name.
- `data.require_manual_corrections` guard fixed: the key was documented
  and configured one YAML level too deep (`data.files.`), so the
  missing-file hard stop had been silently inert since 1.4.5. It now
  lives under `data:` and verified to stop correctly.

### Fixed

- `format(<difftime>, "%H:%M")` raised “invalid ‘trim’ argument” on R
  \>= 4.x for hms/difftime timestamp columns; conversion is now manual
  and version-stable (the pipeline runs on R 4.6.0).
- CSV main inputs crashed at Step 1.5 with the cryptic “unknown input
  format” (the field-misentry preprocessor hard-coded
  [`readRDS()`](https://rdrr.io/r/base/readRDS.html)); CSV is now loaded
  by extension, matching the Step-1 loader.
- All-NA interval columns no longer skip contract-placeholder generation
  (`*_mincalc`, `*_checkforerrors`, `*_correctionsmade`), so datasets
  that legitimately lack a field (no naps, no substance data) pass the
  Step-10 column-dictionary check.
- Corrected-time review sheets now show the pipeline’s actual corrected
  values with real observation dates instead of the 2000-01-01
  placeholder date (de-identified inputs have no dates; the sber export
  supplies them).

### External validation

- End-to-end run on an independent real dataset (Baigutanova et
  al. 2025, *Scientific Data*: 49 healthy adults x 4 weeks, 1,372 diary
  entries, 24-hour clock times, no separate get-up field): 1,094 valid
  (79.7%), mean TST 7.55 h (healthy-adult literature range), zero
  errors, zero automated corrections — consistent with the source
  study’s pre-release AM/PM correction.

## sleepcleanr 1.4.6

Data-first entry, provenance, and figure-hardening release.

### New API: `clean_sleep_diary()`

- One-call entry: `clean_sleep_diary("my.csv")` (also .rds / .xlsx /
  data.frame) with no config file required; column names are inferred
  and every schema inference decision is recorded, never silently
  guessed.
- [`guess_column_mapping()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/guess_column_mapping.md)
  returns per-column records (user_col, internal_col, match_rule,
  confidence, status, candidate_set); ambiguous ties are never silently
  resolved; absent required fields fail loudly.
- `dry_run = TRUE` previews the mapping and writes only
  `dry_run_manifest.json` (never a cleaned dataset); raw input is never
  modified.
- Provenance manifest (JSON): input md5 hash as identity, git commit
  (NULL outside a repo), UTC timestamp, environment (R version,
  platform, package versions), full effective config, per-step ledger,
  output paths.
- [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  gains an optional `data = NULL` argument; default NULL is the
  zero-change backward-compatible path (invariant-tested).

### Validation hardening

- `validation/synthetic/operating_point_sweep.R`: 20-point grid (swap
  1-5 h x flip 8-14 h) with a predefined selection rule; result: flat
  plateau, defaults (3, 12) validated as an operating point.
- `validation/synthetic/benchmark_table.R`: per-category detection-vs-
  correction table with precision / FAR / false-correction columns;
  fixes the control-row miscompute in detection_outcomes_v4_current.csv.
- Citation metadata: CITATION.cff, inst/CITATION, .zenodo.json (DOI
  placeholder).

### Figure robustness

- Review PDF built from saved PNGs (print() of patchwork corrupts on
  non-interactive devices); Fig 13 uses measured table heights so the
  canvas grows instead of tables overflowing; Fig 15 reads Step-6
  classification and degrades to per-type counts on single-date data;
  Fig 11/14/16 report skip reasons (`.mark_skip()`); missing-figure
  report (console + CSV + contact sheet footer); A1 ledger Step column
  width fixed.

## sleepcleanr 1.4.5

CRAN resubmission: fixes the Debian check ERROR by replacing the legacy
`US/Pacific` timezone alias (not recognized by lubridate’s CCTZ on
Debian) with the canonical IANA name `America/Los_Angeles` in the
timestamp parser (`R/timestamp_parse.R` and the legacy
`inst/scripts/process_timestamp_ emadatarelease_cyra.R` copy). Also
drops the stray `inst/doc/.gitkeep` hidden file from the build, adds
`VALIDATION_REPORT.md` to `.Rbuildignore`, and updates the README
codecov (301) and stargazers (404) badge links.

## sleepcleanr 1.4.4

Adds the silent-error audit disposition layer: Dataset B now carries a
per-row `audit_disposition` roll-up column (none/keep/keep_flagged/
corrected_manual/set_na/mixed) sourced from a private field-level ledger
(`audit_dispositions.csv`, gitignored), with hard consistency guards
linking value-changing dispositions to the manual-corrections file. NA
writes in `sleep_metric_duration_corrections` are now honored as
explicit original-value removal (set_na). Field-misentry check now
resolves the SOL column from config (MM:SS-era export compatibility).

## sleepcleanr 1.4.3

Fixes a correction rule flagged by the redundant-channel validation on
real data (Channel B, 2026-08-12/13).

### Fixed

- **`sleep_awake_swap_3h` guard**: the swap now only fires when
  `bed <= awake`. Previously, swapping when the old awake time preceded
  bed put the new sleep time before bed, worsening the (bed→sleep) SOL
  gap; validation measured this as a real negative effect (7/10
  corrected rows moved farther from self-reported SOL). Real-data rerun
  after the guard: 10 → 4 swap rows, all order-valid, 3/4 closer to
  self-report. Guarded rows are left uncorrected and picked up by the
  downstream temporal-order check for human review.

## sleepcleanr 1.4.2

Adds the calibrated synthetic-error-injection benchmark harness to the
tracked repo (`validation/synthetic/`). No cleaning logic changed.

### New

- **Benchmark harness**: `generate_clean_data.R` (structurally-pure and
  population-realistic synthetic data), `error_catalog.yaml`
  (12-category error taxonomy with provenance tags), `inject_errors.R`
  (participant-clustered injector with ground-truth logging),
  `evaluate_fcr.R` / `evaluate_detection.R` (false-alteration and
  per-category detection/recall evaluators).
- **First-pass results**
  (`validation/synthetic/SYNTHETIC_BENCHMARK_RESULTS.md`): 0/10,000
  false alterations on structurally-clean synthetic input;
  population-stratified flag-rate gradient (0.0% healthy_adult to 7.7%
  insomnia_like); per-category detection results across 12
  injected-error types. This harness is what found and verified the two
  bugs fixed in v1.4.1 (field-misentry silent misrepair, missing
  human-review CSVs).
- **README**: Validation section’s benchmark row corrected from
  “planned” to “first pass done”, linking to the results doc.

### Not yet done

Full recall/specificity/PPV-curve treatment with cluster-bootstrap CIs,
multiverse analysis (needs a prerequisite refactor: the 3-hour
adjacent-swap threshold and cross-participant MAD constants are
currently hardcoded, not configurable), leave-one-out ablation, and
downstream sleep-metric sensitivity analysis. See `benchmark-design.md`.

------------------------------------------------------------------------

## sleepcleanr 1.4.1

Bug-fix release. No cleaning logic changed outside the two items below.

### Bug fixes

- **SOL/WASO high-risk duration-reinterpretation flag
  (`checkforerrors_processing.R`, Part A4).** Synthetic benchmark
  testing (n=400/class) found `field_misentry_sol` /
  `field_misentry_waso` (clock-time text typed into a duration field)
  were silently misrepaired 95.8% / 96.0% of the time:
  `process_interval.R`’s `MM:SS` / `dd:00` reinterpretation heuristic
  turns the misentry into a small, plausible-looking number, and the
  downstream `sol_duration_for_review_status` /
  `waso_duration_for_metrics_status` checks
  (`calculate_sleep_time_end.R`) only ever flag values that are too
  *large*, never too *small* – so nothing catches it. New Part A4 block
  flags any row whose `_correctionsmade` note matches the
  `MM:SS`/`dd:00` reinterpretation pattern and routes it to human
  review. Reduces SOL silent misrepair to 3.5% (14/400 – a disclosed
  residual blind spot for “01:XX”-shaped values that leave no
  reinterpretation trace) and WASO to 0% (0/400). Verified 0/10,000 new
  false positives on clean synthetic data and 0/10,000 unrelated-field
  false alterations, both unchanged from pre-patch.

- **`generate_correction_files.R` now actually writes the human-review
  CSVs (Section 13).** The
  [`write.csv()`](https://rdrr.io/r/utils/write.table.html) calls for
  `[NEW]manual_error_correction_review.csv` and
  `[NEW]manual_unusual_review.csv` were commented out, and
  [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  immediately [`rm()`](https://rdrr.io/r/base/rm.html)’d the in-memory
  result afterward – so neither file was ever produced, even though the
  pipeline’s own log unconditionally printed “Files saved: …”. Human
  reviewers had nothing to review. Fixed; verified non-empty/expected
  output on a full real n=280 pipeline run and confirmed no collision
  with the Step 6 input filenames (`manual_error_corrections.csv` /
  `manual_unusual_corrections.csv`).

------------------------------------------------------------------------

## sleepcleanr 1.4.0

Delivery release. **No cleaning logic changed.** Run-to-run figures are
identical to 1.3.9: Clean 1,908 / Unusual 31 / Equal 903 / Corrected 81
/ mean TST 7.71 h / mean SOL 28.8 min.

### New

- **[`finalize_columns()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/finalize_columns.md)
  now runs as Step 10 of
  [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md).**
  Previously it had to be called by hand, so a plain
  [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  produced no Dataset A or B at all. Pass `finalize = FALSE` for the old
  behaviour. It runs after `final_summary()` on purpose: it only selects
  and renames columns, so a failure there leaves the cleaning run and
  every reported number intact.

- **`inst/extdata/column_dictionary.csv`** is the single source of truth
  for the delivered columns – whitelist, rename mapping and data
  dictionary in one table. Adding a column means editing one CSV row.

- **Dataset A (36 columns)** and **Dataset B (15 columns)**. B carries
  `row_id` so `A ⋈ B` on `(pid, day_num, row_id)` cannot multiply rows;
  `pid + day_num` alone is not unique.

- **`record_status`** replaces `data_category` in Dataset A. Six levels,
  not the five originally planned: `reasonable_unusual` records were
  reviewed and accepted by a human, and that is not the same claim as
  `unusual`. An unmapped level stops the build rather than shipping a
  blank.

- **`waso_computed_minutes`** (`getup - final awakening`, converted from
  hours to minutes). Not a substitute for `waso_selfreport_minutes`: on
  real data (n = 1,723 paired) the marginal distributions nearly
  coincide – both median 10 min, both Q3 20 min – but night-level
  correlation is r = 0.013. They are two variables, not two measurements
  of one quantity.

- **`verify_reference_fidelity.R`** – the fidelity check deferred in
  1.3. It pins each of the 8 metric formulas to its stated definition
  and records, per metric, whether it has been compared against the
  2026-05-19 baseline. Four are identical; four deviate, all
  deliberately and all documented. Previously “has anyone actually
  checked this formula?” had no answer anywhere in the repo, which is
  how the sleep-onset deviation survived three months.

- **CI now runs the standalone verification scripts.** `R CMD check`
  executes `tests/testthat/` only and never touched `verify_*.R`, so
  nothing enforced them on push. `verify_reference_fidelity.R` runs with
  `--strict`: a metric with no recorded comparison fails the build.

### Fixes

- **Affect-layer columns are now reserved, not dropped.** `pos_affect`,
  `neg_affect`, `stress_today_pm` and `copestress_today_pm` are declared
  as `status = reserved` in the dictionary. When a corrected dataset
  carries them,
  [`finalize_columns()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/finalize_columns.md)
  passes them through untouched; when it does not (the current real
  data), no placeholder is fabricated. They exist so a future dataset
  with the EMA affect items can be finalised without a breaking change.

- **Export guard.**
  [`finalize_columns()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/finalize_columns.md)
  stops the run if any of the 14 signed minute metrics (`tst_minutes`,
  `sol_computed_minutes`, `sleepperiod_minutes`, `waso_*`, exercise
  minutes, …) is negative in an analysable row (`record_status` neither
  `error` nor `not_reported`). `not_reported` (`skipped_na`) rows are
  whole missing nights; their negative fragments are arithmetic noise
  and are excluded, mirroring analyst filters.

- **Delivery is CI-verified.** `verify_delivery_wiring.R` checks the
  delivered files against the dictionary (exact column contract,
  finalize wiring, live guard) and joins
  `.github/workflows/R-CMD-check.yaml`; it defers gracefully when no
  `output/` exists in a checkout. `verify_reference_fidelity.R` runs in
  `--strict` mode (currently 16/16) and `verify_finalize_columns.R`
  (41/41). Full testthat suite 190 passing.

- **Development branch `v1.3-s3` deleted** (local and remote) and its
  trigger removed from the CI workflow. Phase 2 (analytics) and Phase 3
  (methods paper) are paused; this release is the Phase 1 delivery gate.

- `row_id 8502` – a manual correction fixed the awakening timestamp but
  left the get-up timestamp that the AM/PM normaliser had already
  shifted by 12 h, producing a WASO of -716 minutes. Corrected via the
  existing `column_to_correct_2` mechanism; no code changed.

- `.gitignore` – backups such as
  `manual_error_corrections.csv.bak_20260808` were untracked rather than
  ignored, because the existing rules matched exact filenames and no
  suffixed copy. Those files hold participant identifiers. Now covered
  by `*.bak*` and `manual_*.csv.*`.

### Known limitations

- `correction_type` records only the algorithmic action and is not
  rewritten when a later manual correction overrides it. On the 16 rows
  with `has_correction == "both"` it may name a rule whose effect is no
  longer present. Noted in the dictionary; see open issues S6.

- `calculate_sleep_time_vars_end()` writes
  `output/corrected_ema_data.rds` as a side effect, so calling it from a
  working directory that holds real output overwrites that output. See
  open issues S8.

- The AM/PM normaliser decides *which* timestamp carries the error by
  looking at one pair only, without cross-checking the other two. On the
  three affected records a human overruled it twice, correctly both
  times. Assessed and deliberately not changed: three records, all
  either flagged or already corrected. See open issues S7.

## sleepcleanr 1.3.3

Bug-fix release. No cleaning logic changed other than the guard
described below.

### Bug fixes

- `calculate_sleep_time_end.R` – **sleep efficiency had no denominator
  guard.** `self_diffcalc_sleepefficiency_percent` was computed as a
  bare division of TST by total-try-sleep. A try-sleep duration of zero
  produced `Inf`, which propagated into the contract column
  `sleep_efficiency_pct` (`Inf * 100`), broke plot axes, and
  contaminated any un-guarded
  [`mean()`](https://rdrr.io/r/base/mean.html)/[`summary()`](https://rdrr.io/r/base/summary.html)
  of the column. A zero or missing denominator now yields `NA_real_`:
  the efficiency is unknown, not infinite. Fixed in **both** the
  repository-root and `inst/scripts/` copies.

  This fix had been reported as applied in an earlier session but was
  absent from `main`, which is why the sync test below now exists.

- `flag_standards.R` –
  [`eval_flag_severity()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/eval_flag_severity.md)
  and
  [`eval_duration_extreme()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/eval_duration_extreme.md)
  now guard with [`is.finite()`](https://rdrr.io/r/base/is.finite.html)
  rather than `!is.na()`. `is.na(Inf)` is `FALSE`, so a non-finite
  metric previously passed the guard and reached the threshold
  comparison.
  [`eval_flag_severity()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/eval_flag_severity.md)
  behaviour is unchanged for real data (both paths already scored a
  non-finite metric as un-flagged);
  [`eval_duration_extreme()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/eval_duration_extreme.md)
  now reports an infinite duration as `NA` instead of “Too long
  (\>12h)”, since an infinite duration is a failed computation rather
  than a long sleep.

### Tests

- `test-nonfinite-guards.R` – pins both bugs: missing and infinite
  durations must be reported as unknown, non-finite metrics must not be
  scored, and finite values must still classify correctly.
- `test-script-copies-in-sync.R` – several pipeline scripts exist in
  both the repository root and `inst/scripts/`. This test fails on any
  **new** divergence and asserts the Bug 2 guard is present in both
  copies of `calculate_sleep_time_end.R`.

### Script copies brought back into sync

Five scripts had drifted between the repository root and
`inst/scripts/`: `apply_metric_review_acceptances.R`,
`apply_nap_exercise_corrections.R`, `apply_second_review.R`,
`apply_sleep_metric_duration_corrections.R` and
`checkforerrors_processing.R`. In every case the `inst/scripts/` copy
resolved its file paths through
[`cfg_get()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/cfg_get.md)
while the root copy still hardcoded filenames – a half-finished
configuration migration.

Which copy runs depends on how the pipeline is started:
[`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
sources from `system.file("scripts")`, whereas
`source("00_MAIN_entry.R")` falls back to
[`getwd()`](https://rdrr.io/r/base/getwd.html). Under the default config
the two behaved identically, because each
[`cfg_get()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/cfg_get.md)
default was the same string as the hardcoded filename, so nothing was
visibly broken. The latent trap was that any config overriding
`data.files.*` would be honoured by one copy and silently ignored by the
other – the affected run would read the default filename without raising
an error.

Resolved by making the config-aware `inst/scripts/` copies canonical and
copying them over the root copies. No behaviour change under
`config_default.yaml`. All 20 shared scripts are now byte-identical and
`KNOWN_DIVERGENT` in the sync test is empty.

## sleepcleanr 1.3.0 (in development)

Phase 1 of the v2.0 roadmap: the trustworthy-cleaning foundation. This
release adds an interface contract without changing any cleaning result.

### New: the `sleep_diary` S3 class

- [`new_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/new_sleep_diary.md),
  [`as_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/as_sleep_diary.md),
  [`is_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/is_sleep_diary.md),
  [`validate_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_sleep_diary.md)
  – a container carrying the working data plus the provenance of every
  step that touched it.
- [`print()`](https://rdrr.io/r/base/print.html),
  [`summary()`](https://rdrr.io/r/base/summary.html),
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html),
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) and
  [`dim()`](https://rdrr.io/r/base/dim.html) methods.
  [`summary()`](https://rdrr.io/r/base/summary.html) returns one row per
  step (rows in/out, columns added, elapsed milliseconds) and joins the
  [`log_step()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/log_step.md)
  flag ledger when it is populated.

### New: step adapters and the cleaning chain

- [`step_process_timestamps()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_process_timestamps.md),
  [`step_process_intervals()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_process_intervals.md),
  [`step_normalize_sequence()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_normalize_sequence.md),
  [`step_apply_corrections()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_apply_corrections.md),
  [`step_apply_duration_corrections()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_apply_duration_corrections.md),
  [`step_compute_metrics()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_compute_metrics.md)
  wrap the existing `inst/scripts/` implementations.
- [`run_cleaning_chain()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_cleaning_chain.md)
  composes those six steps end to end and returns a `sleep_diary`.
- [`assert_contract_columns()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/assert_contract_columns.md)
  makes the Step 7 output contract (`sleep_efficiency_pct`, `sol_h`,
  `waso_h`, `sleep_duration_h`) an assertion rather than an assumption.

### Snapshot verification (new in this release)

- `verify_v1_3_s3.R` – zero-dependency S3 layer structural test (39
  assertions, base R only).
- `verify_v1_3_snapshot.R` – end-to-end identity check: runs both the
  old pipeline (steps 2-7) and the S3 chain on the bundled synthetic
  dataset, then compares all 95 output columns. **Result: bit-identical
  on all 280 rows × 95 columns.** S3 chain is 2.6× faster (0.45 s vs
  1.16 s) because it avoids the repeated
  [`source()`](https://rdrr.io/r/base/source.html) overhead.

### Bug fixes (discovered during snapshot verification)

- `error_unusual_sleep_time_corrections.R`: replaced four `1:nrow(df)`
  patterns with `seq_len(nrow(df))`. In base R, `1:0` evaluates to
  `c(1, 0)` (a 2-element vector!), causing an iteration on empty data
  frames that previously crashed with
  `missing value where TRUE/FALSE needed`. This bug had been masked
  because the old pipeline never received a fully empty corrections data
  frame in production (stub files provided at least a header row).
- `check_swap_corrections()`: added early-return guard when
  `corrections_df` is empty or lacks the `correction_type` column.

### Compatibility

- **No cleaning logic changed.** The adapters call the v1.2.0 scripts
  unmodified; they only box and unbox the data frame and record timing
  and column diffs.
  [`log_step()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/log_step.md)
  is still called with the same arguments in the same order, so the flag
  ledger and Figure 12 are unaffected.
- [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
  is unchanged in this release. It will be switched onto the chain once
  snapshot tests pin each step’s output.
- Steps that write files or publish into the global environment – data
  loading, the field-misentry check, review-file generation,
  second-review consensus, auto-detection, the cross-participant check
  and visualisation – are intentionally outside the chain for now.

### Tests

- `test-sleep-diary.R` adds 11 tests covering construction, validation,
  coercion, the generic methods, the Step 7 contract assertion, and step
  provenance recording. All use synthetic data, so they run on CI with
  no dataset and no Suggests package present.

------------------------------------------------------------------------

## sleepcleanr 1.2.0

- Per-step flag ledger
  ([`log_step()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/log_step.md),
  `flag_standards.R`) with `output/step_flag_ledger.csv`.
- Figure 12 rebuilt as a three-panel step-by-flag table.
- `flag_severity` moved out of the visualisation layer into Step 7,
  which now emits the four public contract columns.
- `main_csv` made optional; data integrity audit added.
- `R CMD check`: 0 errors, 0 warnings, 3 acceptable notes. GitHub
  Actions green.

## sleepcleanr 1.4.4

Adds the silent-error audit disposition layer: Dataset B now carries a
per-row `audit_disposition` roll-up column (none/keep/keep_flagged/
corrected_manual/set_na/mixed) sourced from a private field-level ledger
(`audit_dispositions.csv`, gitignored), with hard consistency guards
linking value-changing dispositions to the manual-corrections file. NA
writes in `sleep_metric_duration_corrections` are now honored as
explicit original-value removal (set_na). Field-misentry check now
resolves the SOL column from config (MM:SS-era export compatibility).
