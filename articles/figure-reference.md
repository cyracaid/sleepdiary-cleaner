# Figure Reference (F01-F37)

[中文版
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/figure-reference-zh.md)
· [← Reading the
Output](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.md)

How to read the two output CSVs and run the review loop is on **[Reading
the Output and the Review
Loop](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.md)**.
This page is the figure half: what each of the 37 figures shows, how to
tell a healthy run from a broken one, and which figures to put in a
paper.

Contents

- [1. How to Read the Figures](#fr-1)
- [2. What is in the output folder](#fr-2)
- [3. Figure Index](#fr-3)
  - [3.1 How figures are named](#fr-3-1)
  - [3.2 Choosing figures for the paper](#fr-3-2)
- [4. Pipeline-cleaning figure cards (`pipeline_cleaning/`)](#fr-4)
  - [F01 · Pipeline Record Flow](#f01-pipeline-record-flow)
  - [F02 · Sleep Duration
    Post-Correction](#f02-sleep-duration-post-correction)
  - [F03 · Flag Composition Stacked](#f03-flag-composition-stacked)
  - [F04 · Extreme Sleep Durations](#f04-extreme-sleep-durations)
  - [F05 · Flag Co-occurrence Heatmap](#f05-flag-co-occurrence-heatmap)
  - [F06 · Error Category
    Distribution](#f06-error-category-distribution)
  - [F07 · Adjacent Timestamp Gaps](#f07-adjacent-timestamp-gaps)
  - [F08 · Detection Outcomes Heatmap](#f08-detection-outcomes-heatmap)
  - [F09 · Threshold vs Measurement
    Noise](#f09-threshold-vs-measurement-noise)
  - [F10 · Sleep Duration
    Pre-Correction](#f10-sleep-duration-pre-correction)
  - [F11 · Error Timeline](#f11-error-timeline)
  - [F12 · Common Error Patterns](#f12-common-error-patterns)
  - [F13 · Top Participants by Flag
    Rate](#f13-top-participants-by-flag-rate)
  - [F14 · Auto-Detected Dashboard](#f14-auto-detected-dashboard)
  - [F15 · Step Flag Ledger](#f15-step-flag-ledger)
  - [F16 · Participants Worth a Second
    Look](#f16-participants-worth-a-second-look)
  - [F17 · Out-of-Order Nights, by
    Mechanism](#f17-out-of-order-nights-by-mechanism)
  - [F18 · Clock-Time Rule Outcomes (SOL /
    WASO)](#f18-clock-time-rule-outcomes)
  - [F19 · SOL Clock-Like Entries vs Own
    Times](#f19-sol-clock-like-entries-vs-own-times)
  - [F20 · Reversal Forms in a Synthetic
    Test](#f20-reversal-forms-synthetic-test)
  - [F21 · Out-of-Order Nights, Before and
    After](#f21-out-of-order-before-after)
- [5. Research-ready figure cards (`research_ready/`)](#fr-5)
  - [F22 · Correction Impact](#f22-correction-impact)
  - [F23 · Distribution of Sleep
    Variables](#f23-distribution-of-sleep-variables)
  - [F24 · TST Distribution](#f24-tst-distribution)
  - [F25 · Sleep Duration vs Time in
    Bed](#f25-sleep-duration-vs-time-in-bed)
  - [F26 · SOL vs Sleep Duration](#f26-sol-vs-sleep-duration)
  - [F27 · Variability of Sleep
    Variables](#f27-variability-of-sleep-variables)
  - [F28 · Bedtime vs Get-up
    Distribution](#f28-bedtime-vs-get-up-distribution)
  - [F29 · SOL Perception Bias](#f29-sol-perception-bias)
  - [F30 · WASO Perception Bias](#f30-waso-perception-bias)
  - [F31 · Substance Use Availability](#f31-substance-use-availability)
  - [F32 · Substance Use Value
    Distribution](#f32-substance-use-value-distribution)
  - [F33 · Caffeine Consumption](#f33-caffeine-consumption)
  - [F34 · Alcohol Consumption](#f34-alcohol-consumption)
  - [F35 · Sleep Regularity — Weekday vs
    Weekend](#f35-sleep-regularity--weekday-vs-weekend)
  - [F36 · Sleep Composition — TIB
    Breakdown](#f36-sleep-composition--tib-breakdown)
  - [F37 · Sleep Metrics Correlation
    Matrix](#f37-sleep-metrics-correlation-matrix)

## 1. How to Read the Figures

Figures are saved to `latest_visualization_<tag>_n<rows>/` (overwritten
each run — no history). A `figure_index.png` contact sheet shows all
figures at a glance; if any figure could not be generated, a red
“FIGURE(S) NOT GENERATED THIS RUN” block at the very **top** of the
sheet lists each one with its reason. Stable verification artifacts
(snapshots, Bland-Altman plots, threshold validation) live separately in
`output/verification/<tag>/`.

**New to these figures?** Start with the `figure_index.png` contact
sheet for an overview, then work through the five “must-check” figures
below in order — together they are a sleep-quality QC pass in miniature.
Every number below (`F01`-`F37`) is the same number as the file name,
the in-figure title and the card in §4 or §5. The folder split
(`pipeline_cleaning/` = QC/audit figures, `research_ready/` = built for
a paper) only matters once you are deciding what to put in a manuscript
— for just checking your data, ignore it and go by number.

**Figure numbering, two systems.** `F01`-`F37` is the pipeline’s own
numbering: file name, in-figure title, card heading and every
cross-reference in this documentation. The *paper* numbering is separate
and exists only for a manuscript: Methods Figure 1-2, Results Figure
3-13, Supplement Figure S1-S24. The “Paper figure” column in the index
(§3) maps one onto the other, and each card’s caption uses the paper
number so it can be pasted into a manuscript unchanged.

**Publication figures (Methods):**

| Figure | File | What it shows |
|----|----|----|
| **Figure 1 — Pipeline flow** | `pipeline_cleaning/F01.png` | Vertical flow: raw → parsed → algorithmic corrections → manual corrections → final valid, with the count and % at each stage |
| **Figure 2 — Correction impact** | `research_ready/F22.png` | Delta lollipops (corrected records only, TST and SOL) + identity scatter + before/after summary table |

**Five must-check figures:**

| Step | Figure | Should look like | If not? |
|:--:|----|----|----|
| 1 | **F01** Pipeline Record Flow (§4) | Flow narrows gently; Clean dominates; Error + Unusual small (\< 5%) | Spike at 0 or huge Error/Unusual share → parsing/AM-PM failure upstream |
| 2 | **F15** Step Flag Ledger (§4) | A table: the Corrected column changes only at Step 6 and Step 6.5 (the correction steps); every column stays flat after the step that first fills it | A change after Step 6.5 = instability |
| 3 | **F14** Auto-Detected Dashboard (§4) | Total records and manually corrected match `n_total` and `n_corrected` in `correction_status_final.csv` (the flagged number is the open queue and has no column there) | Mismatch = misalignment |
| 4 | **F23** Distribution of Sleep Variables (§5) | TST peaks 6–8 h, SOL right-skewed, WASO \< 60, SE \> 85% | SOL flat/bimodal = AM/PM confusion |
| 5 | **F06** Error Category Distribution (§4) | One or two categories (usually Metric Threshold or a Temporal one) hold most of the flagged records; the subtitle total is a small share of all records | Tall Timestamp Format or Interval Format bars = times entered in non-standard ways; check the parsing rules |

## 2. What is in the output folder

The folder name is `latest_visualization_` + the dataset **tag**
(`real`, `synth`, …) + `_n` + the **number of input records** (for
example `latest_visualization_real_n13990` is a run on real data with
13,990 records). It is rebuilt from scratch on every visualization run —
it is “latest”, not “history”. Copy anything you want to keep before
rerunning. If the tag is `real` it holds figures derived from
participant data: it is gitignored, do not commit or share it.

| Item | What it is | When to open it |
|----|----|----|
| `pipeline_cleaning/` | 21 diagnostic figures: what the pipeline found and changed (cards in §4) | Checking that cleaning behaved; the audit trail for a supplement |
| `research_ready/` | 16 publication-oriented figures: sleep metrics, perception bias, substance use (cards in §5) | Choosing figures for Results |
| `figure_index.png` | One contact sheet of all figures. A red block at the top lists the figures that were skipped and why | First look after a run |
| `all_figures_review.pdf` | Every figure, one per page, in generation order, at the same size as the PNGs | Flipping through all figures quickly or sharing with a collaborator on the study team |
| `figures_not_generated.csv` | `file`, `reason`: each figure that was **not** produced and why (for example “fewer than 2 flag columns had complete data”, or a validation file that was not found). Same list as the red block | A missing PNG: look here before suspecting a bug |
| `flag_distribution.csv` | One row per diary entry (`pid`, `day_num`, `row_id`) with its flag counts (`timestamp_flags`, `duration_flags`, `amount_flags`, `review_flags`), `flag_details`, `raw_category` and `final_status`, whether it was `manually_corrected`, and `data_category_after_corrections`. A manually corrected row is `CLEAN (Manually Fixed)` only when its Step 8 checks and its `data_category` both pass; with a Step 8 flag it keeps that flag, and with a failing `data_category` it is `STILL FAILS (Manually Corrected)` | The table behind the flag figures (F03, F06, F13, F14); filter it to find the entries behind a bar |
| `classification_summary.csv` | Counts per final classification (clean / error / unusual / …). Written only when the run produced a final classification | Cross-check with `correction_status_final.csv` (§4 of the [reading page](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.md)) |
| `RUN_INFO.txt` | When the run was made, dataset tag, number of records, input file names, package version, where the verification files are | Recording which run a set of figures came from |

**The sibling folder `verification/<tag>_n<rows>/`** (next to this one,
or under `output/` for real data) is **not** wiped when the figures are
rebuilt. It holds the evidence used to check the pipeline, not figures
for the paper:

| Item | What it is |
|----|----|
| `bland_altman_sol.png`, `bland_altman_waso.png` | Bland-Altman plots: agreement between self-reported and computed SOL / WASO |
| `threshold_validation.csv` | Each flagging threshold, the measurement noise (`loa_half_width`), their ratio and an assessment (for example “CONSERVATIVE”, “SAFE”) |
| `snapshot_*.rds` | Saved copies of the data at named points, used for the regression comparison |
| `PROVENANCE.txt` | Why a file is there and when it was produced |

## 3. Figure Index

All 37 figures in F order. The numbers follow the two sections:
`F01`–`F21` are the pipeline-cleaning figures (§4) and `F22`–`F37` the
research-ready ones (§5), so both the number column and the section
column read straight down. “Card” jumps to the full explanation; “File”
is the PNG inside `latest_visualization_<tag>_n<rows>/`.

| \# | Paper figure | Use | File | Code source | Card | Last checked |
|----|:--:|----|----|----|----|----|
| **F01** | Figure 1 | Methods | `pipeline_cleaning/F01.png` | `sleep_visualization.R:958` | [§4 · Pipeline Record Flow](#f01-pipeline-record-flow) | 2026-11-24 |
| **F02** | Figure S1 | Supplement | `pipeline_cleaning/F02.png` | `sleep_visualization.R:1443` | [§4 · Sleep Duration Post-Correction](#f02-sleep-duration-post-correction) | 2026-11-24 |
| **F03** | Figure S2 | Supplement | `pipeline_cleaning/F03.png` | `sleep_visualization.R:1512` | [§4 · Flag Composition Stacked](#f03-flag-composition-stacked) | 2026-11-24 |
| **F04** | Figure S3 | Supplement | `pipeline_cleaning/F04.png` | `sleep_visualization.R:1622` | [§4 · Extreme Sleep Durations](#f04-extreme-sleep-durations) | 2026-11-24 |
| **F05** | Figure S4 | Supplement | `pipeline_cleaning/F05.png` | `sleep_visualization.R:1709` | [§4 · Flag Co-occurrence Heatmap](#f05-flag-co-occurrence-heatmap) | 2026-11-24 |
| **F06** | Figure S5 | Supplement | `pipeline_cleaning/F06.png` | `sleep_visualization.R:1899` | [§4 · Error Category Distribution](#f06-error-category-distribution) | 2026-11-24 |
| **F07** | Figure S6 | Supplement | `pipeline_cleaning/F07.png` | `sleep_visualization.R:1982` | [§4 · Adjacent Timestamp Gaps](#f07-adjacent-timestamp-gaps) | 2026-11-24 |
| **F08** | Figure S7 | Supplement | `pipeline_cleaning/F08.png` | `sleep_visualization.R:2055` | [§4 · Detection Outcomes Heatmap](#f08-detection-outcomes-heatmap) | 2026-11-24 |
| **F09** | Figure S8 | Supplement | `pipeline_cleaning/F09.png` | `sleep_visualization.R:2102` | [§4 · Threshold vs Measurement Noise](#f09-threshold-vs-measurement-noise) | 2026-11-24 |
| **F10** | Figure S9 | Supplement | `pipeline_cleaning/F10.png` | `sleep_visualization.R:2173` | [§4 · Sleep Duration Pre-Correction](#f10-sleep-duration-pre-correction) | 2026-11-24 |
| **F11** | Figure S10 | Supplement | `pipeline_cleaning/F11.png` | `sleep_visualization.R:2259` | [§4 · Error Timeline](#f11-error-timeline) | 2026-11-24 |
| **F12** | Figure S11 | Supplement | `pipeline_cleaning/F12.png` | `sleep_visualization.R:2350` | [§4 · Common Error Patterns](#f12-common-error-patterns) | 2026-11-24 |
| **F13** | Figure S12 | Supplement | `pipeline_cleaning/F13.png` | `sleep_visualization.R:2429` | [§4 · Top Participants by Flag Rate](#f13-top-participants-by-flag-rate) | 2026-11-24 |
| **F14** | Figure S13 | Supplement | `pipeline_cleaning/F14.png` | `sleep_visualization.R:2531` | [§4 · Auto-Detected Dashboard](#f14-auto-detected-dashboard) | 2026-11-24 |
| **F15** | Figure S14 | Supplement | `pipeline_cleaning/F15.png` | `figure12_step_flag_table.R:15` | [§4 · Step Flag Ledger](#f15-step-flag-ledger) | 2026-11-24 |
| **F16** | Figure S15 | Supplement | `pipeline_cleaning/F16.png` | `sleep_visualization.R:2701` | [§4 · Participants Worth a Second Look](#f16-participants-worth-a-second-look) | 2026-11-24 |
| **F17** | Figure S20 | Supplement | `pipeline_cleaning/F17.png` | `sleep_visualization.R:3314` | [§4 · Out-of-Order Nights, by Mechanism](#f17-out-of-order-nights-by-mechanism) | 2026-11-24 |
| **F18** | Figure S21 | Supplement | `pipeline_cleaning/F18.png` | `sleep_visualization.R:3376` | [§4 · Clock-Time Rule Outcomes (SOL / WASO)](#f18-clock-time-rule-outcomes) | 2026-11-24 |
| **F19** | Figure S22 | Supplement | `pipeline_cleaning/F19.png` | `sleep_visualization.R:3409` | [§4 · SOL Clock-Like Entries vs Own Times](#f19-sol-clock-like-entries-vs-own-times) | 2026-11-24 |
| **F20** | Figure S23 | Supplement | `pipeline_cleaning/F20.png` | `sleep_visualization.R:3461` | [§4 · Reversal Forms in a Synthetic Test](#f20-reversal-forms-synthetic-test) | 2026-11-24 |
| **F21** | Figure S24 | Supplement | `pipeline_cleaning/F21.png` | `sleep_visualization.R:3586` | [§4 · Out-of-Order Nights, Before and After](#f21-out-of-order-before-after) | 2026-11-24 |
| **F22** | Figure 2 | Methods | `research_ready/F22.png` | `sleep_visualization.R:1112` | [§5 · Correction Impact](#f22-correction-impact) | 2026-11-24 |
| **F23** | Figure 3 | Results | `research_ready/F23.png` | `sleep_visualization.R:1157` | [§5 · Distribution of Sleep Variables](#f23-distribution-of-sleep-variables) | 2026-11-24 |
| **F24** | Figure 4 | Results | `research_ready/F24.png` | `sleep_visualization.R:1208` | [§5 · TST Distribution](#f24-tst-distribution) | 2026-11-24 |
| **F25** | Figure 5 | Results | `research_ready/F25.png` | `sleep_visualization.R:1263` | [§5 · Sleep Duration vs Time in Bed](#f25-sleep-duration-vs-time-in-bed) | 2026-11-24 |
| **F26** | Figure 6 | Results | `research_ready/F26.png` | `sleep_visualization.R:1315` | [§5 · SOL vs Sleep Duration](#f26-sol-vs-sleep-duration) | 2026-11-24 |
| **F27** | Figure 7 | Results | `research_ready/F27.png` | `sleep_visualization.R:1365` | [§5 · Variability of Sleep Variables](#f27-variability-of-sleep-variables) | 2026-11-24 |
| **F28** | Figure 8 | Results | `research_ready/F28.png` | `sleep_visualization.R:1566` | [§5 · Bedtime vs Get-up Distribution](#f28-bedtime-vs-get-up-distribution) | 2026-11-24 |
| **F29** | Figure 9 | Results | `research_ready/F29.png` | `sleep_visualization.R:2759` | [§5 · SOL Perception Bias](#f29-sol-perception-bias) | 2026-11-24 |
| **F30** | Figure 10 | Results | `research_ready/F30.png` | `sleep_visualization.R:2817` | [§5 · WASO Perception Bias](#f30-waso-perception-bias) | 2026-11-24 |
| **F31** | Figure S16 | Supplement | `research_ready/F31.png` | `sleep_visualization.R:2889` | [§5 · Substance Use Availability](#f31-substance-use-availability) | 2026-11-24 |
| **F32** | Figure S17 | Supplement | `research_ready/F32.png` | `sleep_visualization.R:2992` | [§5 · Substance Use Value Distribution](#f32-substance-use-value-distribution) | 2026-11-24 |
| **F33** | Figure S18 | Supplement | `research_ready/F33.png` | `sleep_visualization.R:3066` | [§5 · Caffeine Consumption](#f33-caffeine-consumption) | 2026-11-24 |
| **F34** | Figure S19 | Supplement | `research_ready/F34.png` | `sleep_visualization.R:3101` | [§5 · Alcohol Consumption](#f34-alcohol-consumption) | 2026-11-24 |
| **F35** | Figure 11 | Results | `research_ready/F35.png` | `sleep_visualization.R:3165` | [§5 · Sleep Regularity — Weekday vs Weekend](#f35-sleep-regularity--weekday-vs-weekend) | 2026-11-24 |
| **F36** | Figure 12 | Results | `research_ready/F36.png` | `sleep_visualization.R:3218` | [§5 · Sleep Composition — TIB Breakdown](#f36-sleep-composition--tib-breakdown) | 2026-11-24 |
| **F37** | Figure 13 | Results | `research_ready/F37.png` | `sleep_visualization.R:3247` | [§5 · Sleep Metrics Correlation Matrix](#f37-sleep-metrics-correlation-matrix) | 2026-11-24 |

F05 (flag co-occurrence) is skipped whenever fewer than two flag columns
have complete data or no pair of flags co-occurs, and the reason is
printed on the red block at the top of `figure_index.png`. F06–F14 are
drawn only when the review queue has records in it. When the queue is
empty (for example because everything was already reviewed), none of the
nine is drawn and the red block gives no reason for them (“Reason not
recorded”); the console summary at the end of the run says the queue was
empty and why. F15 and F16 also show “Reason not recorded” when they are
missing; their console output says why.

### 3.1 How figures are named

- **One continuous scheme: `F01`-`F37`.** Since 1.10.0 the number in the
  file name, the in-figure title, the card heading and this index is the
  same number. There are no gaps and no lettered suffixes: numbers
  retired by the 1.6.0 reclassification were reassigned.
- **Families by folder.** `pipeline_cleaning/` holds F01-F16 (pipeline
  and detection figures, interleaved in build order) and F17-F21 (the
  reversal and clock-time families, added last); `research_ready/` holds
  F22-F37. Within `pipeline_cleaning/`, a detection figure (F06-F14) can
  therefore carry a higher number than a pipeline figure — generation
  order, not importance.
- **Two numbering systems, kept apart.** `F01`-`F37` is the pipeline’s
  own numbering and is the only one used in prose and cross-references.
  The paper numbering (Methods 1-2, Results 3-13, Supplement S1-S24) is
  a default suggestion for a manuscript, mapped in the index above; the
  paper number appears only in each card’s caption.
- **File names are stable.** Renaming touches the code, the figure index
  registry and any script of yours that reads these files, so the F
  numbers above are the only numbering in use. `figure_index.png` labels
  each thumbnail with its file name and a short caption.

### 3.2 Choosing figures for the paper

> **For reference only.** The split below is a starting point, not a
> rule; which figures to use depends on your paper’s story and the
> journal’s limits.

The index’s “Paper figure” column already reflects this default:

- **Methods, main text (2 figures).** F01 (Figure 1) — shows what the
  pipeline IS: stages, counts, the final classification breakdown. F22
  (Figure 2) — shows what cleaning DID: non-destructive, only confirmed
  input errors modified. These two answer the reviewer’s first two
  questions (“what did you do?” and “how invasive was it?”) with no
  clutter.
- **Results, main text (pick 3–5 of the 11).** F24 (Figure 4, TST
  distribution) as the data-quality anchor; F29/F30 (Figures 9-10,
  perception bias) if subjective-versus-computed agreement is part of
  your story; F35 (Figure 11, weekday vs weekend) or F36 (Figure 12, TIB
  composition) if timing regularity or composition matters; F37 (Figure
  13, correlation matrix) if you reference metric interrelationships.
  Resist putting more than five in the main text — the rest reads better
  as supplement.
- **Supplement (everything else).** All `pipeline_cleaning/` figures
  (F02-F16, F17-F21) form the audit trail: put them in a supplement
  titled “Data quality and cleaning audit” and cite the set collectively
  from Methods with one sentence (“see Supplement S1 for the full audit
  trail”). The substance-use figures (F31-F34) belong with whatever
  substance-use analysis the paper reports, or in the supplement if
  none.

A minimal working set if page limits are tight: **F01 + F22 in Methods,
F24 + F29 + F37 in Results, the audit trail as a supplement.** Captions
for every one of these are at the end of its card in §4 or §5.

## 4. Pipeline-cleaning figure cards (`pipeline_cleaning/`)

Every figure is documented as a self-contained card: what each part
means, the exact rules it is built from, what healthy data look like,
what anomalies mean, and a paper-ready caption.

#### F01 · Pipeline Record Flow

**File** `pipeline_cleaning/F01.png` — generated at
`sleep_visualization.R:958`

**Paper use** Methods, Figure 1

**What each part means** Vertical flow of 5 stages, each
self-describing: Raw Load (all diary entries) → Parsed (entries with
timestamps) → Auto-Corrected (AM/PM + order fixes) → Manual-Corrected
(human review fixes) → Final Valid (usable for analysis). Each box =
record count + % of total; two correction stages also show participant
counts.

The key on the right of the figure lists every final record class with
its count and a one-line definition. The full definitions are:

| Class | Meaning |
|----|----|
| Not Reported | Any of bed / sleep / awake / getup time is missing |
| Error (Reviewed) | Order broken (not `bed ≤ sleep ≤ awake ≤ getup`), `sleep = awake`, a gap \> 7 h, or a sleep span \> 24 h — reviewed and fixed |
| Equal Time | `bed == sleep` and/or `awake == getup` (difference \< 0.01 h, about 36 s) with the order intact — a benign diary habit. (`sleep == awake` is an ERROR, not this.) |
| Unusual (Accepted) | Order intact but a gap \> 3 h (bed→sleep or awake→getup) — odd but possible, reviewed and kept as-is |
| Clean | Order intact, no gap \> 3 h |

First match wins, in the order above. A sixth class, Reasonable unusual,
holds unusual patterns a reviewer marked as reasonable; it counts as
valid. The subtitle gives the share of raw records entering analysis and
the number of participants with at least one correction.

**Healthy look** The flow narrows gently from raw to valid. Clean is the
biggest class in the side annotation, and Error + Unusual together stay
under about 5%. The two correction stages show small counts — only
genuinely broken records were fixed; everything else stays as reported.

**Anomaly →** A large Error/Unusual share usually means AM/PM confusion
or a parsing problem upstream, not thousands of truly bad nights.
Near-zero correction counts on data you know contains errors mean the
detector missed rows.

**Precise rules**

- **What is counted.** One row per raw diary entry (13,990 in the real
  run). The five boxes are successive stages: everything loaded, then
  entries that have timestamps, then entries fixed by rules (AM/PM and
  order fixes), then entries fixed by a human, then entries usable for
  analysis. Every percentage is out of the raw total.
- **How the side list is made.** Every final record gets exactly one
  class, checked top to bottom: not reported, error, equal time,
  unusual, clean. The first match wins. The exact rules are in the
  Terminology section, and the figure prints them next to each class.
- **The bottom line** (“x% of raw records enter analysis”) is the share
  of raw entries that have all four timestamps and therefore computed
  sleep metrics.
- **Participants with a correction** counts participants who have at
  least one corrected record, out of all participants.

**FAQ**

Why isn’t Equal Time classified as an error?

A zero sleep latency (or getting up the moment you wake) is a plausible
thing to report. The pipeline keeps `error` for records that are
impossible as written: a broken order, or zero sleep.

What if both pairs are equal (bed = sleep and awake = getup)?

It is still `equal_time_ok`, recorded as `both_equal`.

What does 0.01 h mean for a reviewer?

Two timestamps that differ by less than about 36 seconds count as the
same. The tolerance only absorbs floating-point rounding; it does not
hide real differences.

Why are almost 80% of the records “Not Reported”? Is that a problem?

It means those rows are missing at least one of the four times (for
example, the diary was not completed that day). The pipeline never
guesses a missing time. Whether it is a problem depends on your study
design and expected response rate — compare it with what you expected.

Only 3 records are “Error (Reviewed)”, but F22 shows 77 corrected
records. Which is right?

Both. F01 classifies the FINAL data: errors that were fixed are no
longer errors, so only 3 remain in that class. F22 counts the records
that were changed along the way.

**Paper caption**

> **Figure 1.** Flow diagram tracing all raw diary entries through the
> five pipeline stages (raw load, timestamp parsing, algorithmic
> correction, manual correction, final valid output), with record counts
> and percentages at each stage. The side annotation reports the final
> record classification (clean, unusual accepted, error reviewed,
> equal-time benign, not-reported) and the proportion of participants
> who received at least one correction. TST = total sleep time; SOL =
> sleep onset latency.

#### F02 · Sleep Duration Post-Correction

**File** `pipeline_cleaning/F02.png` — generated at
`sleep_visualization.R:1443`

**Paper use** Supplement, Figure S1

**What each part means** Density curves of final sleep duration by
record class (Clean / Unusual / Reasonable Unusual (accepted) / Manually
Corrected / Error) after Steps 5–6.5. WHAT THIS ANSWERS: did the human
corrections distort the overall sleep-duration distribution? (The
corrected class’s curve should overlap the clean curve.)

**Healthy look** One smooth peak around 6–8 hours, with nothing piled up
at 0 or beyond 12 hours — the shape of normal night sleep. It also shows
the human corrections did not distort the overall distribution.

**Anomaly →** A flat or two-humped curve means 12-hour and 24-hour time
formats survived parsing; a spike at 0 means missing or zero-duration
records slipped through.

**Precise rules**

- **What is drawn.** A smoothed curve of the final `sleep_duration_h`
  (TST in hours) for each record class: Clean, Unusual, Reasonable
  Unusual (accepted), Manually Corrected and Error. Each curve is scaled
  to its own area, so compare shapes, not heights; the subtitle lists
  how many records each curve rests on.
- **Who is included.** Only records with a computed sleep duration, and
  only those five classes. Reasonable Unusual (accepted) is a record a
  reviewer marked “Reasonable unusual record”: it is shown on its own,
  not folded into Unusual. A record that was manually corrected is shown
  as Manually Corrected, whatever its original class.
- **What it is for.** To check that human corrections did not distort
  the overall distribution: compare with F10, which shows the same kind
  of curve before any manual correction.

**FAQ**

Why are there far fewer records here than the “usable for analysis”
count in F01?

This figure draws only the Clean, Unusual, Reasonable Unusual
(accepted), Manually Corrected and Error classes. Equal Time records
(benign) and Not Reported records (no computed duration) are not in it.

Why does the Unusual curve look different from the Clean one?

Unusual records were picked by a rule about odd gaps, so they are not a
random sample. They need not look like the Clean records, and looking
different is not evidence that they are wrong.

The Manually Corrected curve has extra bumps at the very short and very
long ends. Is that a problem?

Manually corrected records were chosen because they were broken, so
extreme durations are over-represented among them. It is worth opening
those records one by one, but the bumps alone do not mean the
corrections are wrong.

**Paper caption**

> **Figure S1.** Density of final total sleep time (TST, hours) after
> all manual corrections were applied. Unimodal distributions centered
> on 6–8 h indicate healthy sleep durations; spikes at zero or \> 12 h
> indicate residual parsing artifacts.

#### F03 · Flag Composition Stacked

**File** `pipeline_cleaning/F03.png` — generated at
`sleep_visualization.R:1512`

**Paper use** Supplement, Figure S2

**What each part means** Stacked histogram: x = sleep duration (h), y =
number of records in that range, fill = `flag_severity` (see
Terminology, above) under a legend titled “Data Quality”. Shows whether
quality problems cluster at extreme durations.

| Fill color | Meaning         |
|------------|-----------------|
| Clean      | 0 metric flags  |
| Minor      | 1 metric flag   |
| Major      | 2+ metric flags |

Not to be confused with `data_category` — a different classification
system (see the Terminology section).

**Healthy look** In every duration bin the green (Clean) part is the
biggest. Orange and red slivers (records with flagged metrics) appear
mainly at the extremes — under about 3 h and over about 12 h — and at 0.
That is expected: extreme durations are exactly what trip the
sleep-efficiency, onset-latency and wake-time thresholds.

**Anomaly →** A wide orange/red band across the middle durations means a
systematic parsing problem, not a handful of extreme records.

**Precise rules**

- **What the colours mean.** The fill is `flag_severity`, not
  `data_category`: Clean (no metric flag), Minor (1 flag), Major (2 or
  more). A flag is one of: sleep efficiency below 70%, sleep onset
  latency above 1 h, wake after sleep onset above 1.5 h (set under
  `classification.flag_severity.*`).
- **What the bars are.** Each bar counts the records whose sleep
  duration falls in that range; the colours split each bar by severity.
- **What is cut off.** The x axis shows 0 to 16 h, and records with a
  duration of 0 or 20 h and above are left out.
- **The box in the corner** prints the default thresholds (SE \< 70%,
  SOL \> 1 h, WASO \> 1.5 h) as fixed text, and the counts of Minor and
  Major records from this run.

**FAQ**

So this is about computed-metric flags, not timestamp errors?

Correct. F06 is about timestamp and format problems; F03 shows how many
metric flags occur at each sleep duration. They are two different
systems (`flag_severity` versus `data_category`).

Why do the coloured slivers sit at the extremes?

Very short or very long sleep is exactly what tends to push sleep
efficiency, onset latency or night waking past their thresholds, so
flags naturally gather there. A flag there is a prompt to look, not a
verdict.

Can I change the thresholds?

Yes, under `classification.flag_severity.*` in the config. The colours
and the Minor / Major counts follow the values you set, but the
threshold lines in the corner box are fixed text and keep showing the
defaults (70%, 1 h, 1.5 h). If you change the thresholds, say so in the
caption.

**Paper caption**

> **Figure S2.** Stacked histogram of final sleep duration (hours), with
> bars colored by flag severity: Clean (no metric flags), Minor (one
> flag), Major (two or more flags from {SE \< 70%, SOL \> 1 h, WASO \>
> 1.5 h}). Shows whether quality problems concentrate at extreme
> durations.

#### F04 · Extreme Sleep Durations

**File** `pipeline_cleaning/F04.png` — generated at
`sleep_visualization.R:1622`

**Paper use** Supplement, Figure S3

**What each part means** Scatter: x = TST (h), y = sleep efficiency (%),
restricted to extreme durations (\< 4 h or \> 10 h).

| Encoding        | Meaning                              |
|-----------------|--------------------------------------|
| Color           | Data quality                         |
| Shape           | Short vs long sleeper                |
| Horizontal line | SE = 85% (poor-efficiency threshold) |

**Healthy look** The extremes are a small scatter of points. Short-sleep
points (triangles) mostly sit at moderate sleep efficiency (roughly
60–95%) and long-sleep points (circles) at high efficiency, so these
look like plausible unusual nights rather than arithmetic artefacts.

**Anomaly →** Many short-sleep points below 85% efficiency could be real
insomnia or a measurement problem — look at those records one by one.
Points sitting exactly at TST = 0 or 24 h point to a parsing failure.

**Precise rules**

- **What is shown.** Only the extremes: records with TST under 4 h
  (triangles, “short”) or over 10 h (circles, “long”). Everything in
  between is left out. Colour is the data-quality class.
- **The dashed line** at sleep efficiency 85% is a reading aid taken
  from the clinical rule of thumb. The pipeline’s own flag uses 70%
  (`poor_efficiency_threshold_pct`), so a point can sit below 85%
  without being flagged.
- **Two sets of cut-offs.** 4 h and 10 h are this figure’s own display
  cut-offs. They are looser than the pipeline’s `duration_extreme`
  limits (under 3 h, over 12 h), which are a separate check.

**FAQ**

Where do 4 h and 10 h come from?

They are display cut-offs chosen to show the tails of the distribution.
They are not the pipeline’s physiological limits (`duration_extreme`:
under 3 h and over 12 h); do not mix the two.

Does a point below the 85% line mean the record is bad?

No. The line is a reference for reading the plot. A low efficiency with
a short duration may be a real poor night, a measurement problem, or a
diary entry that needs checking — the figure cannot tell which.

Why are there so few points?

Only records outside the 4–10 h range are drawn, and most nights fall
inside it. Few points is the expected, healthy picture.

**Paper caption**

> **Figure S3.** Scatter of total sleep time (TST, hours) versus sleep
> efficiency (SE, %) restricted to extreme durations (\< 4 h short, \>
> 10 h long). Point shape encodes short vs long sleep; point color
> encodes record quality. The horizontal line marks the SE = 85%
> poor-efficiency threshold.

#### F05 · Flag Co-occurrence Heatmap

**File** `pipeline_cleaning/F05.png` — generated at
`sleep_visualization.R:1709`

**Paper use** Supplement, Figure S4

**What each part means** Heatmap of how often two quality flags are
raised on the same record, based on the final corrected data. Each axis
lists the same four flags; each cell is the number of records on which
both flags are TRUE, printed in the cell, with the colour running from
pale to red as the count grows (square-root scale, legend “Co-occurrence
Count”).

| Axis label | Flag | Raised when |
|----|----|----|
| `poor_efficiency` | `flag_poor_efficiency` | Sleep efficiency is below `classification.flag_severity.poor_efficiency_threshold_pct` (default 70%) |
| `high_sol` | `flag_high_sol` | Sleep onset latency is above `classification.flag_severity.high_sol_threshold_hours` (default 1 h) |
| `high_waso` | `flag_high_waso` | Wake after sleep onset is above `classification.flag_severity.high_waso_threshold_hours` (default 1.5 h) |
| `sleep_calculation_issue` | `flag_sleep_calculation_issue` | Calculated and self-reported sleep onset latency differ by more than 30 minutes |

**Where the numbers come from** Not every flag rests on the same kind of
value, which matters when you read the figure:

- `high_sol` uses the **calculated** SOL, not the self-reported one: the
  corrected bedtime and corrected sleep-onset time,
  `time_sleep_corrected − time_bed_corrected`, in minutes divided by 60.
- `high_waso` uses the **self-reported** WASO estimate (the minutes the
  participant gave, divided by 60).
- `sleep_calculation_issue` compares the calculated SOL with the
  self-reported SOL; it is the only flag that looks at the gap between
  the two.

**How to read a cell** Find the two flags on the axes and read the
number in the cell. For example, the cell pairing `high_sol` with
`sleep_calculation_issue` counts the records that have a long calculated
SOL *and* disagree with the participant’s own SOL answer. Those are the
first records to look at, because the long SOL may come from a timestamp
problem rather than from slow sleep onset. Each pair appears twice (see
the precise rules), so read either copy.

Two questions come up often; the FAQ below answers them in full: [is
high SOL self-reported or calculated?](#fig11-q-sol) and [what does
`sleep_calculation_issue` mean?](#fig11-q-calc)

**Healthy look** Most cells are pale or absent, and no pair dominates. A
few moderate cells are normal: a long calculated onset latency lowers
sleep efficiency, and a large gap between calculated and reported SOL
goes naturally with a high-SOL flag.

**Anomaly →** One cell far darker than the rest, or most pairs dark
together, means one cause is setting off several flags at once (often a
timestamp problem shared by many records, or thresholds that overlap by
design). Check the records behind the dark cells, starting with
`high_sol` × `sleep_calculation_issue`.

**Precise rules**

- **What is counted.** Only records with a non-missing value in all four
  flag columns are used (`complete.cases`). A cell is the number of
  those records where both flags are TRUE.
- **Symmetric matrix.** The count of A with B equals the count of B with
  A, so every pair is drawn twice (once on each side of the diagonal).
  Read one triangle. The diagonal (a flag with itself) is not drawn.
- **Empty cells.** Pairs whose count is 0 are left out, not drawn as a
  zero cell. A blank cell means “never together”, not “missing”.
- **Colour scale.** Square-root, so that a few large counts do not
  flatten the small ones. Compare colours roughly; read the printed
  number for the exact count.
- **Data source.** The final corrected data (`clean_df`), the same data
  as F03 and F04.
- **Flags not used.** `flag_duration_extreme` and the three-level
  `flag_severity` label (Clean/Minor/Major — the `flag_severity`
  definition) are not part of this figure: neither is a plain TRUE/FALSE
  flag that can be counted in pairs.
- **When it is skipped.** If fewer than two of the four flag columns
  have complete data, or if no pair co-occurs on any record, the figure
  is not drawn and the reason is printed on the red block of
  `figure_index.png`.

**FAQ**

Is a “high SOL” here self-reported or calculated?

**Calculated.** `flag_high_sol` uses
`sol_h = self_diffcalc_sol_minutes / 60`, where
`self_diffcalc_sol_minutes` is the corrected sleep-onset time minus the
corrected bedtime, in minutes. The SOL the participant typed
(`duration_totalmin_sol_estimate_am_mincalc`) is **not** used for this
flag. It enters the figure only through `sleep_calculation_issue`, which
compares the two. By contrast, `flag_high_waso` uses the self-reported
WASO estimate.

Do not confuse it with `SELF_REPORTED_FLAG` from Step 8 (the file
`flagged_records_self_reported.csv`). That is a different flag: it marks
records whose self-reported values look implausible, for example a
self-reported SOL over 120 min (or a very low TST/TIB ratio). It is not
part of this figure.

What does sleep_calculation_issue mean?

`flag_sleep_calculation_issue` is TRUE when the calculated SOL and the
self-reported SOL differ by more than 30 minutes. It looks at SOL only,
not WASO or total sleep time. Despite the name it does **not** mean a
calculation bug; it means the two accounts of how long it took to fall
asleep do not match. Typical causes are a timestamp error, a mistyped
SOL (for instance a clock time entered in the minutes field), or
ordinary perception bias.

Two things to know: if either value is missing the flag is FALSE (not
NA), so “not flagged” does not mean the two agree. And the 30-minute
cutoff is fixed in the code (`sleep_visualization.R`,
`add_quality_flags()`); it is not a config key and does not appear on
the Thresholds page.

Does a dark high_sol cell mean the participants really took a long time
to fall asleep?

Not necessarily. In the validation data the calculated and the
self-reported SOL can differ by up to about 75 minutes (see [Validation
Methodology](https://cyracaid.github.io/sleepdiary-cleaner/articles/validation-methodology.md)),
so a high-SOL flag cannot tell a truly long onset from ordinary
disagreement between the two sources. These flags are descriptive
indicators for human review, not automated error signals.

Why are some pairs missing?

Their count is 0 in this run. Pairs with no co-occurrence are not drawn.

Why does the figure not appear in my output?

Either fewer than two flag columns had complete data, or no pair of
flags occurred together. The reason is printed on the red block at the
top of `figure_index.png`.

**Paper caption**

> **Figure S4.** Co-occurrence of data quality flags in the final
> corrected data. Each cell gives the number of records on which both
> flags are present (poor efficiency: SE \< 70%; high SOL: calculated
> SOL \> 1 h; high WASO: self-reported WASO \> 1.5 h; sleep calculation
> issue: calculated and self-reported SOL differ by more than 30 min).
> Only records with complete values on all four flags are counted; pairs
> that never co-occur are not drawn. Colour is on a square-root scale.
> Flags are descriptive indicators for review, not error
> classifications.

#### F06 · Error Category Distribution

**File** `pipeline_cleaning/F06.png` — generated at
`sleep_visualization.R:1899`

**Paper use** Supplement, Figure S5

**What each part means** Bar chart of the records in the automatic
check’s review queue, one bar per error category, with counts and %
labels. There are up to 11 categories, read from the check’s message
(`auto_error_desc`): SOL Interval Format, WASO Interval Format, five
Temporal ones (Time Order, Sleep Latency, Awake-Getup, Duration \>24h,
Unusual Pattern), Metric Threshold, Timestamp Format, Substance Input,
and Other Issue. These are finer than the six classes of F14.

**Healthy look** One or two categories dominate (usually Metric
Threshold or Temporal), and every category is small in absolute terms —
the review queue is short and concentrated in a few causes.

**Anomaly →** Large Timestamp Format or Interval Format bars mean
participants entered times in non-standard ways in bulk; check the
parsing rules before reviewing records one by one.

**Precise rules**

- **What the bars count.** Records in the review queue of the automatic
  check (Step 8), before any manual correction, grouped by the kind of
  problem. The kind comes from the check’s message, tested in this
  order, first match wins: `[Interval]` with SOL → SOL Interval Format;
  `[Interval]` with WASO → WASO Interval Format; `[Temporal] Error:`
  with `order_error`, `bed_sleep`, `awake_getup` or `24h` → Temporal:
  Time Order, Sleep Latency, Awake-Getup or Duration \>24h;
  `[Temporal] Unusual:` → Temporal: Unusual Pattern; `[Metrics]` →
  Metric Threshold; `[Timestamp]` → Timestamp Format; `[Amount]` →
  Substance Input; anything else → Other Issue.
- **The subtitle** lists the metric rules feeding the Metric Threshold
  group: SOL above 120 min, sleep efficiency below 0 or above 100%,
  TST/TIB ratio below 0.5.
- **The two tables** under the bars explain the categories: the first
  lists the ten named categories with a severity and a plain
  description; the second counts records by their check result (for
  example SELF_REPORTED_FLAG, CLEAN).

**FAQ**

Why is it called “pre-correction”?

It answers “what did the raw data contain that needed attention?” — the
load the pipeline had to absorb. F14 shows what is still flagged
afterwards.

Does a record in a bar mean the record is wrong?

No. It means the automatic check wanted a human to look. Many flagged
records are self-report-versus-computed disagreements that the pipeline
deliberately keeps as data.

Why is one bar so much taller than the others?

Usually one rule (here the metric thresholds) catches many records at
once. A single dominant bar means a single common cause; check that
cause first.

What is “Other Issue”?

It collects flagged records whose check message matches none of the ten
named categories. In practice these are usually records flagged by the
duration-reinterpretation check (message prefix `[DurationReinterp]`):
an SOL or WASO value that might have been typed in the wrong format (for
example minutes:seconds instead of hours:minutes).

**Paper caption**

> **Figure S5.** Bar chart of records in the automatic check’s review
> queue, grouped into up to eleven error categories derived from the
> flag description: SOL and WASO interval format, five temporal
> categories (time order, sleep latency, awake-to-getup, duration over
> 24 h, unusual pattern), metric threshold, timestamp format, substance
> input, and other. Counts are taken before manual correction — they
> show the burden the review had to absorb.

#### F07 · Adjacent Timestamp Gaps

**File** `pipeline_cleaning/F07.png` — generated at
`sleep_visualization.R:1982`

**Paper use** Supplement, Figure S6

**What each part means** Histogram of gap hours between adjacent diary
events (bed→sleep, sleep→awake, awake→getup), **pre-correction raw
times**. Negative gap = the later event’s clock time precedes the
earlier one. Vertical reference line at 0.

**Healthy look** Almost all gaps are positive, which means the events
are in the expected order: bed→sleep and awake→getup gaps mostly under
an hour or two, sleep→awake gaps around a night’s sleep (about 6–10 h).
A small negative tail is normal: a negative gap means the later event
has an earlier clock time, the signature of an order error or a 12-hour
AM/PM slip.

**Anomaly →** A large negative mass means widespread order errors that
the normalizer will flip; two clusters near ±12 h point to a
12-hour-dial AM/PM habit.

**How to read it, in words** A tall red-band count in the Sleep -\>
Awake panel means many raw rows have sleep and awake times that look
swapped or AM/PM-flipped; the normaliser and the review then deal with
them. A count near zero in a panel means the pattern is rare in that
pair of events. The number is about how often the pattern occurred in
the raw entries, not about what is still open (see the FAQ below).

**Precise rules**

- **What a gap is.** For each of three neighbouring pairs — bed to
  sleep, sleep to awake, awake to getup — the gap is the later time
  minus the earlier time, in hours. It is computed on the raw (decoded)
  times, before any correction.
- **A negative gap** means the later event has an earlier clock time
  than the earlier one (for example awake at 01:00 but asleep at 23:00
  in the same row). That is the raw signature of an order error or a
  12-hour AM/PM slip.
- **The red band** marks gaps of −3 to −6 h, the range that defines the
  “AM/PM decode or field-swap candidate” definition used in the
  validation work; the count in the band is printed on it.
- **What the red `n=` label is.** There is one label per panel (Bed -\>
  Sleep, Sleep -\> Awake (TST), Awake -\> Getup). It is the number of
  records in that panel whose raw, pre-correction gap is negative and
  between 3 and 6 hours in size (both ends included). It is counted live
  from the current run’s data, never typed in, so it changes from run to
  run and from dataset to dataset; this is on purpose, so the label
  cannot drift from the real count.
- **Where the band comes from.** The 3 to 6 hour range is a definition
  fixed in the validation work
  (`validation/derive_timegap_candidates.R`): a reversal of that size is
  a typical signature of an AM/PM decode error or swapped fields. It is
  a definition for finding candidates, not a measured error rate.
- **What is outside the band.** Gaps reversed by less than 3 hours
  (small swaps) or by more than 6 hours are not counted in `n=`; other
  rules cover them (the shape notes above say which repair fits which
  pattern).
- **Adding up.** The per-panel numbers add up to the total number of
  candidates, and one record can appear in more than one panel.
- **How to read the shape.** A negative mass of roughly −1 to −3 h
  points to order swaps (repaired by the swap step); two clusters near
  ±12 h point to PM times typed as AM (repaired by the 12-hour flip).
- **Switch and skips.** Drawn only when the review queue has records
  (see §3) and `visualization.gap_analysis.enabled` is true (the
  default). When the switch is false, or the raw time columns are
  missing, the figure is not drawn and the red block says “Reason not
  recorded”; the console line says which.

**FAQ**

Why is this drawn before correction?

Because it shows what the raw entries looked like. After correction the
negative gaps are mostly gone, so the picture would hide the problem the
pipeline solved.

Why are the three panels on different axes?

Each pair has its own typical size: bed→sleep and awake→getup gaps are
usually under an hour or two, while sleep→awake is a whole night (about
6–10 h). Each panel is scaled to its own data.

Does a count in the red band mean that many records are wrong?

No. The number counts *candidates*, selected only by the size of the raw
gap (negative, 3 to 6 hours). Some of them are real long gaps, or
entries that run in the “wrong” direction out of habit; which ones are
errors is decided by the cleaning rules and by review, not by this
label.

It is also a picture of history: how often the pattern occurred in the
raw entries. It does not show what is still unresolved after correction
and review. For that, see the review status tables in [the manual-review
cycle](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.html#s-3)
and the final record classification in [the run
summary](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.html#s-4).

**Paper caption**

> **Figure S6.** Histogram of the time gap (hours) between adjacent
> diary events (bed→sleep, sleep→awake, awake→getup) computed from raw,
> pre-correction timestamps. Negative gaps indicate the later event’s
> clock time precedes the earlier one, the signature of order errors and
> 12 h AM/PM dial habits.

#### F08 · Detection Outcomes Heatmap

**File** `pipeline_cleaning/F08.png` — generated at
`sleep_visualization.R:2055`

**Paper use** Supplement, Figure S7

**What each part means** A heatmap from the synthetic error-injection
benchmark. Each row is an error type that was injected into clean
records on purpose. Each column is what the pipeline did with it:
`CORRECT` (fixed correctly), `FLAGGED_UNRESOLVED` (caught and handed to
a human, not fixed), `MISREPAIRED` (fixed wrongly), `MISSED` (not
detected), `NO_MATCH`. Each cell is the percentage of that error type’s
rows with that outcome. The subtitle gives the number of injected rows
and categories.

**Healthy look** For each row, almost all of the colour sits in
`CORRECT` or `FLAGGED_UNRESOLVED` — the error was either fixed correctly
or caught and sent to a human — and `MISREPAIRED`, `MISSED` and
`NO_MATCH` stay near 0. Some error types are only ever flagged and never
auto-fixed (for example wrong-field entries); that is by design, because
the pipeline flags what it cannot fix safely instead of guessing.

**Anomaly →** Colour in `MISREPAIRED` means the automatic fix was wrong
— worse than leaving the record alone. Colour in `MISSED` means the
error was not detected at all.

**Precise rules**

- **Where the data come from.** The synthetic error-injection benchmark,
  `detection_outcomes_v4_current.csv`: known errors were injected into
  clean data, and the pipeline was run on the result. Because the right
  answer is known, each outcome can be labelled. The table is shipped in
  `inst/extdata/` and read from the installed package first; the
  repository copy
  `validation/synthetic/results/detection_outcomes_v4_current.csv` is
  the fallback.
- **What a cell is.** For an injected error type, `n` is the number of
  injected rows; a cell is `count / n × 100`. Each row therefore adds up
  to about 100%.
- **The five outcomes.** `CORRECT` fixed correctly; `FLAGGED_UNRESOLVED`
  caught and handed to a human without a fix; `MISREPAIRED` fixed
  wrongly; `MISSED` not detected; `NO_MATCH` the injected row could not
  be matched one-to-one to a row in the pipeline output.
- **If the file is missing** from both places, the figure is skipped and
  the reason, with the paths searched, appears at the top of the figure
  index.
- **Switch.** `visualization.detection_outcomes.enabled` (default true;
  the same switch turns off F20). When it is false the figure is not
  drawn and the red block says “Reason not recorded”. Like F06–F14, F08
  is drawn only when the review queue has records (see §3).

**FAQ**

Why does a synthetic-injection figure belong in a QC folder?

It is the evidence that the detection numbers mean something: the
detector is checked against known ground truth, whereas on real data the
“correct” answer is unknowable.

Is FLAGGED_UNRESOLVED a failure?

No. It means the pipeline noticed the problem but did not want to guess
a fix, so it left the decision to a person. For some error types (for
example values typed into the wrong field) that is the intended
behaviour.

Which colour would worry me most?

MISREPAIRED. A wrong automatic fix is worse than leaving the record
alone, because it changes data without anyone noticing. MISSED is the
second: the error stays in the data undetected.

Does this say how many errors my real data have?

No. It is a test on synthetic data with errors put in on purpose. It
tells you how reliable each detector is, not how many errors your own
data contain.

**Paper caption**

> **Figure S7.** Heatmap from the synthetic benchmark in which known
> errors were injected into clean records. Rows are injected error
> types; columns are pipeline outcomes (correctly fixed, flagged for
> review, misrepaired, missed); each cell is the percentage of that
> error type’s rows with that outcome.

#### F09 · Threshold vs Measurement Noise

**File** `pipeline_cleaning/F09.png` — generated at
`sleep_visualization.R:2102`

**Paper use** Supplement, Figure S8

**What each part means** Horizontal bars, one for each cleaning
threshold that can be checked against a self-report (the SOL and WASO
thresholds; thresholds with no self-report counterpart, such as sleep
efficiency, are left out and the subtitle says how many). Bar length =
threshold ÷ measurement noise, where the noise is the half-width of the
95% Bland-Altman limits of agreement between the self-reported value and
the value the pipeline computes from the timestamps. Dashed lines mark
2× (borderline) and 3× (safe).

**Healthy look** Bars at 3× or longer: the threshold is well above the
normal disagreement between self-report and computed values, so a record
flagged by it is unlikely to be flagged by measurement noise alone.
Between 2× and 3× is borderline.

**Anomaly →** A bar shorter than 2× means the threshold sits inside the
typical measurement disagreement: records it flags may be flagged by
noise alone, so treat that flag as a prompt to look, not as evidence of
an error — and consider raising the threshold.

**Precise rules**

- **What each bar is.** A cleaning threshold divided by the measurement
  noise. Only thresholds that can be checked against a self-report are
  drawn (the SOL and WASO thresholds); the subtitle says how many others
  were left out, such as sleep efficiency.
- **What “noise” means.** The self-reported value and the value the
  pipeline computes from the timestamps never agree exactly. Their
  typical disagreement is the half-width of the 95% Bland-Altman limits
  of agreement; that is the noise.
- **How it is graded.** At least 5× conservative, at least 3× safe, at
  least 2× borderline, under 2× inside the noise. The dashed lines are
  at 2× and 3×.
- **Live numbers.** It is computed from this run’s data by
  [`validate_thresholds()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_thresholds.md)
  (`R/bland_altman.R`), not from the synthetic benchmark.
- **Switch and skips.** Drawn only when the review queue has records
  (see §3) and `visualization.threshold_noise.enabled` is true (the
  default). When the switch is false, or no threshold has a noise
  estimate, the figure is not drawn and the red block says “Reason not
  recorded”; the console line says which.

**FAQ**

Why compare thresholds to noise at all?

A threshold smaller than the measurement noise detects nothing real — it
would flag pure noise. This figure shows how far above the noise each
threshold sits.

A bar is under 2×. Must I change the threshold?

Not necessarily. It means records flagged by that threshold may be
flagged by noise alone, so treat those flags as prompts to look rather
than as evidence of error. Raising the threshold is one option; keeping
it and reviewing the flagged records is another.

Why are sleep efficiency and TST/TIB not shown?

They have no self-reported counterpart to compare with, so the noise
cannot be estimated. The subtitle says how many thresholds were left
out.

**Paper caption**

> **Figure S8.** Each cleaning threshold divided by the Bland-Altman
> measurement noise (half-width of the 95% limits of agreement between
> self-reported and computed values). Dashed lines mark 2× (borderline)
> and 3× (safe).

#### F10 · Sleep Duration Pre-Correction

**File** `pipeline_cleaning/F10.png` — generated at
`sleep_visualization.R:2173`

**Paper use** Supplement, Figure S9

**What each part means** Two overlaid density curves of sleep duration:
green = a random sample (up to 5,000) of all records with a sleep
duration; red = records in the automatic check’s review queue. The
legend calls the green group “No Issues (Clean)”, but flagged records
are not taken out of it; since they are a small share, the green curve
is in practice the curve of all records. Pre-correction view: algorithm
only, no manual corrections. The subtitle gives both sample sizes.

**Healthy look** The flagged (red) curve is broader or shifted — that is
why those records were flagged — and it rests on far fewer records than
the green curve.

**Anomaly →** Flagged and green curves that look identical mean the
flags are unrelated to duration; they come from timestamp or format
rules.

**Precise rules**

- **Two groups.** Green is a random sample (up to 5,000) of all records
  with a usable sleep duration; flagged records are not excluded. Red is
  every record in the review queue that has a usable sleep duration.
- **Before any manual fix.** This uses the algorithm’s flags only;
  manual corrections are not applied, so the curve shows what the
  automatic check saw.
- **Compare with F02,** which shows the same kind of curve after human
  review.

**FAQ**

Why is the green group only a sample?

There are far more records in total than flagged ones; drawing up to
5,000 keeps the curve readable without changing its shape. The subtitle
gives both sample sizes.

Is it a problem that the two curves look alike?

Not necessarily, but it tells you the flags are not driven by sleep
duration — they come from timestamp or format rules instead.

When is this figure not produced?

When no flagged record has a usable sleep duration; the top of the
figure index then says so. It is also not drawn when the review queue is
empty (see §3).

**Paper caption**

> **Figure S9.** Density of sleep duration (hours) for a random sample
> of up to 5,000 records (green; all records, flagged ones included) and
> for records flagged for review (red), before any manual correction.

#### F11 · Error Timeline

**File** `pipeline_cleaning/F11.png` — generated at
`sleep_visualization.R:2259`

**Paper use** Supplement, Figure S10

**What each part means** Stacked columns, one per month, counting
records that carry a temporal classification from Step 5/6: an
`error_type` (`order_error`, `bed_sleep_diff_error`,
`awake_getup_diff_error`, `sleep_awake_24h_error`, `multiple_errors`)
or, failing that, an `unusual_type` (`bed_sleep_suspicious`,
`sleep_awake_suspicious`, `awake_getup_suspicious`,
`multiple_suspicious`). Only the types present in the run are drawn.
Counted per month because there are only a few dozen such records in
total; a per-day area chart would draw slanted blocks between isolated
dates.

**Healthy look** Small counts spread across the study period, with no
single month dominating — the unusual patterns are occasional, not tied
to one period.

**Anomaly →** A spike in one month points to a protocol change or a
data-collection disruption; a cluster at the start points to a learning
curve or unclear instructions.

**Precise rules**

- **Which records.** Records that carry a temporal classification: an
  error type (order error, bed→sleep gap, awake→getup gap, sleep span
  over 24 h, or several) or an unusual type (a suspicious bed→sleep,
  sleep→awake or awake→getup gap, or several). A record with both is
  counted under its error type. Each needs a bed timestamp so it can be
  placed on the calendar.
- **Why monthly.** There are only a few dozen such records in total. A
  daily area chart would draw slanted blocks between isolated days and
  suggest a trend that is not there, so the figure counts per month.
- **Data source.** `corrected_ema_data`, where the classification lives.
  `clean_df` is the earlier frame from before the classification, so it
  does not have these columns.
- **A flag is not a verdict.** Most of these records were reviewed and
  kept as reported (see F22).

**FAQ**

What would a spike in one month mean?

It suggests something changed around then — a protocol change, a
technical problem, or a wave of new participants. Look at which pattern
type the spike consists of and at the participants involved.

Why are the columns different colours?

Each colour is a pattern type, one of the five error types or four
unusual types listed above. The legend under the plot names the ones
present in your run.

Records of mine have no date. Are they missing from the plot?

Yes. A record without a bed timestamp cannot be placed on the calendar,
so it is not drawn.

**Paper caption**

> **Figure S10.** Number of records per month with a temporal error or a
> suspicious-gap pattern (Step 6 classification), by pattern type.

#### F12 · Common Error Patterns

**File** `pipeline_cleaning/F12.png` — generated at
`sleep_visualization.R:2350`

**Paper use** Supplement, Figure S11

**What each part means** Horizontal bars ranking the specific patterns
found in the auto-detection review queue: temporal order error, unusual
sleep pattern, SOL / sleep-efficiency / TST-TIB metric abnormal, **SOL
estimate inconsistent**, WASO estimate inconsistent, interval-format and
timestamp-parse issues. A final bar, **“Other / unclassified”**, counts
queued records that match none of the named patterns, so a reader can
see what share the named patterns do not explain.

**Healthy look** A few named patterns cover most of the queue, and
“Other / unclassified” is small — the detector’s reasons are well
described.

**Anomaly →** A large “Other / unclassified” bar means some detection
rule has no matching label in this figure.

**Precise rules**

- **What is ranked.** The queue of records the automatic check flagged,
  sorted by the specific pattern found in its message: temporal order
  error, unusual sleep pattern, SOL / sleep-efficiency / TST-TIB metric
  abnormal, SOL estimate inconsistent, WASO estimate inconsistent,
  interval-format and timestamp-parse issues.
- **“Other / unclassified”.** Flagged records that match none of the
  named patterns. The bar is always drawn last, so you can see what
  share the named patterns do not explain.
- **When it is skipped.** If every flagged record is “Other /
  unclassified”, the figure is not drawn and the reason is listed at the
  top of the figure index. If there is nothing in the queue (for example
  because everything was already reviewed), it is not drawn either, and
  the red block says “Reason not recorded” (see §3).

**FAQ**

What does “SOL estimate inconsistent” mean?

The self-reported time to fall asleep cannot be used: it is negative, or
longer than the whole span from sleep time (when the person tried to go
to sleep) to the final awakening. SOL is not compared with the gap
between bedtime and sleep time, because SOL comes after sleep time.

Is a large “Other / unclassified” bar bad?

It is a signal about this figure, not about your data: the detector
raised reasons that this figure has no label for. It is worth finding
out what they are.

Is this the same as F06?

They draw on the same flagged records but group them differently. F06
groups by the kind of check; F12 names the specific pattern inside each
message.

**Paper caption**

> **Figure S11.** Most common automatically detected patterns among
> records in the review queue; the last bar collects records that match
> no named pattern.

#### F13 · Top Participants by Flag Rate

**File** `pipeline_cleaning/F13.png` — generated at
`sleep_visualization.R:2429`

**Paper use** Supplement, Figure S12

**What each part means** Bar chart: top 15 participants by
algorithm-flagged record RATE (flags ÷ days), with PID labels.

**Healthy look** Rates are modest (under about 30%) and no single
participant stands far above the rest — flags are spread thinly, not
concentrated in one person’s diary.

**Anomaly →** One participant above about 60% usually means a habit (for
example always entering times on a 12-hour dial) or a recurring format
mistake; open their raw entries and look at the pattern.

**Precise rules**

- **What the rate is.** For each participant, the number of records
  flagged by the automatic check divided by the number of diary days
  that participant has. The 15 highest rates are shown, each labelled
  with `flags / days`.
- **Why a rate, not a count.** Participants are observed for different
  lengths of time. Five flags in 75 days (7%) is not the same as five
  flags in 5 days (100%).
- **What it is for.** To find people whose diaries are worth a look. The
  figure does not say the records are wrong.

**FAQ**

Why is the bar height a percentage but the label shows two numbers?

The height is the rate in percent; the label repeats it with the raw
`flags/days` so you can see how much data it rests on. A high rate on
few days is weaker evidence than a moderate rate on many.

Is the top participant a problem?

Not automatically. A high rate usually means a habit (for example always
entering times on a 12-hour dial) or a recurring format mistake. Open
that person’s raw entries and look at the pattern before deciding
anything.

How is this different from F16?

This figure ranks by automatic-check flags (algorithm only, before
manual review). F16 ranks by the final metric flags (`flag_severity`) of
the corrected data.

**Paper caption**

> **Figure S12.** The 15 participants with the highest auto-detected
> flag rate (flags per observed diary day), not raw flag counts, so
> participants with few diary days are not overrepresented.

#### F14 · Auto-Detected Dashboard

**File** `pipeline_cleaning/F14.png` — generated at
`sleep_visualization.R:2531`

**Paper use** Supplement, Figure S13

**What each part means** Left text panel “Key Metrics”: three numbers,
each with its name under it — auto-detected (needs human review),
manually corrected (human-reviewed and fixed), and total records. Right:
pie of review_source classes (Temporal Issues / Metrics Issues /
Amount/Input Flags / Interval Format Errors / Timestamp Format Errors /
Other).

**Healthy look** Flagged records are far fewer than total records; the
largest slice is usually Temporal or Metrics issues; total records and
manually corrected match `n_total` and `n_corrected` in
`correction_status_final.csv`.

**Anomaly →** A total or corrected count that disagrees with the CSV
means the ledger and table pipeline are out of sync; a large
Amount/Input slice points to a substance-use coding problem.

**Precise rules**

- **Left panel.** Three headline numbers, each named under it: records
  the algorithm flagged (needs human review), records already fixed by a
  human, and the total number of records.
- **Right panel.** A pie of the flagged records by review source:
  Temporal, Metrics, Amount/Input, Interval Format, Timestamp Format,
  Other. Each slice shows its count and share.
- **A consistency check.** Total records and manually corrected should
  equal `n_total` and `n_corrected` in `correction_status_final.csv`.
  The flagged number is the open review queue and has no matching column
  there: the CSV’s flag columns (`timestamp_issue`, `duration_issue`,
  `amount_flag`, `self_reported_flag`) still count rows a reviewer has
  accepted and leave out others (see the CFE:flag question under F15),
  so the two need not agree. The console also checks that no corrected
  record is still flagged.

**FAQ**

Why is the flagged number not zero after all the manual work?

The flagged number is the open queue: records the automatic check
flagged that have been neither corrected nor accepted by a reviewer. It
reaches zero only when every flagged record has been dealt with. The
“already corrected” number next to it counts the ones a person fixed.

What should I do if a slice is large?

Open the matching card: a large Metrics slice points to F09 (are the
thresholds above the noise?), a large Amount/Input slice points to the
substance-use coding (F31–F34), a large Temporal slice points to F07 and
F11.

Why is there a pie when pies are hard to read?

It has only a handful of slices and its job is to show one dominant
source at a glance. For exact numbers use the counts printed on the
slices or F06.

**Paper caption**

> **Figure S13.** Key metrics panel (total records, flagged records,
> manually corrected records) alongside a pie chart of the flagged
> records by six review-source classes. Total and corrected counts must
> match `correction_status_final.csv`.

#### F15 · Step Flag Ledger

**File** `pipeline_cleaning/F15.png` — generated at
`figure12_step_flag_table.R:15`

**Paper use** Supplement, Figure S14

**What each part means** Grid table: one row per pipeline step; columns
are N (records in the run), DC:error / DC:unusual (`data_category`, Step
5), SEV:Minor / SEV:Major (`flag_severity`, Step 7), CFE:flag
(`checkforerrors`, Step 8), MISentry (`field_misentry`, Step 1.5),
Corrected and Suppressed. A grey “—” means “not computable yet at that
step”; the first number in a column is where it is generated. The key
under the table spells out every abbreviation, and the numbers are
centered under their headers. Read it like the CSV ledger (§5 of
[Reading the
Output](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.html#s-5))
rendered as a figure.

**Healthy look** Each column’s counts first appear at the step that
computes it and then stay constant. From Step 6 on, the six
`data_category` counts add up to `n_total`, and the three
`flag_severity` counts add up to `n_total` from Step 7 on.

**Anomaly →** Counts that change after the step that first computed them
mean the pipeline is unstable (see the validation rules in §5 of
[Reading the
Output](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.html#s-5)).

**Precise rules**

- **One row per pipeline step.** The columns are four evaluation
  systems, each computed once at a fixed step: `DC` (`data_category`,
  Step 5), `SEV` (`flag_severity`, Step 7), `CFE` (`checkforerrors`,
  Step 8), `MISentry` (`field_misentry`, Step 1.5), plus Corrected and
  Suppressed. The ledger’s fifth system, `duration_extreme`, is in the
  CSV but has no column in the figure.
- **A dash means “not computable yet”.** The first number in a column is
  where it is generated; after that the counts should stay put.
- **The two identities worth checking.** From Step 6 on, the six
  `data_category` counts add up to the number of records; from Step 7
  on, the three `flag_severity` counts do too. The rule list is in §5 of
  [Reading the
  Output](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.html#s-5).

**FAQ**

Why do the numbers stay the same in the later rows?

Each standard is computed once and never recomputed. If a number changes
after the step that first produced it, something in the pipeline is
unstable.

What is the difference between Corrected and Suppressed?

Corrected counts records whose data were changed. Suppressed counts
flags a human reviewed and accepted, so they no longer need attention
but the data were not changed.

What does the CFE:flag column count, and why is it not the same as F06?

From Step 8 on it counts the records in each outcome of the automatic
check’s summary (for example SELF_REPORTED_FLAG), which is the same
table behind `correction_status_final.csv`. That summary is built before
a person’s accepted rows are withdrawn, so it still counts them (85 in a
real run), and it classifies the duration-reinterpretation flags as
clean (39). F06 counts the open queue instead – the example numbers are
from a 2026-09 run (226 vs 272); check your own run’s console summary
for current counts. Steps before 8 show a dash because the check has not
run yet.

Where is the same information as a file?

`output/step_flag_ledger.csv` (see §5 of [Reading the
Output](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.html#s-5)).
This figure is that table drawn as a picture.

**Paper caption**

> **Figure S14.** Per-step × per-standard × per-category record counts
> for four evaluation systems (field mis-entry, data category, flag
> severity, check-for-errors), with the number of corrected records and
> of accepted flags. Each standard is computed once at a fixed pipeline
> step; counts must remain constant thereafter.

#### F16 · Participants Worth a Second Look

**File** `pipeline_cleaning/F16.png` — generated at
`sleep_visualization.R:2701`

**Paper use** Supplement, Figure S15

**What each part means** A table (not a bar chart) of the 20
participants with the highest flagged-record rate — participant ID,
total records, and the Clean / Minor / Major percentages — for manual
review prioritization; rows at 20% flagged or more are tinted orange,
50% or more red. The figure’s subtitle defines Minor (1 flag) and Major
(2+ flags) with the current thresholds.

**Healthy look** A short list, and no participant far above the rest.

**Anomaly →** A long list means a systemic issue affecting many
participants, not individual behavior.

**What to do with this list** No, you do not have to re-check
everything. The table only says whom to look at first. It changes no
data and is not a completion criterion: whether the review is finished
is decided by the review status tables for the error and unusual
worksheets (see [the manual-review
cycle](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.html#s-3)),
not by this table. It is worth a look when some rows are tinted orange
(20% flagged or more) or red (50% or more), when the list is long, or
before you treat the results as final, when it is a good idea to
spot-check the top few rows.

To check one listed participant:

1.  **See which flag drives the rate:** poor sleep efficiency, high SOL
    or high WASO. The defaults are efficiency below 70%, SOL above 1
    hour and WASO above 1.5 hours
    (`classification.flag_severity.poor_efficiency_threshold_pct`,
    `high_sol_threshold_hours`, `high_waso_threshold_hours`). They come
    from the configuration, so your run may use other values; the
    figure’s subtitle shows the ones in force.
2.  **If it is mostly SOL,** remember that high SOL is calculated from
    the corrected bed and sleep times, not from the SOL the participant
    typed. Compare the two (the [F05
    card](#f05-flag-co-occurrence-heatmap) explains
    `flag_sleep_calculation_issue`). A large gap between them is usually
    a descriptive difference, not an error; keep it.
3.  **Check whether those records were already handled by a person:**
    the `human_review` and `has_correction` columns of the output, and
    `audit_disposition` in `cleaned_data_prepostcorrection.csv`. Records
    already handled do not need a second pass.
4.  **If the timestamps themselves look wrong** (bedtime after sleep
    onset, or the order broken across midnight), send the record to
    review through the manual-review cycle. Otherwise leave it as it is
    and note your decision.

**Precise rules**

- **Who is listed.** The 20 participants with the highest share of their
  own records flagged by `flag_severity` (Minor plus Major). The share
  is 100% minus the Clean percentage.
- **The colours.** Rows at 20% flagged or more are tinted orange, 50% or
  more red. In a healthy dataset no row is tinted.
- **Not a quality verdict.** A flag marks a record that differs from an
  automatic expectation, including self-report-versus-computed
  disagreements that the pipeline keeps on purpose.

**FAQ**

A participant has a high flag rate. Is their data wrong?

Not necessarily. The list says whose records are worth checking first;
the verdict comes from looking at the records, not from this table.

Does a high rate mean we have to redo the cleaning?

No. A high rate means these participants’ records are worth a look
first; it does not mean the cleaning failed. The flags are descriptive:
they include self-report-versus-computed disagreements that the pipeline
keeps on purpose, and a person whose sleep latency is persistently long
will appear in the list even when every entry is correct. Also, the
high-SOL flag cannot tell a truly long SOL from ordinary reporting
disagreement (see [F05](#f05-flag-co-occurrence-heatmap) and [Validation
Methodology](https://cyracaid.github.io/sleepdiary-cleaner/articles/validation-methodology.md)).

Why is nobody coloured in my figure?

Colours start at 20% flagged. If every participant is below that, the
table is working as intended — there is no one who stands out.

How is this different from F13?

F13 ranks by the automatic check’s flags before manual review; this
table ranks by the final metric flags (`flag_severity`) of the corrected
data.

**Paper caption**

> **Figure S15.** Ranked table of participants by flagged-record rate,
> for manual review prioritization. A high rate flags records worth
> hand-checking; it is not a verdict that the data are wrong.

#### F17 · Out-of-Order Nights, by Mechanism

**File** `pipeline_cleaning/F17.png` — generated at
`sleep_visualization.R:3314`

**Paper use** Supplement, Figure S20

**Title and subtitle** Title: *Nights with out-of-order times, by
mechanism*. Subtitle lines: what the figure answers (when the four times
fail bed ≤ sleep onset ≤ awakening ≤ get-up, which kind of slip is it),
how to read a bar, and the count N.

**What each part means** One row per way a night’s four self-reported
times (bed, sleep onset, final awakening, get-up) can fall out of order,
from
[`classify_reversals()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/classify_reversals.md).
Every row is always drawn, empty ones included, so a mechanism with no
cases reads as 0 instead of vanishing. The bar is the number of nights;
the right column is its share of all out-of-order nights. Rows that fit
none of the listed forms are pooled in “Other forms”.

| Colour | Meaning |
|----|----|
| Blue | Two times exchanged (bed and sleep onset, or wake and get-up) |
| Orange | One time 12 h away (typically an AM/PM slip) |
| Green | Two times moved together by 12 h (whole night) |
| Vermillion | Visibly wrong: awakening before bedtime, gaps within rounding, an impossible get-up value |
| Grey | No simple explanation, or a form not listed |

**Healthy look** A small share of complete nights (a few percent), most
of it in the first rows: exchanged times and a sleep-onset time 12 h
early are the forms the correction step repairs on its own.

**Anomaly →** A tall bar for “Bed time 12 h early” or “Whole night
shifted 12 h” is not a problem with the figure: the automatic correction
rarely repairs these, so those nights depend on the review worksheets. A
tall “No simple explanation” bar means the reversals are not an AM/PM or
ordering habit and deserve a look at the raw entries.

**Precise rules**

- **What counts.** A night with all four times present whose order
  violates bed ≤ sleep onset ≤ final awakening ≤ get-up. The subtitle
  gives the count, the number of complete nights and the percentage.
- **How a row is assigned.** The smallest edit that restores the order
  and keeps the night plausible: exchange two fields, shift one by 12 h,
  or shift two by 12 h. Nights no edit explains are assigned by what is
  visibly wrong.
- **Get-up values that cannot be real.** These are counted in the figure
  but reported apart in the subtitle, because they are a field-value
  problem rather than a sequence problem.
- **Nothing is changed.** The figure reads the pre-correction columns;
  it does not alter data.

**FAQ**

Is a reversed night the same as an error the pipeline flagged?

No. This figure classifies the order violation by its likely mechanism.
Whether the night was flagged, corrected by the algorithm, or sent to
review is shown in the other pipeline figures.

Why show rows with zero nights?

So that two datasets can be compared row by row, and so that a form you
might expect (for example “Wake and rise times swapped”) is visibly
absent rather than silently missing.

**Paper caption**

> **Figure S20.** Nights whose self-reported times are out of order (bed
> ≤ sleep onset ≤ final awakening ≤ get-up), by most likely mechanism.
> One row per mechanism, bar = number of nights, right column = share of
> all out-of-order nights. N and the percentage of complete nights are
> in the subtitle.

#### F18 · Clock-Time Rule Outcomes (SOL / WASO)

**File** `pipeline_cleaning/F18.png` — generated at
`sleep_visualization.R:3376`

**Paper use** Supplement, Figure S21

**Title and subtitle** Title: *SOL / WASO entries read as a clock time
or a mistyped duration*. Subtitle lines: what the figure answers (what
Step 6.5 did with each reinterpreted entry), how to read a bar, and the
count N.

**What each part means** One bar per outcome of the Step 6.5 clock-time
rule, for the SOL and WASO entries the interval parser had reinterpreted
(read as minutes and seconds, or `dd:00`). The number at the end of a
bar is the count; colour is the field (blue SOL, vermillion WASO).
Source: `output/duration_clock_rule_log.csv`, which lists every entry
and what was done.

| Bar | What it means |
|----|----|
| Kept as minutes | Typed like `5:00` and read as 5 minutes; not changed |
| SOL recomputed from the clock time | The typed time was close to the person’s own sleep onset and after bedtime; SOL = typed time minus bedtime |
| Set to missing | The typed value was the bedtime (SOL), or WASO looks like a clock time; the original text is kept |
| Left for review | Clock-like but the rule does not decide; the value stays as parsed and is still flagged |

**Healthy look** Mostly “Kept as minutes”, a few recomputed, very few
set to missing.

**Anomaly →** A large “Left for review” bar means many entries sit
between the rule’s tolerance and its window; that is the list a person
has to read.

**Precise rules**

- **What is counted.** Only entries the interval parser had already
  reinterpreted — the ones it read under the MM:SS rule or the `dd:00`
  rule, recorded in `*_correctionsmade` or `*_ambig`. Rows a person had
  already corrected are never included, and every counted row gets a
  line in `output/duration_clock_rule_log.csv`.
- **Order of the checks.** Text not ending in `:00` cannot be minutes in
  the hours slot, so it falls through to the WASO or SOL branch. For SOL
  the rule compares the typed time with the person’s own bedtime and
  sleep onset on a 12-hour dial (no AM/PM was typed), in this order:
  recompute when the typed time is within 5 min of the sleep onset and
  0-60 min after the bedtime; set to missing when it is closer to the
  bedtime than to the sleep onset and within 15 min of it; otherwise
  leave it for a person.
- **WASO is never recomputed.** A clock time can be turned into an SOL
  (typed time minus bedtime) but not into a duration, so a WASO that
  looks like a clock time is set to missing and kept in the review
  queue.
- **Defaults.** `duration_clock_rule.tolerance_min` = 5, `.window_min` =
  60, `.near_min` = 15. All three are configuration keys.
- **Nothing is deleted.** “Set to missing” clears the computed minutes
  only: the typed text stays in the input columns, the change is written
  to `*_correctionsmade`, and Step 8 still flags the row.

**FAQ**

Why does the same typed value land in different bars on different
nights?

Because the class depends on the person’s own times for that night, not
on the text alone: `23:30` is a plausible sleep onset on one night and a
bedtime on another.

Does “set to missing” throw the person’s answer away?

No. The text stays in the raw input columns and the change is logged row
by row; the night simply has no computed SOL or WASO, and the review
worksheets list it.

**Paper caption**

> **Figure S21.** SOL and WASO entries that looked like a clock time or
> a mistyped duration, by what the clock-time rule did with each. N is
> in the subtitle.

#### F19 · SOL Clock-Like Entries vs Own Times

**File** `pipeline_cleaning/F19.png` — generated at
`sleep_visualization.R:3409`

**Paper use** Supplement, Figure S22

**Title and subtitle** Title: *SOL entries typed like a clock time,
against the person’s own times*. Subtitle lines: what the figure answers
(was the typed time the sleep onset or the bedtime), how to read a dot,
and N with the rule’s tolerance and window.

**What each part means** Each dot is a SOL entry typed like a clock
time. The x axis is the typed time minus the person’s own bedtime, the y
axis the typed time minus their own sleep onset, both in minutes on a
12-hour dial (no AM/PM was typed). The dashed box is the rule’s
tolerance (vertical) and window (horizontal); dots inside it are
recomputed. Green = recomputed, vermillion = set to missing, grey = left
for review.

**Healthy look** Dots near zero on the y axis and 0 to 60 on the x axis:
the person typed about when they fell asleep.

**Anomaly →** Dots near zero on the x axis and away from zero on the y
axis are people who typed their bedtime. Dots far from both axes are not
explained by either time.

**Precise rules**

- **Which entries.** SOL entries the clock-time rule saw, minus the
  “minutes typed in the hours slot” class (those were never clock
  times). Entries whose own bed or sleep-onset time is missing cannot be
  placed on the dial; they appear in F18 only.
- **The two axes.** The typed text is read as a 12-hour clock (`H:MM`,
  hours modulo 12) and folded onto a +/-360-minute dial. x = typed minus
  the person’s bedtime, y = typed minus their sleep onset. `y ~ 0` means
  the person typed the sleep onset; `x ~ 0` means they typed the
  bedtime.
- **The dashed box.** The recompute zone: x from 0 to `window_min` (60)
  and y within +/-`tolerance_min` (5). A dot inside it was recomputed as
  SOL = x.
- **Colour.** The action actually logged for that row: green =
  recomputed, vermillion = set to missing, grey = left for review. No
  dot is coloured by what the value “should” have been.
- **Overplotting.** Dots are drawn with transparency, so two entries on
  the same point read as one darker dot. Counts are in F18 and in the
  log file, not in the dot density.

**FAQ**

Why a 12-hour dial instead of a real clock?

Because no AM/PM was typed. `23:30` and `11:30` are the same text as far
as the rule can tell, so it can only measure the 12-hour distance to the
person’s own times.

Are dots outside the box mistakes?

Not necessarily: they are entries the rule declined to touch. Dots near
x = 0 are people who typed their bedtime; the rest are clock-like values
that neither own time explains, and they go to a person.

**Paper caption**

> **Figure S22.** SOL entries typed like a clock time, as the distance
> (minutes, 12-hour dial) from the person’s own bedtime and sleep onset.
> The dashed box marks the clock-time rule’s tolerance and window.

#### F20 · Reversal Forms in a Synthetic Test

**File** `pipeline_cleaning/F20.png` — generated at
`sleep_visualization.R:3461`

**Paper use** Supplement, Figure S23

**Title and subtitle** Title: *Out-of-order nights in a synthetic test,
by form*. Subtitle lines: what the figure answers (for each kind of
reversed night, how often the rules put the time back to the true value
and how often they change it to something else), how the test was built,
and the overall rate.

**What each part means** One row per form of reversal, sorted from best
to worst handled. The bar is the share of injected rows put back to the
true value (blue at 99% or more, vermillion below), the line is the
Wilson 95% interval, and the right-hand column counts rows the rules
changed to a value that is not the true one. These are synthetic diaries
with known truth: the forms were injected into clean rows in the
proportions seen in one real study, and the clean rows were checked for
changes. Source: `reversal_injection_outcomes.csv` (shipped in
`inst/extdata/`; produced with sleepcleanr 1.9.0).

**Healthy look** Exchanged times and a single sleep-onset or rise time
12 hours out sit at 100% with no wrong repairs.

**Anomaly →** A short bar with many “changed, but not to the truth” is a
form the rules cannot repair: a bed time 12 hours out, a whole night
shifted, an awakening before bed time. Those nights reach a person
through the review worksheets; they do not fix themselves.

**Precise rules**

- **Where the numbers come from.** `reversal_injection_outcomes.csv`,
  shipped in `inst/extdata/` and produced by
  `validation/reverse_order/run_real_mix.R` with sleepcleanr 1.9.0. Each
  form was injected into clean synthetic diaries in the proportions seen
  in one real study, which is why the row widths differ.
- **What the bar counts.** The share of injected rows whose four times
  were either put back to the true value or flagged for a person
  (`flagged_or_corrected_pct`). In the shipped run every counted row was
  put back to the truth, so the bar and the repaired rate
  (`corrected_pct`) coincide; the two can differ only when a night is
  flagged and left unrepaired.
- **The right-hand column.** Rows the rules changed to a value that is
  *not* the true one (`wrong_repairs`). A repaired night is never
  counted here.
- **Order and interval.** Forms are sorted by the bar, then by the
  number injected. The line is a Wilson 95% interval for the share,
  which is why a 3-row form spans almost the whole axis.
- **Clean rows.** 6,650 clean nights, none altered; the same run reports
  it in the subtitle.
- **Switch.** `visualization.detection_outcomes.enabled` (default true),
  the same switch as F08. When it is false the figure is not drawn and
  the red block says “Reason not recorded”.

**FAQ**

Why do the small forms have such wide intervals?

Because the small forms have 3 to 40 nights each. `shift_awake_12h` has
3 rows, so its interval runs from 0 to 56%: at that sample size the
figure cannot separate “the rules miss it” from “the rules catch it”.

A form shows 0% — does that mean nothing happened to those nights?

No: 0% means no injected row was put back to the true value, and the
right-hand column shows how many were changed to something else.
`awake_before_bed` has all 17 of 17 changed to a wrong value, so the
honest reading is “the corrections make this form worse”, not “the
corrections ignore it”.

**Paper caption**

> **Figure S23.** Share of injected out-of-order nights put back to the
> true value, by form, in a synthetic test with the form mix of one real
> study. Bars: percent; lines: Wilson 95% intervals; right column: rows
> changed to a wrong value. Clean rows altered: 0 of 6,650.

#### F21 · Out-of-Order Nights, Before and After

**File** `pipeline_cleaning/F21.png` — generated at
`sleep_visualization.R:3586`

**Paper use** Supplement, Figure S24

**Title and subtitle** Title: *Out-of-order nights in this study, before
and after the corrections*. Two panels. Panel A subtitle: how many
nights were out of order before (the bar length), and how many were put
right by the algorithm, put right after human review, or not. Panel B
subtitle: the share of nights out of order, by study day, against the
overall share.

**What each part means** *Panel A:* one bar per family of mechanism (the
same classes as F17, grouped). The bar length is the number of nights
out of order before the corrections; its colours are what the final data
looks like for those nights: put right by the algorithm, put right after
human review, in order but implausible, still out of order, or no
corrected value. It reads the final `time_*_corrected` columns of this
run, and `correction_type` and `manually_corrected` to tell who made the
change. “In order” does not prove the value is the true one. *Panel B:*
one bar per study day: the percentage of that day’s complete nights that
were out of order, with the number of such nights as the label, and a
dashed line for the overall percentage. No statistical test is drawn.

**Healthy look** Panel A: almost all of each bar is blue or orange.
Panel B: bars near the dashed line.

**Anomaly →** Vermillion at the end of a bar: those nights are still out
of order in the final data and need a person.

**Precise rules**

- **Before.**
  [`classify_reversals()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/classify_reversals.md)
  reads the pre-correction columns (`time_*_am_hhmm_ampm`); a night
  counts when all four times are present and bed \<= sleep onset \<=
  final awakening \<= get-up fails. That count is the bar length.
- **After.** The same night in the final columns (`time_*_corrected`),
  in one of the states below. In order means SOL \>= 0, TST \>= 0 and
  get-up \>= final awakening. Plausible adds SOL \<= 300 min, time in
  bed 120-960 min and TST 30-720 min — the lenient limits
  [`classify_reversals()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/classify_reversals.md)
  uses, which is why a night can be in order and still implausible.
  [`classify_reversals()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/classify_reversals.md)
  also caps wake-to-rise at 300 min; this figure does not, so a night
  with a longer wake-to-rise still counts as plausible here.
- **Families.** The mechanism classes of F17, grouped: `swap*` = two
  times exchanged; `pm12h` = one time 12 h away; `pm12h_x2` = two times
  moved together; classes starting D or E = visibly wrong or
  unexplained; the rest = ambiguous. Bars are sorted by the number of
  nights.
- **One night, one state.** A night with any missing corrected time is
  “no corrected value” and is not also counted as still out of order.
- **Who put it right.** A night that is in order and plausible counts as
  the algorithm’s when a rule ran on it (`correction_type` is set),
  including when a person also changed it; it counts as human review
  when only a person changed it (`manually_corrected`). If those two
  columns are missing the figure falls back to a single “in order and
  plausible” colour.
- **Panel B.** A night is complete when all four corrected times are
  present; it is out of order when
  [`classify_reversals()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/classify_reversals.md)
  lists it. A bar high on days 1-3 is a pattern to look at, not a
  result: the figure draws no test.
- **What it does not say.** Whether the corrected time is the true one.
  “Put right” means in order and plausible, not verified.

**FAQ**

Can the blue share be read as the pipeline’s success rate?

Blue is what the algorithm put right on its own; orange is what a person
put right in review. Blue is therefore the algorithm’s share of the work
in this study, not a rate of finding the true value: “put right” means
in order and plausible, not verified. How often the rules recover the
true value is measured on known truth in the synthetic test (F20).

Why do the families differ so much in how much blue they have?

Because the automatic correction only has rules for some forms:
exchanged times and a single field 12 h out. A bed time 12 h out, a
whole night shifted, or a wake time before the bedtime stay out of order
until a person reads the worksheets.

**Paper caption**

> **Figure S24.** Nights whose self-reported times were out of order
> before correction, by family of mechanism, coloured by the state of
> the same night in the final data. Plausible: SOL 0-300 min, time in
> bed 2-16 h, TST 0.5-12 h.

## 5. Research-ready figure cards (`research_ready/`)

Every figure is documented as a self-contained card: what each part
means, the exact rules it is built from, what healthy data look like,
what anomalies mean, and a paper-ready caption.

#### F22 · Correction Impact

**File** `research_ready/F22.png` — generated at
`sleep_visualization.R:1112`

**Paper use** Methods, Figure 2

**Purpose** An audit of how much, and in which direction, corrections
changed the data. It answers “how invasive was the cleaning?” — the
figure’s subtitle says so and explains how to read each panel.

**What each part means** Three panels in a row, tagged a–c: (a) TST
delta lollipops — one row per modified record, x = ΔTST (min); (b) same
layout for SOL; (c) identity scatter of TST-before vs TST-after (all
records). Below them, tagged d, a summary table of TST/SOL mean ± SD
before vs after. The caption states how many of how many records were
modified.

| Mark | Meaning |
|----|----|
| ● Orange | Algorithmic correction |
| ● Blue | Manual correction |
| ● Gray, 3% opacity (panel C only) | Unchanged record — an almost invisible backdrop behind the corrected points |
| Dotted diagonal (panel C) | 1:1 “no change” reference line |

**When nothing was corrected** If no record was changed (a clean
dataset, or the manual-correction files were not applied), panels A–C
would be empty, so the figure shows one sentence — “No record was
changed by a correction in this run (none needed, or the
manual-correction files were not applied)” — plus the before/after
table, whose rows are then identical.

**Healthy look** Most points sit on the dotted diagonal, the bars in the
top panels are short and cluster near 0, and the before/after means in
the table are close. That means the cleaning was non-destructive: it
changed a few records, not the data as a whole.

**Anomaly →** Very long bars or a large share of corrected rows mean
corrections are changing real data, not just fixing entry errors; a
clear shift in the before/after means calls for asking why so much was
“fixed”.

**Precise rules**

- **Who is counted as “modified”.** Each record has a status: `manual`
  if a human correction touched it, otherwise `algorithmic` if a rule
  changed it, otherwise `none`. A record is never both; manual wins.
- **What the top panels plot.** Only modified records, one row each,
  sorted by the size of the change. ΔTST = TST after − TST before
  (minutes), ΔSOL likewise. A negative bar means the correction
  shortened the value.
- **What “before” means.** The “before” values are recomputed from the
  raw parsed timestamps (TST = awake − sleep − WASO, SOL = sleep − bed);
  the “after” values are the pipeline’s final numbers.
- **The scatter** plots before (x) against after (y) for all records.
  Unchanged records are drawn almost transparent, so they form a faint
  band on the diagonal behind the few coloured modified points.
- **The table** gives the mean and SD of TST and SOL before and after;
  the caption says how many of how many records were modified.

**FAQ**

Why does most of the data sit on the diagonal?

Corrections are non-destructive by design: only confirmed input errors
are fixed (about 0.6% of records in the real run). Differences between
self-report and computed values are kept as data, not smoothed away.

Can a faint point sit far from the diagonal?

Unchanged records should sit on the diagonal. A faint point off it means
the “before” value (recomputed from the raw timestamps) and the “after”
value (the pipeline’s final number) differ for a record that was not
marked as corrected. The figure cannot say why; open that record.

Why do so many corrected records show exactly ±720 minutes?

720 minutes is 12 hours. An AM/PM flip changes a clock time by exactly
12 hours, which moves the derived duration by 12 hours too, so AM/PM
fixes stack up at the same length.

Does a big bar mean the correction was wrong?

No. A big change usually means a big input error was fixed, such as a
12-hour slip. Whether a correction was right is decided in review, not
by this figure; the figure shows how large the changes were.

Why is the table there?

It gives a one-glance answer to “did the averages move?”. If the before
and after means are close, the cleaning did not shift the data as a
whole.

**Paper caption**

> **Figure 2.** (A) Lollipop plot of the change in total sleep time
> (ΔTST, minutes) for each modified record, colored by correction type
> (orange = algorithmic, blue = manual). (B) Same for sleep onset
> latency (ΔSOL). (C) Identity scatter of TST before vs after
> correction; unchanged records are shown at 3% opacity as a gray
> backdrop. (D) Summary table of TST and SOL means (± SD) before and
> after correction. Corrections are non-destructive: only confirmed
> input errors were modified.

#### F23 · Distribution of Sleep Variables

**File** `research_ready/F23.png` — generated at
`sleep_visualization.R:1157`

**Paper use** Results, Figure 3

**What each part means** Histograms + density curves for five sleep
metrics (TST, time in bed, WASO, SOL, SE) on the **final corrected**
data.

**Healthy look** TST peaks at 6–8 h, SOL is right-skewed (most people
fall asleep within 10–45 min, a few take much longer), WASO stays under
about 60 min, and sleep efficiency sits above 85%. These are the shapes
normal sleep diaries produce.

**Anomaly →** A flat or two-humped SOL suggests AM/PM confusion left
uncorrected; sleep efficiency piled up at exactly 100% suggests many
“slept all night” entries that deserve a look.

**Precise rules**

- **What is drawn.** Five small panels, one per metric: sleep duration,
  time in bed, WASO, SOL and sleep efficiency, from the final corrected
  data. Each panel has its own axis (the panels are not comparable in
  scale).
- **Bars and curve.** The green bars are a histogram (40 bins); the red
  curve is a smoothed version of the same data. Both are on a density
  scale, so the area is 1 in each panel.
- **Units.** Durations are in hours and sleep efficiency is in percent,
  as in the other figures.

**FAQ**

Why do the panels have different x axes?

Each metric has its own natural scale — hours for durations, percent for
efficiency — so each panel is scaled to its own data. Do not compare the
horizontal widths across panels.

SOL has a small negative part. Is that an error?

A negative SOL means the sleep time is earlier than the bed time in a
record. It is rare; these records are examined by the order checks. A
few negative values on the left edge are worth a glance, but a few
points do not change the picture.

Why does sleep efficiency pile up at 100%?

Sleep efficiency is capped by its definition: it cannot exceed 100%, and
many nights with no waking and no delay come out at or near 100%. A tall
spike at exactly 100% is common; it is worth a look only if it is very
large.

How is this different from F27?

This figure shows the shape of each distribution (how common each value
is). F27 shows the spread in a violin-and-box form, which makes the
median and the spread easier to compare at a glance.

**Paper caption**

> **Figure 3.** Histograms with density curves for total sleep time
> (TST), time in bed, sleep onset latency (SOL), wake after sleep onset
> (WASO), and sleep efficiency (SE) on the final corrected data.

#### F24 · TST Distribution

**File** `research_ready/F24.png` — generated at
`sleep_visualization.R:1208`

**Paper use** Results, Figure 4

**What each part means** Histogram + density of total sleep time (TST —
see Terminology, above).

| Mark                 | Meaning                              |
|----------------------|--------------------------------------|
| ● Red smooth curve   | Density estimate                     |
| ● Blue solid line    | Mean (labeled with its hour value)   |
| ● Orange dashed line | Median (labeled with its hour value) |

The legend under the plot, titled “Line shown”, names each line.

TST here is the *enhanced* definition: `TST = TIB − SOL − WASO` — not
the raw clock-time difference between two timestamps.

**Healthy look** One peak centered at 6–8 h, with the mean and median
close together. A single symmetric peak is what a healthy sample looks
like.

**Anomaly →** Mean well above median means a long right tail of very
long sleepers; a spike at 0 means zero-duration records.

**Precise rules**

- **What TST is here.** The enhanced definition: sleep period minus wake
  after sleep onset, `TST = TIB − SOL − WASO` (stored as
  `sleep_duration_h`). It is not the raw difference between two clock
  times.
- **The lines.** Blue solid = mean, orange dashed = median, red =
  smoothed density; the legend “Line shown” names them and the two
  values are printed in it.
- **Skew.** For sleep data the mean is usually a little above the median
  because of the long-sleeper tail.
- **`n`** in the corner is the number of records with a computed TST.

**FAQ**

Why two distribution figures (F23 and F24)?

F23 is a five-metric dashboard in small panels. F24 isolates TST and
marks the mean and median, which is the usual first figure for a paper.

Why is TST not just the time between falling asleep and waking?

Because nights often include time awake after first falling asleep. The
pipeline subtracts that wake time (WASO), so TST counts only time
actually asleep.

My mean and median are far apart. What does that mean?

A gap means the distribution is skewed: a tail of very long (or very
short) sleepers pulls the mean away from the median. Look at which side
of the histogram has the tail, and at F10 (before correction) and F02
(after correction).

Do the curves include the records that were manually corrected?

Yes. This is the final corrected data, so corrected records count at
their corrected values.

**Paper caption**

> **Figure 4.** Histogram and density of TST (hours) with the mean
> (blue) and median (orange) marked. TST is computed as the sleep period
> minus WASO (TST = TIB − SOL − WASO).

#### F25 · Sleep Duration vs Time in Bed

**File** `research_ready/F25.png` — generated at
`sleep_visualization.R:1263`

**Paper use** Results, Figure 5

**What each part means** Scatter of TIME IN BED (from getting into bed
to getting out) vs SLEEP DURATION (time actually asleep = TIB − SOL −
WASO). Black line = linear trend; the gray band around it = that trend’s
uncertainty range. Dashed diagonal = the impossible line TST == TIB.

**Healthy look** Points hug the dotted 1:1 line and spread out at longer
time in bed (people stay in bed awake); no point has TST above time in
bed, which would be impossible.

**Anomaly →** Points above the line (TST \> TIB) mean a duration
arithmetic error, such as WASO not being subtracted; a shapeless cloud
means TIB and TST are decoupled, which usually points to a parsing
problem.

**Precise rules**

- **What is plotted.** Time in bed (x) against total sleep time (y) for
  records with a time in bed under 24 h and a TST between 0 and 20 h.
  Colour is the data-quality class.
- **The impossible line.** The dashed diagonal is TST = TIB. Since TST =
  TIB − SOL − WASO, no valid point can be above it.
- **The trend line** is an ordinary straight-line fit with its
  uncertainty band; the subtitle prints the correlation `r`.
- **The view** is cut to 0–16 h on both axes for readability; the
  statistics use all points in range.

**FAQ**

What does a point above the dashed line mean?

It would mean more sleep than time in bed, which cannot happen. It
indicates a duration arithmetic problem, for example WASO not being
subtracted. There should be no such points in healthy data.

Why does the cloud spread out at long time in bed?

People who stay in bed longer are often awake for part of it, so sleep
does not grow as fast as time in bed. That is a normal spread, not
noise.

I can see a few points above the dashed line. What should I do?

They are impossible as recorded (more sleep than time in bed), usually
because of a parsing slip or a timestamp problem. Find them by filtering
for `sleep_duration_h > time_in_bed_h` in the data and check those
records by hand.

Why are some axes cut at 16 hours?

To keep the plot readable. A few extreme points lie beyond the view but
are still in the statistics.

**Paper caption**

> **Figure 5.** Scatter of TST (hours) by time in bed (TIB, hours) with
> a smoothed trend and identity reference line. Because TST ≤ TIB by
> construction, points above the identity line are physically
> impossible.

#### F26 · SOL vs Sleep Duration

**File** `research_ready/F26.png` — generated at
`sleep_visualization.R:1315`

**Paper use** Results, Figure 6

**What each part means** Scatter of SOL (how long it took to fall asleep
after getting into bed) vs TST. Each dot = one diary night. Black line =
linear trend; gray band = trend’s uncertainty range. Red dotted vertical
at SOL = 1 h (reference, labeled). SOL \> 3 h filtered out for clarity.

**Healthy look** A negative relationship — a longer time to fall asleep
goes with less sleep; most points have SOL under 1 hour; the quality
colors are mixed evenly rather than clustered.

**Anomaly →** A cluster of Error/Unusual colors at high SOL suggests a
sleep-onset mis-entry pattern; a vertical stripe at SOL = 0 is
zero-latency reporting (equal-time entries).

**Precise rules**

- **What is plotted.** Sleep onset latency (x, in hours) against total
  sleep time (y) for records with SOL between 0 and 3 h. Colour is the
  data-quality class.
- **The red dotted line** marks SOL = 1 h, the pipeline’s “long onset
  latency” metric flag.
- **The trend line** is an ordinary straight-line fit with its
  uncertainty band.
- **The 3 h cut** only keeps the plot readable; it is a display choice,
  not a pipeline rule.

**FAQ**

Why is SOL capped at 3 h here when other figures use different numbers?

Several different numbers are in play and they do different jobs: 3 h is
this figure’s display cut-off; 1 h is the `flag_severity` threshold (the
red dotted line); and the Step 8 metric check flags SOL above 120 min.
They are separate on purpose.

What is the vertical stripe at SOL = 0?

Participants who report no delay before falling asleep (or who typed the
same time for bed and sleep). Those entries are the equal-time reports
described in the Terminology section.

The trend is almost flat. Is that wrong?

Not necessarily. In many samples the link between how long it takes to
fall asleep and how long you sleep is weak. The gray band shows how
uncertain the slope is.

**Paper caption**

> **Figure 6.** Scatter of SOL (hours, restricted to ≤ 3 h for
> readability) by TST (hours), colored by flag severity. The negative
> association (long onset latency, shorter sleep) is the expected
> clinical pattern.

#### F27 · Variability of Sleep Variables

**File** `research_ready/F27.png` — generated at
`sleep_visualization.R:1365`

**Paper use** Results, Figure 7

**What each part means** Violin plots + inner boxplots, one per sleep
variable, **free Y axis per panel**. Shows distribution shape and
spread.

**Healthy look** TST violins are roughly symmetric; SOL and WASO are
right-skewed (many small values, a few large); no panel is dominated by
isolated spikes.

**Anomaly →** A violin with two lobes means two behaviors are mixed (for
example weekday vs weekend, or a 12-hour-dial habit); a wide, flat
violin means noisy measurement.

**Precise rules**

- **What is drawn.** One violin per metric (sleep duration, time in bed,
  WASO, SOL, sleep efficiency), with a small box inside showing the
  median and middle half of the data. Each panel has its own vertical
  axis.
- **How to read a violin.** The width at each height is how many records
  have that value; a wide part means many records, a thin part means
  few.
- **The box** shows the median (line) and the middle 50% of values;
  outliers are not drawn separately, because the violin already shows
  the tails.

**FAQ**

What is the difference between the violin and the box inside it?

The violin shows the whole shape of the distribution; the box inside
gives two numbers to compare at a glance: the median and the middle half
of the data.

A violin has two bulges. What does that mean?

Two groups of behaviour are mixed together — for example weekday versus
weekend, or a mix of 12-hour and 24-hour time entries. Check F35 or the
parsing before trusting a single summary number.

Why is there a long thin line at the top or bottom?

A few extreme records stretch the range. The thin line is those tails;
they are worth checking in F04.

**Paper caption**

> **Figure 7.** Violin plots with overlaid boxplots for each sleep
> variable; each panel uses its own y-axis scale, so panels are compared
> by distribution shape, not absolute values.

#### F28 · Bedtime vs Get-up Distribution

**File** `research_ready/F28.png` — generated at
`sleep_visualization.R:1566`

**Paper use** Results, Figure 8

**What each part means** Two density curves over hour-of-day (0–24):
bedtime distribution vs get-up distribution (final corrected times).

**Healthy look** Bedtime peaks around 22:00–00:00 and get-up around
06:00–08:00, and the two curves overlap little — the usual day/night
pattern.

**Anomaly →** A bedtime peak after 02:00 means a delayed-sleep group or
a PM/AM decoding error; a get-up peak before 04:00 means evening times
were parsed as morning.

**Precise rules**

- **What is drawn.** Two smoothed curves of the clock hour (0–24):
  bedtime (green) and get-up time (orange), from the corrected
  timestamps.
- **The wrap-around.** The axis runs from 0 to 24 h, so bedtimes around
  midnight are split: the part before midnight is at the right end and
  the part after midnight is at the left end.
- **Who is included.** Records that have both a bed time and a get-up
  time.

**FAQ**

Why does the bedtime curve appear at both ends of the plot?

Because the axis is clock time from 0 to 24 h. A bedtime of 23:30 lies
at the right end and a bedtime of 00:30 lies at the left end, so one
evening peak is drawn as two pieces.

What would a bedtime peak in the small hours mean?

Either a genuinely delayed sleep group, or an AM/PM decoding error that
turned an evening time into a morning time. Compare with F07.

Is this the same as the weekday/weekend figure?

No. This figure pools all days; F35 splits by weekday and weekend.

**Paper caption**

> **Figure 8.** Density of bedtime and get-up clock hours (corrected
> times) across the day. Peak separation (evening bedtimes, morning
> get-ups) is the healthy circadian signature.

#### F29 · SOL Perception Bias

**File** `research_ready/F29.png` — generated at
`sleep_visualization.R:2759`

**Paper use** Results, Figure 9

**Note:** this figure measures something *different* from the SOL
duration range in the quick reference card (10–45 minutes). It measures
the *gap* between two independent SOL estimates, not the length of SOL
itself.

**What each part means** Histogram of the absolute bias, printed in the
figure’s bottom-right caption as
`bias = |computed SOL − self-reported SOL|` (minutes). Two reference
lines, each now labeled with its basis: **orange dashed at 15 min** =
small mismatch, a DISPLAY reference; **red dashed at 60 min** = large
mismatch — a DISPLAY reference, not a pipeline rule; cases beyond it are
worth a manual look.

**Healthy look** Most of the mass is near 0 with a small tail, and the
mean bias is under about 30 min: self-reported and computed onset
latency mostly agree.

**Anomaly →** A large systematic shift (mean far above 0) means
participants misjudge how long they take to fall asleep; two humps mean
a subset of participants is using the field differently.

**Precise rules**

- **The two SOL values.** Objective SOL is computed from the corrected
  times, `time_sleep_corrected − time_bed_corrected`, in minutes.
  Subjective SOL is what the participant reported in
  `duration_totalmin_sol_estimate_am`, read only when written as
  hours:minutes (`H:MM` or `HH:MM`); other entries are left out.
  `bias = |objective − subjective|`.
- **Who is included.** Only records where both values exist.
- **The view.** The x axis shows 0–200 minutes, so larger differences
  are not drawn (R prints a warning about the removed rows).
- **The two dashed lines** are reading aids: 15 min is close to the
  pipeline’s 15-min window tolerance; 60 min is a display reference, not
  a rule.

**FAQ**

Is a large bias an error?

Not necessarily. People estimate how long they took to fall asleep
imprecisely, often in round numbers (5, 10, 15, 30 minutes), which is
why the histogram has spikes. The gap is kept as data; the 60-minute
line only marks cases worth a look for a possible input error.

Why do the bars look so spiky?

Self-reports cluster on round numbers. The spikes at multiples of 5 are
a fingerprint of rounding, not noise.

Some differences are not shown. Is data being hidden?

The x axis stops at 200 minutes for readability, so larger differences
are off the chart. They are still in the data; R prints a warning saying
how many rows were left out of the plot.

Which way does the bias go?

The figure shows the absolute difference, so it cannot say whether
people over- or under-report. To see the direction you would compute the
signed difference from the two columns.

**Paper caption**

> **Figure 9.** Histogram of the absolute difference between objective
> SOL (derived from corrected bed and sleep timestamps) and subjective
> SOL (participant’s reported onset latency), in minutes.

#### F30 · WASO Perception Bias

**File** `research_ready/F30.png` — generated at
`sleep_visualization.R:2817`

**Paper use** Results, Figure 10

**What each part means** Histogram of the absolute difference between
two different quantities: the self-reported nighttime wakefulness (WASO)
and the time the diary shows between the final awakening and getting up
(`getup − awake`). The figure’s caption prints
`bias = |computed − self-reported|` (minutes), with the same 15 min / 60
min reference lines as F29.

**Healthy look** Most of the mass is near 0 with a small tail. Because
the two quantities are different windows, this mostly tells you how
large the gap is between night wakefulness and lingering in bed, not how
well people report.

**Anomaly →** A long tail means many participants have a big gap between
night wakefulness and time in bed after waking. It is informative, not
an error; check the WASO duration corrections only if you suspect an
entry problem.

**Precise rules**

- **The two values are different things.** Objective here is
  `time_getup_corrected − time_awake_corrected` in minutes — the time
  spent in bed after the final awakening. Subjective is the
  participant’s reported nighttime wakefulness
  (`duration_totalmin_waso_estimate_am`, read when written as
  hours:minutes).
- **So the gap is not a pure reporting error.** The two numbers cover
  different time windows; the figure’s subtitle says so. The mismatch is
  informative, not something to fix.
- **Same construction as F29.** `bias = |objective − subjective|`,
  records with both values, x axis 0–200 min, dashed references at 15
  and 60 min.

**FAQ**

Why compare two different things?

The pipeline has no direct second measure of night wakefulness, so the
closest timestamp-based quantity available is the time between final
awakening and getting up. The figure is explicit that the windows
differ; it is an agreement check, not a validation.

Does a large gap here mean the diary is wrong?

No. A participant can be awake for long stretches at night and still get
up quickly, or wake once and linger in bed. Both give a large gap
without any error in either number.

Why is N different from F29?

Both figures read the self-report the same way: only entries written as
hours:minutes (`H:MM` or `HH:MM`) are used, and other entries drop out.
The two N differ because a record can have its SOL answer in that form
and its WASO answer not (or the other way round), and because each
figure needs a different pair of corrected times. Each subtitle gives
its N.

**Paper caption**

> **Figure 10.** Histogram of the absolute difference between the time
> from final awakening to getting up (get-up − awake, from the corrected
> timestamps) and the participant’s self-reported nighttime wakefulness
> (WASO), in minutes. The two cover different time windows.

#### F31 · Substance Use Availability

**File** `research_ready/F31.png` — generated at
`sleep_visualization.R:2889`

**Paper use** Supplement, Figure S16

**What each part means** Bar chart: % of records with data per substance
(caffeine, alcohol, nicotine, cannabis).

**Healthy look** High availability (over about 80%) for the substances
your study asks about; low availability for the others is an expected
skip pattern (not asked, or not answered).

**Anomaly →** Near-zero availability for a substance you did measure
points to a column-mapping or collection problem.

**Precise rules**

- **What each bar is.** The percentage of all diary rows that have a
  value for that substance (caffeine, alcohol, nicotine, cannabis). The
  label gives the count, the percentage and the range of reported
  values.
- **The denominator is every row,** including days with no substance
  entry at all, so the percentages are low for items that were only
  asked on some days or only in the evening survey.
- **Units.** Caffeine is cups, alcohol is standard drinks, nicotine and
  cannabis are doses.

**FAQ**

Why is caffeine only about 11% while my participants surely drink
coffee?

The percentage is out of all diary rows, and a value exists only where
the substance question was answered. A low percentage therefore usually
reflects how often the question was asked or answered, not how often
people consume the substance.

A substance is at 0%. Is it a mistake?

It means no row has a value in that column. If your study did not ask
about it, that is expected. If it did, suspect the column mapping or the
data export.

What does the range in the label tell me?

The smallest and largest reported values. A very large maximum suggests
a units mix-up; see F32–F34.

**Paper caption**

> **Figure S16.** Percentage of records containing data for each
> substance (caffeine, alcohol, nicotine, cannabis), indicating how
> completely each substance domain was reported.

#### F32 · Substance Use Value Distribution

**File** `research_ready/F32.png` — generated at
`sleep_visualization.R:2992`

**Paper use** Supplement, Figure S17

**What each part means** Boxplots (box = middle 50% of reports; line
inside = median) with **gray dots** — each dot = one participant’s
report, jittered sideways so identical values don’t stack into one
point.

**Healthy look** Compact boxes at plausible amounts (caffeine 0–4 cups,
alcohol 0–3 drinks) with few outliers.

**Anomaly →** Extreme outliers usually mean a units problem (drinks vs
servings) and feed the amount flags; a very wide box means non-standard
dosing.

**Precise rules**

- **What is drawn.** One box per substance that has data: the box is the
  middle half of the reports, the line inside is the median, and the
  gray dots are individual reports spread sideways so identical values
  do not stack into one dot.
- **Which substances.** Only those with at least one value; substances
  with no data are not drawn.
- **Units.** Caffeine is cups and alcohol is standard drinks; nicotine
  and cannabis are doses.
- **Extreme values** feed the amount flags in Step 8.

**FAQ**

Why is the box so flat?

When most people report the same few values (1 or 2 cups, say), the
middle half of the data is narrow. A flat box means most reports agree.

Why are the gray dots in rows?

Reports are whole or round numbers, so many dots share the same height.
The sideways jitter only keeps them from sitting exactly on top of each
other.

A dot is far above the rest. Is it an error?

It is a candidate. A very large value often means a units mix-up (drinks
versus servings) and it triggers an amount flag, but it could also be a
real heavy day. Check the record.

**Paper caption**

> **Figure S17.** Boxplots with jittered points of reported values per
> substance. Units: caffeine = cups, alcohol = standard drinks, nicotine
> and cannabis = doses.

#### F33 · Caffeine Consumption

**File** `research_ready/F33.png` — generated at
`sleep_visualization.R:3066`

**Paper use** Supplement, Figure S18

**What each part means** Bar chart, **one bar per distinct reported
value** (0, 1/4, 1/2, 1, 1 1/4, 1 1/2, … cups/day — discrete x axis,
bars never overlap), counts + % on top. Fractional answers are kept
exactly as reported (the subtitle says so); 1/4, 1/2, 1 1/4 and 1 1/2
are labelled as fractions, other values as written. A fractional value
with only one record (e.g. 0.3) has a very short bar, but its count
label is still printed.

**Healthy look** Right-skewed, with most reports at 0–1 cups — a few
heavy days, mostly light ones.

**Anomaly →** A spike at implausible values (10 or more) usually means
units confusion (cans vs cups) and feeds `AMOUNT_FLAG`.

**Precise rules**

- **One bar per distinct reported value,** with no binning, in numeric
  order on a discrete axis, so every value has its own bar and bars
  never overlap. Fractional answers (half a cup, for example) keep their
  own bar and are labelled as fractions.
- **Unit and column.** Cups per day, from
  `caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1`.
- **Labels.** Each bar shows its count and its share of the non-missing
  reports.
- **Extreme values** (for example 10 or more) feed `AMOUNT_FLAG` in Step
  8 and often mean a units mix-up (cups, cans or servings).

**FAQ**

Why does the axis have 1/2, 1 1/2 and 0.3?

Because people answered with fractions and the figure keeps every
reported value. Quarters and halves (1/4, 1/2, 1 1/4, 1 1/2) are
labelled as fractions; other values are shown as written in the data
(for example 0.3).

A fractional value has a tiny bar. Did it disappear?

No. A value reported by only one or a few records has a very short bar,
but its count is still printed above it.

Why is the most common value 1 cup and not 0?

Only days with a report are counted, and most reports are 1 or 2 cups.
Days on which nobody answered are not zeros; they are missing.

What is a suspicious value?

Anything very large, such as 10 or more cups. It usually means cans or
servings were entered as cups; such records get an amount flag.

**Paper caption**

> **Figure S18.** Count of records by reported caffeine consumption
> (cups/day). Right-skewed with a mode of 0–1 cups is expected; spikes
> at implausible values indicate unit confusion.

#### F34 · Alcohol Consumption

**File** `research_ready/F34.png` — generated at
`sleep_visualization.R:3101`

**Paper use** Supplement, Figure S19

**What each part means** Bar chart, one bar per distinct reported value
(drinks/day), same discrete construction as F33; fractional answers
(e.g. 1 1/4 drinks) are kept and labeled as fractions.

**Healthy look** Right-skewed, with most reports at the lowest counts.

**Anomaly →** A spike at high values raises the same units concern as
caffeine; verify how `alcoholtoday_PM` was coded.

**Precise rules**

- **Same construction as F33.** One bar per distinct reported value on a
  discrete axis, in numeric order; fractional answers are kept and
  labelled as fractions.
- **Unit and column.** Standard drinks per day, from
  `alcoholtoday_PM_NumAlcoholicDrinks_1`.
- **Labels.** Each bar shows its count and its share of the non-missing
  reports.
- **High values** feed `AMOUNT_FLAG` in Step 8; check how the column was
  coded before treating them as real consumption.

**FAQ**

Why is there no bar for zero drinks?

If there is no bar at zero, no record reported zero drinks. A day with
no answer is missing, not zero, and the figure cannot tell a
non-drinking day from a missing one.

Why is the first bar so much taller than the rest?

Most reports are the smallest amount (one drink). The distribution is
right-skewed: many light days, a few heavy ones.

What is a standard drink?

A fixed amount of alcohol used as a unit, so beer, wine and spirits can
be compared. If participants answered in “drinks” without that
definition, treat large values with care.

**Paper caption**

> **Figure S19.** Count of records by reported alcohol consumption
> (standard drinks/day).

#### F35 · Sleep Regularity — Weekday vs Weekend

**File** `research_ready/F35.png` — generated at
`sleep_visualization.R:3165`

**Paper use** Results, Figure 11

**What each part means** Two side-by-side panels — **left = Bedtime,
right = Get-up Time** (bold labels on top) — each a violin + boxplot of
the clock hour split by day type (weekday/weekend, colors).

**Columns used** Bedtime = `time_bed_corrected` (the corrected “went to
bed” timestamp, i.e. `time_bed`); Get-up Time = `time_getup_corrected`
(the corrected “left bed” timestamp, i.e. `time_getup`). Both are
pipeline-produced columns, not raw diary columns. Bedtime hours before
noon are shifted +24, so a y-value above 24 means after midnight
(e.g. 26 = 02:00).

**Healthy look** Weekend bedtimes about 0.5–1 h later and get-up about 1
h later than weekdays; otherwise the shapes are similar — the typical
small weekend shift.

**Anomaly →** Identical weekday and weekend distributions suggest
`day_type` was mis-assigned or dates were stripped; a very large weekend
shift is social jetlag and worth reporting as a finding.

**Precise rules**

- **Which columns.** Bedtime comes from `time_bed_corrected` and get-up
  time from `time_getup_corrected`. Both are corrected timestamps the
  pipeline creates, not raw diary columns.
- **Weekday or weekend.** From the calendar day of the bed timestamp:
  Saturday and Sunday are “Weekend”, Monday to Friday are “Weekday”. A
  bedtime after midnight carries the next day’s date.
- **Hours above 24.** Bedtime hours before noon are shifted by +24, so a
  y value above 24 means after midnight (26 = 02:00).
- **What is drawn.** A violin plus a box for each day type, separately
  for bedtime and get-up time; the black dot is the median.

**FAQ**

Which day does a bedtime at 02:00 belong to?

The day on the bed timestamp. After the pipeline’s midnight handling, a
bedtime at 02:00 on Sunday carries Sunday’s date, so it counts as a
weekend night; Friday night at 01:00 counts as Saturday.

Does Friday night count as a weekend night?

Only if the bedtime is after midnight, because then it carries
Saturday’s date. A Friday bedtime at 23:30 counts as a weekday. This
follows directly from the rule above and is worth remembering when you
compare to other studies.

Why are the y values above 24?

So that a bedtime just after midnight (for example 01:00) sits next to
23:00 instead of at the bottom of the axis. 25 means 01:00.

What size of weekend shift is normal?

A small shift — up to about one hour later at the weekend — is the usual
pattern. A much larger shift is social jetlag and worth reporting as a
finding.

**Paper caption**

> **Figure 11.** Violin plots with boxplots of bedtime and get-up clock
> hours, split by day type (weekday, Monday–Friday; weekend,
> Saturday–Sunday, derived from the corrected bedtime date). A modest (≤
> 1 h) weekend delay is expected; a large shift indicates social jetlag.

#### F36 · Sleep Composition — TIB Breakdown

**File** `research_ready/F36.png` — generated at
`sleep_visualization.R:3218`

**Paper use** Results, Figure 12

**What each part means** Stacked bar of Time in Bed composition; the
figure subtitle defines every abbreviation: TIB = TST (Total Sleep Time
— actually asleep) + SOL (Sleep Onset Latency — falling asleep) + WASO
(Wake After Sleep Onset — awake in the night), as proportions.

**Healthy look** TST is the biggest block (about 80–90% of time in bed);
SOL and WASO are small segments.

**Anomaly →** SOL or WASO taking more than 30% of time in bed means
heavy fragmentation or very long onset latency; a negative leftover
would mean a duration arithmetic bug.

**Precise rules**

- **What the bar is.** The average share of time in bed spent in each of
  three parts: total sleep time (TST), sleep onset latency (SOL) and
  wake after sleep onset (WASO). For each record the three parts are
  divided by their sum, and those shares are then averaged over records.
- **The identity.** `TIB = TST + SOL + WASO`, so the three segments fill
  the whole bar with no leftover; any tiny gap is rounding.
- **Who is included.** Records with all three values and a TST above 0;
  the subtitle gives the number.

**FAQ**

Is this the average of the pooled minutes or the average of per-record
shares?

The average of per-record shares: each record counts equally, whatever
its length. A pooled version (total minutes of each part over all
records) would give longer nights more weight and could differ slightly.

Why are SOL and WASO so small?

In most nights falling asleep and night waking take little of the time
in bed, so TST dominates. A large SOL or WASO segment means
fragmentation or a slow onset for those records.

Why a single bar instead of a pie?

A bar makes it easy to compare the segments side by side, and small
slices stay readable, which a pie would crowd.

**Paper caption**

> **Figure 12.** Stacked bars decomposing time in bed (TIB) into its
> components: total sleep time (TST), sleep onset latency (SOL), and
> wake after sleep onset (WASO), with TIB = TST + SOL + WASO by
> construction. Healthy composition places TST at 80–90% of TIB.

#### F37 · Sleep Metrics Correlation Matrix

**File** `research_ready/F37.png` — generated at
`sleep_visualization.R:3247`

**Paper use** Results, Figure 13

**What each part means** Corrplot upper-triangle of pairwise Pearson
correlations among TST, SOL, WASO, SE, TIB (final corrected data),
coefficient printed in each cell.

| Color                   | Meaning              |
|-------------------------|----------------------|
| Vermillion (orange-red) | Negative correlation |
| Blue                    | Positive correlation |

**Healthy look** The signs match physiology: TST–SE strongly positive,
SOL–SE negative, TST–TIB positive, WASO–SE negative.

**Anomaly →** A wrong sign (for example TST–SE negative) means a metric
definition was altered or units were mixed; a correlation of almost
exactly ±1 between two metrics that are not defined from each other
means they are effectively the same column. (WASO–SE is strongly
negative by construction, because SE is computed from WASO.)

**Precise rules**

- **What each cell is.** The Pearson correlation between two of TST,
  SOL, WASO, SE and TIB, computed on records where all five are present;
  the subtitle gives the number of records.
- **The colours.** Vermillion is negative, blue is positive, and the
  colour gets stronger the closer the value is to −1 or +1. Only the
  upper triangle is shown; the diagonal is always 1.
- **Definitional links.** Some pairs are tied by definition:
  `SE = TST / TIB` and `TIB = TST + SOL + WASO`, so their correlations
  are partly built in.

**FAQ**

Why is the TST–SE correlation high?

SE is defined from TST (SE = TST / TIB), so they share information.
Treat high correlations between definitionally linked metrics as
confirmation that the numbers are consistent, not as a new finding.

WASO and SE are almost −1. Is that suspicious?

No. SE is computed from WASO, so a very strong negative link is built
in. A value close to ±1 is only suspicious between two metrics that are
not derived from each other.

What does a sign that is the opposite of what I expect mean?

A metric definition was altered, or units were mixed (minutes versus
hours, for example). Check the columns feeding that metric before
interpreting the figure.

Does correlation tell me about cause?

No. It only says that two metrics move together in these records. It
cannot say why, and it is computed on the records that have all five
values.

**Paper caption**

> **Figure 13.** Upper-triangle corrplot of pairwise Pearson
> correlations among TST, SOL, WASO, SE, and TIB on the final corrected
> data (vermillion = negative, blue = positive, coefficient per cell).
> Expected signs: TST–SE positive, SOL–SE negative, TST–TIB positive,
> WASO–SE negative.
