## Package summary

`sleepcleanr` is a reproducible R pipeline for cleaning intensive-longitudinal
sleep diary data collected by ecological momentary assessment. It parses raw timestamp columns, detects and corrects
temporal and duration errors through a documented human-in-the-loop workflow
(with an audit ledger recording every disposition decision), computes standard
sleep metrics (TST, SOL, WASO, SE), and generates diagnostic and
research-ready figures. All study-specific mappings are configured via YAML,
so new studies can be added without code changes. Developed for the Stanford
Psychophysiology Laboratory's intensive-longitudinal sleep study
(github.com/stanford-sber). Formerly named `splsleep`; renamed to
`sleepcleanr` in this version. This is the package's first CRAN submission
that reaches human review. An earlier tarball (1.4.4, 2026-08-25) was stopped by
the automatic incoming pre-tests (Debian ERROR: `CCTZ: Unrecognized output
timezone "US/Pacific"`, plus NOTEs). The timezone is now the canonical
`America/Los_Angeles`; no resubmission was made between 1.4.4 and this one.

## Test environments

- Local: macOS (darwin), R 4.6.0 (2026-04-24), `R CMD check`
  - Manual (PDF) build passes (TinyTeX/TeX available locally).
  - Test suite under `R CMD check` (2026-12-17, version 1.11.0): 1076 testthat
    expectations pass, 0 fail, 9 warnings, 23 skipped. The skips are by design:
    6 are `skip_on_cran()`, and 17 need repository files that are not part of
    the installed package (`tools/`, `THRESHOLDS.md`, `config_template.yaml`,
    package sources) or real study deliverables, which are not in the tarball.
    The 9 warnings are warnings the package raises on purpose while tests run
    (missing optional columns such as `waso_count`; `git rev-parse` returning
    status 128 where there is no git repository).
- GitHub Actions on the same commit family (all green on 2026-12-16):
  - `R CMD check --as-cran` (offline incoming-feasibility): ubuntu-latest
  - `R CMD check`: ubuntu-latest, windows-latest, macos-latest
  - `R CMD check`: ubuntu-latest, R 4.4 (the declared minimum,
    `Depends: R (>= 4.4)`)

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

`R CMD check --as-cran` on the 1.11.0 source tarball (1.38 MB) with vignettes
and the PDF manual built: R 4.6.0 (2026-04-24), macOS (aarch64-apple-darwin23).
Status: 2 NOTEs. One is the expected "New submission" NOTE from
`checking CRAN incoming feasibility`. The other is
`checking HTML version of manual ... NOTE`: "Skipping checking HTML validation:
'tidy' doesn't look like recent enough HTML Tidy", which comes from the local
machine's HTML Tidy, not from the package.

Other platforms (1.11.0 sources, 2026-12-16):

- win-builder, R Under development (2026-12-15 r91103 ucrt), 1.11.0 tarball
  checked 2026-12-16 16:33 UTC: Status: 1 NOTE, from
  `checking CRAN incoming feasibility`. It lists "New submission" and
  "Possibly misspelled words in DESCRIPTION: EMA (2:14)", the acronym in the
  former Title `Sleep EMA Diary Data Cleaning Pipeline`. The Title now reads
  `Sleep Diary Data Cleaning for Ecological Momentary Assessment`, and
  DESCRIPTION no longer contains the acronym. An earlier win-builder run also
  listed relative links in README.md to files that are not in the tarball;
  those links now point to the GitHub repository, and the 16:33 UTC run no
  longer lists them. Examples, tests, vignettes and the PDF manual all pass.
- Debian GNU/Linux (rocker/r-devel image, R 4.6.2), `R CMD check --as-cran`:
  0 errors | 0 warnings; the one NOTE (a global-variable binding in
  `calculate_sleep_time_vars_end`) is fixed in this version.

The check outputs present in earlier drafts are resolved in this version:

- `checking for portable file names ... WARNING` came from a paper workspace
  directory that was not listed in `.Rbuildignore`. It is excluded from the
  build now; the source tarball shrank from 2.0 MB to 0.83 MB.
- `checking for code/documentation mismatches ... WARNING` came from two
  `man/*.Rd` pages that had not been regenerated after their argument defaults
  changed (`figure12_step_flag_table(filename = )`, `resolve_data_tag(ask = )`).
  Both now match the code.
- The earlier "assignments to the global environment" NOTE is gone; see below.

## Notes for the reviewer

- The package does not write into the global environment. Run state lives in a
  package-private environment (`R/state.R`), and `test-no-globalenv.R` asserts
  that a run leaves `.GlobalEnv` identical. `run_pipeline(export_env = )` copies
  results outward only when that argument is supplied (default `NULL`). The two
  `get0(..., envir = globalenv())` calls in `R/state.R` are read-only fallbacks
  that let the legacy `source()`-based entry point see objects the user created
  by hand; nothing is assigned there. The supported S3 interface
  (`run_pipeline()` and the `step_*()` chain) does not read the global
  environment at all.
- Real study data are not bundled. All examples, tests and vignettes run
  against the synthetic fixture in `inst/extdata/`. Real-data files are excluded
  twice over: `.gitignore` keeps them out of version control and `.Rbuildignore`
  keeps them out of the tarball. Every tarball built for this submission was
  checked to contain only `DESCRIPTION`, `LICENSE`, `NAMESPACE`, `README.md`,
  and the `R/`, `man/`, `inst/`, `tests/`, `vignettes/` trees.
- A previous submission failed `checking tests` on the Debian (R-devel)
  pre-test with `CCTZ: Unrecognized output timezone: "US/Pacific"`. The
  legacy `US/Pacific` alias is not recognized by lubridate's CCTZ on
  Debian; it has been replaced with the canonical `America/Los_Angeles`
  in `R/timestamp_parse.R` and the legacy `inst/scripts/process_timestamp_
  emadatarelease_cyra.R` copy. No other timezone aliases remain.

## Reverse dependencies

No reverse dependencies (new submission).
