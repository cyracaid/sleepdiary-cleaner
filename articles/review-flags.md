# Flags, Terminology and the Review Workflow

[中文版
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/review-flags-zh.md)

## Flag System & Human Review Workflow

sleepcleanr uses a structured flag system to route records through the
human-in-the-loop review process. Every record can carry multiple flags;
flags are **additive** (a record may carry several simultaneously) and
**never silently cleared** — they persist until explicitly resolved by
human action.

| Flag / Column | Trigger | Meaning | Resolution |
|----|----|----|----|
| `needs_review_flag` | Any detection rule fires | Record needs human attention | Human reviews → sets `manually_corrected=TRUE` OR `human_metric_review_status=confirmed_not_error_do_not_correct` |
| `auto_error_desc` | Auto-detection logic | Machine-readable description of why flagged | Reference for human reviewer |
| `error_type` / `unusual_type` | Step 5 classification | Which Step 5 rule put the record on a review list. `error_type`: `sleep_awake_equal_error`, `order_error`, `bed_sleep_diff_error`, `awake_getup_diff_error`, `sleep_awake_24h_error`. `unusual_type`: `multiple_suspicious`, `sleep_awake_suspicious`, `bed_sleep_suspicious`, `awake_getup_suspicious` | Informs reviewer; drawn in F06 (temporal part) and F11 |
| `manually_corrected` | A row in a manual correction file was applied | Record was explicitly fixed by a person | Set to `TRUE` by [`step_apply_corrections()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/step_apply_corrections.md) (Step 6: error and unusual files) or by the Step 6.5 appliers (nap/exercise and sleep-metric duration files) |
| `human_metric_review_status` | Human metric review decision | `confirmed_not_error_do_not_correct` = reviewed & confirmed correct | Set by `apply_metric_review_acceptances.R` / `apply_metric_review_acceptances()` |
| `human_metric_review_note` | Reviewer’s free-text note | Context for future auditors | Free text |
| `correction_type` | Applied correction type | e.g., `bed_sleep_swap_3h`, `sleep_reduce_12h_loop` | Populated by correction engine |

**Flag lifecycle:**

    Record flagged (needs_review_flag=TRUE)
        ↓ Human reviews
        ├── Confirmed error → row in a manual correction file → step_apply_corrections() (Step 6) → manually_corrected=TRUE
        ├── Confirmed OK → human_metric_review_status="confirmed_not_error_do_not_correct"
        └── Deferred / unsure → needs_review_flag remains TRUE

**Key design principles:**

1.  **Flags are never silently cleared** — a flag persists until
    explicit human action (`manually_corrected=TRUE` or
    `human_metric_review_status=confirmed_not_error_do_not_correct`).
2.  **Flags are additive** — a record can carry multiple flags
    simultaneously (e.g., TIMESTAMP + DURATION + SELF_REPORTED).
3.  **Resolution is explicit** — a flag is “resolved” only by setting
    `manually_corrected=TRUE` or
    `human_metric_review_status=confirmed_not_error_do_not_correct`;
    there is no implicit “auto-resolve”.
4.  **Flags persist in outputs** — the working data keep every flag for
    audit. The delivered datasets carry them in summary form: Dataset A
    has `human_review` (`waiting` = still flagged and not accepted),
    `record_status`, `error_type`, `unusual_type` and `has_correction`;
    Dataset B has `has_correction`, `correction_type` and
    `audit_disposition`. `needs_review_flag` itself is in neither.

**Current flag categories** (from `checkforerrors_processing.R` and
METHODS Stage 7):

| Category | Sub-types | Meaning |
|----|----|----|
| **TIMESTAMP** | Sequence/range violations (bed/sleep/awake/getup times) | e.g., hour\>23, malformed colon, inverted sequences |
| **DURATION** | Interval/format errors (SOL, WASO) | e.g., MM:SS vs HH:MM confusion, plausibility violations |
| **AMOUNT** | Substance input anomalies | negative, excessive digits, filler codes (888/999) |
| **SELF_REPORTED** | SOL/WASO vs timestamp-window mismatch | SOL \> bed→sleep window, SE\>100%, etc. |

**Historical flag statistics (v1.4.5 report-only audit, 13,990 rows; the
current review queue is in “Evidence at a glance” in the README, and
each run prints its own):** 1,048 records flagged (7.5%); 0 AUTO_FIX; 0
silent corrections. Breakdown: 922 TIMESTAMP (window violations), 140
DURATION (order violations), 1 SELF_REPORTED (extreme), 1
redundancy-confirmed worsening. See `VALIDATION_REPORT.md` for full
breakdown.

## Terminology

| Term | Meaning |
|----|----|
| **Detection recall (L1)** | Share of injected errors for which the pipeline *acted* (flagged or corrected) |
| **Correction-level recall (L3)** | Share of injected errors for which the pipeline recovered the *correct value* |
| **FCR** | False-correction rate: clean records that were altered |
| **FAR** | False-alarm rate: clean records that were flagged |
| **SPEC** | Specificity (clean records left untouched) |
| **M1 / M4 / M5** | Real-data audit rules: M1 order violations, M4 bed→sleep window violations, M5 silent-worsening candidates |
| **AUTO_FIX** | A change applied automatically, with no human review |

## Sync Human Review Status

sleepcleanr provides a utility to synchronize human review status fields
in the metric review acceptance CSV file.

### `sync_human_review_status()`

Automatically synchronizes review status fields in
`manual_metric_review_acceptances.csv` based on human review traces.

``` r
library(sleepcleanr)
sync_human_review_status("manual_metric_review_acceptances.csv")
```

**What it does:**

1.  **Reads the file.** It needs `human_metric_review_note` (without it
    the function warns and does nothing) and `review_resolution`,
    `resolved_at`, `resolved_by` (without them it stops with an error;
    add them, empty). `inst/extdata/stub_metric_accept.csv` has all
    four.

2.  **Detects human review traces:** a non-empty
    `human_metric_review_note`, `resolved_at` or `resolved_by`.

3.  **Fills only blanks.** A value a person wrote is kept.

**Resolution logic** (per column, first rule that applies):

| Column | Rule |
|----|----|
| `review_resolution` | kept if filled and not `legacy`; else `"flagged_unresolved"` if the row has traces; else `"legacy"` |
| `resolved_at` | kept if filled; else today’s date if `review_resolution` is `corrected`; else empty |
| `resolved_by` | kept if filled and not `pending`; else `"system"` if `corrected`; `"legacy"` if `legacy`; else `"pending"` |

The function never writes `corrected` itself; a person writes it in
`review_resolution` when the review is finished. With `overwrite = TRUE`
(the default) the file is written back; with `FALSE` the result is only
returned.

**Output:**

    [INFO] Synced <n> rows: <n> corrected, <n> flagged, <n> legacy

**Running it:**
[`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)
does not call this function; run it by hand after you edit the review
CSV.
