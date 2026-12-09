# Validation Methodology

[中文版
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/validation-methodology-zh.md)

This vignette is the full validation walkthrough that appears in
condensed form in the README. It answers, step by step: does the
pipeline harm good data? can it catch known errors? does it fix them
*right*? is it better than doing nothing? does it improve real data? how
noisy is the self-report itself? what does it find in real data? do the
humans agree? do our choices matter?

``` r
library(sleepcleanr)
```

## Terminology

This vignette uses several standard sleep-diary metric abbreviations
throughout, defined once here rather than spelled out at every
occurrence:

- **SOL** — Sleep Onset Latency (minutes from getting into bed to
  falling asleep)
- **WASO** — Wake After Sleep Onset (total minutes awake during the
  night after first falling asleep)
- **TST** — Total Sleep Time
- **TIB** — Time in Bed
- **SE** — Sleep Efficiency (TST / TIB, as a percentage)
- **PSG** — Polysomnography (the sleep-lab gold-standard measurement
  this dataset does not have; see below)
- **EMA** — Ecological Momentary Assessment (the self-report diary
  method this dataset uses instead of PSG)
- **MAD** — Median Absolute Deviation

## Why validation at all

Sleep-diary cleaning has no ground truth: nobody can know for certain
what a participant meant when they typed “10:30” into a duration field.
Testing coverage proves the code does what it was designed to do, but
not that the design is methodologically valid. Our answer is a
multi-step validation chain where each step asks one question, fails in
a different way, and is deliberately independent of the others.

                        VALIDATION CHAIN (9 steps, three tiers)
                        ──────────────────────────────────────────

      SYNTHETIC TIER (ground truth we record ourselves at injection)
      ────────────────────────────────────────────────────────────
      Step 1: Clean-input specificity ─── records altered / false alarms
               (10,000 error-free records + 1,890 control rows; expect ZERO)
                         │
                         ▼
      Step 2: Injected-error benchmark ── pooled recall 0.988 [0.985, 0.991]
               (5,110 injected errors; ground truth recorded at injection)
                         │
                         ▼
      Step 3: Detection vs value-correctness ── flagged vs actually right gap
               (e.g. ampm_swap flagged 1.0 / value-correct 0.565 → routed to human)
                         │
                         ▼
      Step 4: Controls ── no_cleaning 0 / naive_rule 0.657 / pipeline 0.988

      REAL-DATA TIER (13,990 rows, 237 participants, no synthetic standard needed) [[not re-run since 2026-12-09 benchmark change]]
      ────────────────────────────────────────────────────────────
      Step 5: Redundant-channel validation ── corrections move values
               toward self-report: 80/81 (98.8%) improved; 1 bad rule
               found & guarded (v1.4.3)
                         │
                         ▼
      Step 5.5: Bland-Altman (3 analyses) ── SOL ±75-min noise band
               → SOL flags INSIDE NOISE (descriptive, routed to human);
               WASO 3.3× above noise (SAFE)
                         │
                         ▼
      Step 6: Report-only audit ── 0 AUTO_FIX, 1048 FLAG
               (922 window violations, 140 order violations, ...)
                         │
                         ▼
      Step 7: Human co-review agreement ── 64.0% (n=75) / 89.2% (n=37)

      ROBUSTNESS TIER (does the choice matter?)
      ────────────────────────────────────────────────────────────
      Step 8: Multiverse + downstream + seeds ── full grid: adjacent-swap threshold = 47%
               (main curve = AM/PM flip × adjacent swap, 9 specs);
               TST moves −9 to +3 min, SOL sensitive (22.5–58.9 min);
               recall stable 0.988–0.991 across seeds

## Step 1 — Does the pipeline touch clean data? (clean-input specificity)

**What we do.** Two checks. First, generate synthetic data with *no
errors at all* (10,000 records), run the pipeline, and count how many
records it changed. Second, count flags and changes on the 1,890 clean
control rows that sit inside the injected-error benchmark of Step 2.
**The rule.** On clean input the correct answer is zero of both. Any
change is pure iatrogenic damage; any flag is a false alarm.

**Result.** **Records altered: 0 / 9,996** (rule-of-three 95% upper
bound ≈ 0.03%); on the control rows, **false alarm flags: 0 / 1,890**
and **false alarm alterations: 0 / 1,890** (95% upper bound ≈ 0.16%).
The 10,000-record run counts changes only; flags are measured on the
control rows. **Meaning.** The pipeline does no harm to good data.

## Step 2 — Does the pipeline catch known errors? (injected-error benchmark)

**What we do.** Take clean synthetic data, deliberately corrupt it with
known errors — 400 injections per error category for 12 of the 13
categories and 310 for `cross_participant_spike`, 5,110 in all — and
record the true value of each injection *at injection time* (a
ground-truth table). Run the pipeline on the corrupted data. Compare its
output against the ground truth.

**Result.**

| Quantity                        | Value                      |
|---------------------------------|----------------------------|
| Pooled recall (errors detected) | **0.988** \[0.985, 0.991\] |
| Specificity                     | 1.0                        |

Cluster-bootstrap CIs at participant level (1,000 iterations), because
records from the same participant are correlated.

**Meaning.** 98.8% of injected errors are caught — either flagged for a
human or corrected to the true value. A row changed to a wrong value
counts as a miss: 62 of the 5,110 (Step 3). Split three ways, 51.7% were
corrected to the true value, 47.1% were flagged without a correction,
and 1.2% were repaired wrongly. This benchmark is also how we found and
fixed two real bugs that were invisible in logs and by eye (v1.4.1, see
Step 3).

**What this ground truth is — and is not (important).** The ground truth
here is **not** an external gold standard (there is none for free-text
diary entry — nobody can know what a participant meant by “10:30”). It
is a *self-consistent* standard: the error definitions are ours, the
corruption is ours, and we record the true value *at the moment we
corrupt it* — before the pipeline ever runs. The benchmark proves the
pipeline does what *we defined* as cleaning, not that our definition
matches reality. Three mechanisms keep this from being circular:

1.  **The error taxonomy is a three-source union** — errors we have
    observed in real data, errors reported in the literature
    (e.g. SHUTi, RESTING), and errors that are theoretically possible
    but we have never caught. It is deliberately *not* “the errors the
    pipeline already detects”.
2.  **A real-data layer that needs no synthetic standard at all** (Steps
    5–7).
3.  **Closed-loop blind-spot closure**: when a new error type is
    discovered in real data, it is added to the catalog, injected, and
    the benchmark re-run. One concrete closure: `format_no_colon` recall
    0.11 → 1.0 (a blind-spot category, injected and closed by this
    loop). An earlier closure, `sol_window` (SOL longer than the
    bed-to-sleep interval), was later dropped from the benchmark: the
    sleep-time item is when the person tried to sleep (Carney et al.,
    2012), so SOL is not compared with that interval.

## Step 3 — When we fix, do we fix *right*? (detection vs. value-correctness)

**What we do.** Split “caught” into two numbers: **flagged or
corrected** (detection level) and **value-correct** (final value
actually equals the ground truth). The gap between them is where human
review lives.

**Result.** `ampm_swap`: flagged 1.0, value-correct 0.565.
`field_misentry_sol`: flagged 1.0, value-correct 0.14;
`field_misentry_waso`: flagged 1.0, value-correct 0. **Mis-repair rate**
in the current run: **62 / 5,110 (1.2%)**, all in two categories:
`cross_participant_spike` 53/310 and `mmss_confusion` 9/400. Every other
category has none.

**Meaning.** Detection is not the same as guessing a correct value. When
the correct restoration is uncertain (AM/PM flips,
clock-time-in-duration fields), the pipeline flags for a human instead
of guessing — that is the design working. The `field_misentry`
**value-correct gap** is the *fixed* state of a bug the benchmark
caught: pre-v1.4.1, 95.8% of these entries were silently “repaired” to
wrong but plausible values; now 0% are — most go to human review, and
some SOL entries (14%) are corrected to the true value.

**The silent-misrepair bug and its fix.** An initial synthetic benchmark
(2026-08-12, pre-patch) injected 400 field-misentry errors into each of
the SOL and WASO fields and ran the then-current pipeline. The results
showed pervasive silent misrepair: **field_misentry_sol** was silently
misrepaired in 383/400 cases (95.8%); **field_misentry_waso** in 384/400
(96.0%). Only 4.2% (SOL) and 3.0% (WASO) were caught or corrected at all
— the worst failure mode for a data-cleaning pipeline.

The fix (commit `5dd0e27`, 2026-08-12, Part A4 in
`checkforerrors_processing.R`) added a targeted check that flags
suspicious clock-time-shaped duration entries for human review instead
of silently accepting a reinterpreted value. However, the synthetic
benchmark result files committed to the repository one hour after the
patch (commit `18c3ed1`) were the *pre-patch* run that originally
discovered the bug — not a post-patch re-run. A “Patch verification”
table in the project documentation cited post-patch numbers (SOL 95.8% →
3.5% misrepaired; WASO 95.8% → 0%) but those figures were hand-derived
from an ad-hoc check, not from a regenerated benchmark CSV; no
post-patch CSV existed in the repository.

We re-ran the full benchmark end-to-end on 2026-09-02 against the
currently installed `sleepcleanr` 1.4.5 (Part A4 patch included) — full
`corrupted_enrichment.rds` (n=7,000, all 14 injected error categories
plus the clean control (15 in the catalog count), participant-clustered
injection), evaluated with `evaluate_detection.R` (v4) against the
current `ground_truth_enrichment.csv`. This produced the first real
post-patch numbers for this finding. The table shows the current run
(benchmark re-run 2026-12-09, 13 injected categories):

|  | field_misentry_sol | field_misentry_waso |
|----|----|----|
| **CORRECT** (auto-fixed to the true value) | 56/400 (14.0%) | 0/400 (0%) |
| **FLAGGED_UNRESOLVED** (caught, routed to human review) | 344/400 (86.0%) | 400/400 (100%) |
| **MISREPAIRED** (silently wrong) | **0/400 (0%)** | **0/400 (0%)** |

The silent-misrepair bug is **fully closed** for both fields — 0%
misrepaired, actually stronger than the earlier hand-derived claim of a
3.5% residual for SOL (that residual does not reproduce on the current
code; not further investigated, but noted as an open thread rather than
claiming certainty about why).

**Important nuance:** the pipeline now routes most field-misentry cases
to human review (FLAGGED_UNRESOLVED: 86.0% SOL, 100% WASO). Only 14.0%
(SOL) and 0% (WASO) are auto-corrected to the correct value (CORRECT).
The previously cited “96.5% caught” figure conflated auto-correction
with human-review routing; the pipeline’s real effect is converting a
silent wrong answer into a **human-review flag**, not an automatic fix.
Both are legitimate, safe outcomes — neither delivers a wrong value
silently — but they are different claims and should be reported
separately.

## Step 4 — Is the pipeline better than doing nothing? (controls)

**What we do.** Compare three conditions on the same corrupted data: no
cleaning at all, a simple structural rule, and the full pipeline. The
simple rule flags a row when a duration is not a number or is over 720
minutes, when a clock time cannot be read, or when the four times are
out of order. The no-cleaning condition is the floor (what the study
team gets if they skip cleaning entirely); the naive rule is the
“someone wrote a quick script” baseline; the pipeline is the full
design. The gap between naive and pipeline is the *incremental* value of
the rule families — the number that justifies the design’s complexity.

**Result.** no_cleaning **0** / naive_rule **0.657** / pipeline
**0.988**. **Meaning.** Raw strings give zero detection; the simple rule
catches 66%; the full pipeline 98.8%. Neither the simple rule nor the
pipeline flagged a single control row. The +33 points over naive is the
value the rule families add.

## Step 5 — Do corrections make real data *better*? (redundant-channel, no synthetic standard)

**What we do.** Real diaries measure sleep-onset latency two independent
ways: self-reported duration, and derived from timestamps. The
pipeline’s own Step 4 (timestamp sequence normalisation), which makes
these corrections, never reads the duration columns (verified by source
inspection), so comparing the two after correction is non-circular. Run
on real production data (13,990 rows) — no injection needed.

**Result.** `bed_sleep_swap_3h` 39/39 improved (100% \[91–100%\]);
`sleep_reduce_12h_loop` 39/39; all bed/sleep-relevant corrections 80/81
(98.8%). This step also surfaced a *negative* rule,
`sleep_awake_swap_3h`: in the first analysis (August 2026) 7 of its 10
rows worsened (p = 0.036), and the whole set read 81/88 (92%). It was
**diagnosed and fixed in v1.4.3** with a `bed <= awake` guard.
Recomputed on the current pipeline with
`validation/redundant_channel_check.R` (2026-10-01): that rule now
applies to 3 rows with a self-report (2 improved, 1 worsened), the other
two rules are unchanged, and all three together read 80/81. The counts
differ because the pipeline changed, not because the comparison did.
\[\[not re-run since 2026-12-09 benchmark change\]\]

**Meaning.** Corrections move values toward self-report 99% of the time
(80/81), on real data, with a redundant-channel yardstick that needs no
synthetic standard. The one bad rule was found *by this step* and
guarded. \[\[not re-run since 2026-12-09 benchmark change\]\]

## Step 5.5 — How noisy is the self-report itself? (Bland-Altman, three analyses)

**What we do.** Ask a different question from Step 5: not “do
corrections improve values?” but “how much do the two self-report
measures of the same construct disagree in the first place?” This is
*measurement characterization* — it quantifies the noise floor that any
threshold must be judged against. Three analyses, all from
[`bland_altman()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/bland_altman.md)
on real data (13,990 rows):

| \# | Analysis | Inputs (reported vs computed) | Output |
|----|----|----|----|
| A1 | **SOL Bland-Altman** | self-reported SOL vs computed SOL | bias, **95% limits of agreement**, half-width, % outside, proportional-bias p |
| A2 | **WASO Bland-Altman** | self-reported WASO vs computed WASO | same as A1 |
| A3 | **Threshold vs noise ratio** | each flag threshold ÷ its metric’s **limits of agreement half-width** | per-threshold verdict: CONSERVATIVE / SAFE / BORDERLINE / INSIDE NOISE |

**Result.** \[\[not re-run since 2026-12-09 benchmark change\]\]

|  | Bias | **Limits of agreement half-width** | Threshold | Ratio | Verdict |
|----|----|----|----|----|----|
| A1 SOL | +13.2 min | **74.4 min** | excessive 120 min | 1.61 | ⚠️ INSIDE NOISE |
| A1 SOL | — | 74.4 min | high severity 60 min | 0.81 | ⚠️⚠️ INSIDE NOISE |
| A2 WASO | small | **27.3 min** | high severity 90 min | 3.29 | ✅ SAFE |
| A3 | — | — | SE poor (70%) | — | N/A (no self-report pair) |
| A3 | — | — | TST/TIB ratio | — | N/A (no self-report pair) |

**What this means (read carefully — this is a finding, not a bug).**
\[\[not re-run since 2026-12-09 benchmark change\]\]

1.  Computed and reported SOL differ by up to **±75 min** — a quantified
    perception-bias estimate, and a publishable finding on its own.
2.  SOL flag thresholds (60/120 min) sit **inside** that noise band, so
    a “high SOL” flag cannot distinguish a real long SOL from ordinary
    reporting disagreement. This does **not** corrupt data:
    `flag_severity` is a descriptive column that feeds no correction
    path (verified in code). SOL flags are therefore **descriptive
    indicators routed to human review**, not automated error signals.
3.  WASO thresholds clear the noise floor by **3.3×** — safe.
4.  SE and TST/TIB have no self-report counterpart, so they cannot be
    Bland-Altman validated; stated explicitly rather than implied.
5.  **Limits of agreement bound *consistency*, never *accuracy*** — do
    not cite them as criterion validity (that would require actigraphy /
    **polysomnography (PSG, sleep-lab gold standard)**, which this
    **ecological momentary assessment (EMA)-only** dataset lacks).

## Step 6 — What does the pipeline find in real data? (audit, 13,990 rows)

**What we do.** Run the pipeline in report-only mode over all 13,990
real records; count what each rule family flags. No data is changed.

**Result.** 0 AUTO_FIX, 1048 FLAG — of which **922 logical-window
violations** (self-reported SOL longer than the bed→sleep window, max
225 min), 140 temporal order violations, 1 redundancy-confirmed
worsening (the known boundary case, independently reproduced from the
work log), 1 cross-day spike, 0 unmapped correction notes (all 14,338
notes map to known mechanisms). \[\[not re-run since 2026-12-09
benchmark change\]\]

**Meaning.** The pipeline finds real, previously unknown problems in our
data (922!) without changing a single value. This is the layer the
synthetic benchmark cannot provide: synthetic proves *detection
ability*, this proves *real-world prevalence*. Script:
`audit_review_queue_m1_m7.R`; output `audit_m1_m7_decision.csv`. \[\[not
re-run since 2026-12-09 benchmark change\]\]

## Step 7 — Do the humans agree? (co-review agreement)

**What we do.** Two researchers jointly reviewed every record the
pipeline flagged. Report the proportion agreed on the spot vs. requiring
discussion.

**Result.** Flagged temporal errors: **64.0%** immediate agreement (n =
75), 36.0% required discussion. Statistically atypical records:
**89.2%** (n = 37), 10.8% required discussion. The two tracks are
independent and not additive; the flagged set grew 47 → 75 as detection
rules strengthened. \[\[not re-run since 2026-12-09 benchmark change\]\]

**Meaning.** Reported as **co-review agreement**, not inter-rater
reliability / Cohen’s κ — the review was collaborative (one shared
worksheet), so the independent label sets κ requires never existed.
Higher agreement on atypical cases than on corrections is consistent
with task difficulty: judging whether a record is unusual is easier than
deciding exactly how to fix it.

## Step 8 — Do our choices matter? (multiverse, downstream sensitivity, seeds)

**Why we ask this.** Every threshold and rule choice in the pipeline is
a judgment call: the 12-hour AM/PM flip trigger, the 3-hour
adjacent-swap window, the spike cutoff (at least 5 MADs from the
person’s median and at least 4× that median), the SOL/SE/WASO flag
thresholds, the 6-minute verification tolerance. A cleaning pipeline
whose *answers* depend heavily on which of these reasonable values we
picked is not trustworthy — the cleaning would be manufacturing its own
conclusions. This step measures how much the results and the downstream
metrics move when we vary those choices across a specification grid.

**What we do.** Three analyses, in increasing order of scope:

1.  **Multiverse analysis (specification curve).** Define the cleaning
    choices that are genuinely open, six config thresholds with three
    levels each: D1 AM/PM flip trigger (11 / 12 / 13 h), D2
    adjacent-swap window (1 / 3 / 6 h), D3 SOL excessive (90 / 120 / 180
    min), D4 poor SE (60 / 70 / 80%), D5 WASO excessive (1.0 / 1.5 / 2.0
    h), D6 TST/TIB minimum (0.4 / 0.5 / 0.6). There are no discrete
    branches in the grid. Hard constraints are excluded (those are
    logic, not choice). Screen with **one-at-a-time** runs, then a full
    factorial grid; each spec runs the real pipeline and records the
    same outputs. Two output contracts: a **specification curve**
    (Simonsohn-style plot of the metric across all specs) and a
    **variance decomposition** (how much of the variation each dimension
    explains). Script: `validation/synthetic/multiverse.R`; results in
    `results/multiverse/`.
2.  **Downstream sensitivity.** The same grid, on the same synthetic
    benchmark data (7,000 rows), but measuring *deliverable* quantities:
    mean TST, mean SOL, and analyzable n (records that survive the
    cleaning decisions).
3.  **Seed sensitivity.** Regenerate the whole benchmark under different
    random seeds and confirm the headline numbers do not move.

**Result.**

*Multiverse — which choice dominates?* (re-run 2026-12-09)

| Dimension                    | Share of variation |
|------------------------------|--------------------|
| Adjacent-swap threshold (D2) | **47%**            |
| AM/PM flip trigger (D1)      | 6%                 |
| residual                     | 48%                |

D3–D6 did not move any downstream quantity in the one-at-a-time screen,
so the full grid crosses D1 and D2 only. The main specification curve
uses the dimensions that survive one-at-a-time screening under every
seed tried. In the 2026-12-09 re-run both seeds (20260817 and 20260915)
keep AM/PM flip + adjacent swap, so the *main* curve is the full **AM/PM
flip × adjacent swap** grid (9 specs; `spec_curve.csv` equals
`spec_curve_full.csv`). In the 1.9.0 run seed 20260915 kept AM/PM flip
only, so the main curve then had 3 specs; the adjacent-swap threshold
sits near the 5-min / 1% survival edge.

*Downstream — do the delivered metrics move?* (main specification curve,
9 specs, re-run 2026-12-09)

| Quantity       | Base spec | Across specs                                  |
|----------------|-----------|-----------------------------------------------|
| mean TST (h)   | 7.77      | \[7.62, 7.82\] — fairly stable (−9 to +3 min) |
| mean SOL (min) | 31.2      | \[22.5, 58.9\] — **sensitive**                |
| analyzable n   | 5,834     | \[5,556, 5,916\]                              |

Mean SOL moves because the AM/PM flip trigger changes which synthetic
rows count as errors (889, 979 and 1,246 at 11, 12 and 13 h), not
because of perception bias. Mean TST is lower than in the 1.9.0 run
(8.06 h) because TST now subtracts the reported SOL (Carney et al.,
2012), and fewer rows are analyzable because TST is missing when SOL is
missing or untrusted.

*Decision-relevant deltas on real data (branch 1 / branch 2):* branch 1
(whether SOL is added to sleep onset when computing TST) moves mean TST
by **29.0 min**; branch 2 (WASO trust gate variant) moves analyzable n
by **103 records** (1,131 before WASO counted as 0 after zero reported
awakenings). These are not errors — they are the honest range of what a
*different reasonable* decision produces. (Re-delivered output of
2026-12-09.) \[\[branch 1 no longer matches the current TST definition:
TST already subtracts SOL, and the column it subtracts is the
bedtime-to-sleep interval; decide what it should compare\]\]

*Seeds* (re-run 2026-12-09): pooled recall stable at 0.988–0.991 across
4 seeds, control **false alarm rate 0** in all; the one family that
wobbles (0.829–0.867) is the known-weak `cross_participant_spike` —
already disclosed as audit-only below.

**Meaning.** Three separate questions, three clear answers: (1) *which
decision matters most?* — the adjacent-swap threshold dominates the grid
at 47% of variation, so it is a documented sensitivity warning (its
largest effect: −9 min mean TST at a 6-h swap threshold with a 13-h flip
trigger); (2) *which conclusions are robust?* — TST mostly (−9 to +3 min
across the 9 specs), SOL no (23–59 min), because the flip trigger
changes which rows count as errors; (3) *are the numbers reproducible?*
— yes across seeds (recall 0.988–0.991, **false alarm rate 0**), with
the single known-weak family disclosed rather than hidden.

## Honest caveats (read before using any number)

1.  **`cross_participant_spike` is the weakest family** — flagged
    0.829–0.867 across seeds, value-correct 0 *by design* (it is
    audit-only: a single-day spike may be a real event — illness, shift
    work — so it flags for a human and never auto-fixes). In the main
    run 257 of 310 injected spikes were flagged; the other 53 ended with
    a wrong value and no flag, and count as misses.
2.  **SOL flag thresholds sit inside the ±75-min Bland-Altman noise
    band** of self-reported SOL — SOL flags are descriptive indicators
    routed to human review, not automated error signals (verified in
    code: `flag_severity` feeds no correction path). WASO thresholds
    clear the noise floor by 3.3×. \[\[not re-run since 2026-12-09
    benchmark change\]\]
3.  **Ablation recall uses a flag-based definition** (auto-corrected
    records never enter the flag queue, so disabling a fixing rule
    inflates the flag count) — the ablation table is reported as
    supplementary with a footnote; the primary evidence is the
    multiverse variance decomposition.

## Validation map

    SYNTHETIC TIER (ground truth)
    ──────────────────────────────
    Step 1  Clean-input specificity ── 10k clean records → 0 changes/flags
    Step 2  Injected-error benchmark ── detection recall 0.988 [0.985, 0.991]
    Step 3  Detection vs correctness ── L1 vs L3 gap → routes to human
    Step 4  Controls ── no_cleaning 0 / naive_rule 0.657 / pipeline 0.988

    REAL-DATA TIER (13,990 rows, 237 participants) [[not re-run since 2026-12-09 benchmark change]]
    ──────────────────────────────
    Step 5  Redundant-channel ── 80/81 corrections improve (98.8%)
    Step 5.5  Bland-Altman ── SOL ±75-min noise band; WASO 3.3× above noise
    Step 6  Report-only audit (v1.4.5) ── 0 AUTO_FIX, 1,048 FLAG
    Step 7  Human co-review ── 64–89% agreement

    ROBUSTNESS TIER
    ──────────────────────────────
    Step 8  Multiverse + seeds ── recall stable 0.988–0.991

> **Validation statistics source:** All validation statistics above
> (recall 0.988, 98.8% of corrections improved (80/81) \[\[not re-run
> since 2026-12-09 benchmark change\]\], no wrong value for clock times
> typed into SOL/WASO, etc.) are derived from benchmarks run against
> `sleepcleanr` as of the v1.4.5 audit, except where a line says
> otherwise. The synthetic benchmark
> (`validation/synthetic/results/detection_outcomes_v4_current.csv`,
> 5,110 injected rows) regenerates from fixed seeds and can be re-run on
> the current code: on 2026-12-09 it was re-run with 13 injected
> categories (`sol_window_contradiction` dropped); the prevalence grid,
> seed and multiverse results were also re-run; the threshold sweep was
> not, and the real-data branches of the downstream check still use the
> 2026-12-03 output; the real-data audit (13,990 rows) cannot be re-run
> without the study data. These statistics supersede any earlier
> pre-patch numbers. See `VALIDATION_REPORT.md` and
> `validation/synthetic/SYNTHETIC_BENCHMARK_RESULTS.md` for the full
> evidence package.
