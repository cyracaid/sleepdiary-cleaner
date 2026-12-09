# Testing Coverage

[中文版
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/testing-coverage-zh.md)

The package has 334 testthat tests (`test_that()` blocks, about 790
expectations) across 56 test files (counted 2026-12-04), all exercising
software correctness — does the code do what it was designed to do — as
distinct from methodological validity, which is covered in the
validation-methodology vignette.

``` r
library(sleepcleanr)
```

## Terminology

Sleep-diary metric abbreviations referenced in the coverage table below:
**SOL** (Sleep Onset Latency), **SE** (Sleep Efficiency), **TST** (Total
Sleep Time), **TIB** (Time in Bed). **CI** below means continuous
integration (automated testing on every commit).

## Test files and coverage

Selected test files (not all 56). The first group covers the core
cleaning logic; the second covers the functions and files a user works
with directly.

| Test File | Coverage |
|----|----|
| `test-normalize.R` | AM/PM correction, minor order errors, midnight crossing, edge cases |
| `test-interval.R` | Colon-format edge cases in duration parsing |
| `test-pipeline.R` | End-to-end run on synthetic data, config loading, column adaptation |
| `test-sleep-diary.R` | S3 construction, validation, coercion, generics, step-contract assertion, provenance |
| `test-flag-standards.R` | Flag evaluators for field misentry, data category, duration extreme, flag severity, checkforerrors; step-ledger logging |
| `test-correction-engine.R` | Every classification outcome (order/bed-sleep/awake-getup/24h errors, equal-time, unusual, skipped-NA, multiple errors, suspicious-latency flags) |
| `test-classification-thresholds.R` | Boundary behavior at every classification threshold (7h error, 3h/15h unusual, suspicious-latency) |
| `test-auto-detection-thresholds.R` | SOL/SE/TST-TIB boundary behavior for the Step 8 auto-detection flags |
| `test-finalize-columns.R` | Dictionary ↔︎ delivered-column consistency, A/B join key uniqueness, unit transforms, reserved-column pass-through, export guard, missing/optional-column handling |
| `test-nonfinite-guards.R` | NA/Inf handling in duration and flag-severity evaluators (regression tests for two real bugs) |
| `test-config-data.R` | Config file loading (RDS/CSV, legacy keys, column mapping, friendly error messages) |
| `test-script-copies-in-sync.R` | `inst/scripts/` ships the cleaning scripts, no root-level duplicate of them reappears (the root copies were removed on 2026-08-17), and the sleep-efficiency denominator guard is present |
| `test-generated-docs-in-sync.R` | The AUTO regions in `SKILL.md` (facts) and `README.md` (architecture table) match what `tools/render_docs.R` derives; the step ids in `inst/steps.yaml` match the step markers in [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md) |
| `test-global-leakage.R` | Pipeline internals never leak into the global environment between runs (regression guard for the step-script handoff) |
| `test-internalised-in-sync.R` | `R/` package wrappers and the `inst/scripts/` step scripts stay in sync (dual-maintenance regression gate) |
| `test-smoke-legacy-entry.R` | Legacy `00_MAIN_entry.R` auto-run path (different code path from [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)) executes end-to-end in a sandbox subprocess |

Newer files for user-facing functions and files:

| Test File | Coverage |
|----|----|
| `test-clean-sleep-diary.R` | Data-first API [`clean_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/clean_sleep_diary.md); column auto-guessing records each decision |
| `test-validate-schema.R` | Input schema check: clear failure on missing required columns, config-mapped names accepted, type checks |
| `test-golden-pipeline.R` | Bundled synthetic fixture run in a sandbox; delivered tables compared cell for cell with `tests/testthat/golden/` |
| `test-smoke-public-api.R` | Every exported helper runs on a minimal input and returns its documented shape |
| `test-duration-clock-rule.R` | Step 6.5 clock-time rule for SOL/WASO text the parser reinterpreted |
| `test-manual-read.R` | Manual CSVs read the same in every locale (UTF-8 BOM removed) and never silently shortened |
| `test-manual-instructions.R` | Manual-file instructions the engine cannot read are reported (console and `review_status.csv`), not skipped |
| `test-review-progress.R` | Review-worksheet annotation and review-state counts |
| `test-review-status-table.R` | `review_status.csv`: every row gets one explicit status, none dropped |
| `test-sync-human-review-status.R` | [`sync_human_review_status()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/sync_human_review_status.md) on a synthetic CSV; resolution rules |
| `test-human-review.R` | Human-review outcomes (e.g. `reasonable_unusual`) reach the delivered data |
| `test-effective-rules.R` | The rule list printed at the start of a run (and written to `output/effective_rules.csv`): every rule with its value, default and source |
| `test-cleaning-report.R` | Generated description states only counts present in the results; clear error when there are none |

## How to run the tests

``` r
# Installed-package mode (fast, tests the built package):
testthat::test_package("sleepcleanr")

# Source-development mode (tests the working tree; use this when editing
# code — test_dir() alone does NOT load the package, so load it first):
pkgload::load_all(".")
testthat::test_dir("tests/testthat")

# Preferred dev workflow (loads source + runs tests in one call, needs
# devtools installed):
devtools::test()
```

Full package check (documentation, examples, and the tests above,
including the sync tests):

``` r
devtools::check()   # needs devtools; equivalently: R CMD check sleepcleanr_*.tar.gz
```

`devtools` is a development-only tool — it is intentionally **not** a
dependency of the package (not in `DESCRIPTION`), so it is never
required to install or run sleepcleanr itself.

`devtools::check()` / `R CMD check` runs only `tests/testthat/`; it does
not run the standalone `verify_*.R` scripts. CI runs those in a separate
step (`.github/workflows/R-CMD-check.yaml`, “Structural verification”):

``` sh
Rscript verify_finalize_columns.R
Rscript verify_reference_fidelity.R --strict
Rscript verify_delivery_wiring.R --dir output
```

`verify_v1_3_snapshot.R` is not in CI because it needs the configured
real input data.

## Snapshot verification

Snapshot verification (`inst/verification/`, `verify_v1_3_snapshot.R`)
confirms the current S3 pipeline chain produces byte-identical output to
the legacy pipeline path on real data. `verify_reference_fidelity.R`
separately pins each of the 8 core metric formulas against a documented
baseline (`--strict` mode is CI-wired).
