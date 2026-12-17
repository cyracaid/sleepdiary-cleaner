# R Journal and CRAN: where we stand (2026-12-16)

Everything marked "checked" below was run or read on 2026-12-16 or taken from the
last green CI run (as-cran, commit 931d614, 2026-12-12). The CI run on the current
HEAD (30bde24) was still in progress when this was written.

## 1. Order of work

The R Journal requires the package to be on CRAN or Bioconductor, so CRAN comes
first. The article can be drafted in parallel.

1. Make the package pass `R CMD check --as-cran` with no NOTE besides "New submission" (section 3).
2. Decide the open authorship and venue questions (section 4). They block CRAN too, because the LICENSE names the copyright holders.
3. Submit to CRAN.
4. Build evidence of use, write the article, submit to the R Journal (section 2).

## 2. R Journal requirements

Source: journal.r-project.org/submissions.html and the rjtools site, read 2026-12-09.
The LaTeX author guide PDF could not be read as text; re-read the page before submitting.

| Requirement | Status |
|---|---|
| Package on CRAN or Bioconductor | NOT MET. CRAN page returns 404. See section 3. |
| Article at most 20 pages; abstract at most 250 words, plain text | Skeleton has the abstract field; not written. |
| R Markdown with rjtools (`create_article()`), YAML `rjournal_pdf_article` + `rjournal_web_article` | Skeleton written (`sleepcleanr-rj.Rmd`). rjtools is NOT installed here, so the two rjtools output formats have not been rendered. The chunks were rendered with `html_document` and run with 0 errors. |
| Comparison with competing packages | NOT DONE. Section "Related software" is a TODO with instructions. Needs real searching and trying of packages. |
| Evidence of use and maintenance (citations, downstream use, outside issues/PRs) | NOT MET. Repository public since 2026-07-15, no outside use known. State this honestly in the cover letter if still true at submission. |
| Unit tests verify values, not only class | Met. 372 tests, 1232 expectations; 426 value comparisons against 46 class checks (counted 2026-12-09). |
| Every user-facing function documented with all arguments and examples | Met as of 2026-12-09 (58 exports had `\examples`; `validate_thresholds()` was later removed, now 57 exports). |
| Vignette describing a full workflow | Met: `vignettes/workflow.Rmd` (en) and `workflow-zh.Rmd`, code evaluated. |
| Version control in DESCRIPTION URL | Met. |
| Reproducible in under 10 minutes | Chain part about 1 s; full pipeline about 20 s. Met. |
| Submission zip under 10 MB with PDF, sources, scripts, data, cover letter, `_Rpackages.txt` | Cover letter skeleton and `_Rpackages.txt` written. Zip not built; do not build it from the repository root (real data lives there). Use only the files in this folder plus synthetic data. |
| Alt-text on figures and tables; R output from evaluated code | Skeleton notes it; no figures yet. |
| Title Case title, sentence-case headings, bibliography with only cited entries | Done in skeleton. |
| Not published or submitted elsewhere | Met by decision (2026-12-16): the Behavior Research Methods article is dropped; the R Journal is the only venue. The JOSS draft (`paper.md`) is not submitted. If either is revived later, declare the overlap. |
| AI-use policy | Not stated on the pages read. Ask r-journal@r-project.org if in doubt. |

## 3. Distance to CRAN

### Fine

- Name `sleepcleanr` is free (404 on the CRAN page, 2026-12-16).
- All 14 URLs in the package resolve (`urlchecker::url_check()`).
- `LICENSE` is in CRAN's format (YEAR / COPYRIGHT HOLDER); `LICENSE.md` is in `.Rbuildignore`.
- Tarball 1.37 MB (measured 2026-12-16).
- No non-ASCII characters in `R/`; no `library()`/`require()` calls in `R/`.
- Run state is not written to the global environment; a test asserts it.
- CI: R-CMD-check on ubuntu, windows, macos and R 4.4 (the declared minimum) and an `--as-cran` job. The last green `--as-cran` run ended with "Status: 1 NOTE".

### To fix before submitting

1. ~~One NOTE to remove.~~ Fixed 2026-12-16: the name was added to `utils::globalVariables()` in `R/sleep_time_metrics.R`. The code-usage check is clean in a scratch install; a full `--as-cran` run after this change has not been done.
2. ~~Check time is too long.~~ Fixed 2026-12-16. Four full-pipeline tests got `skip_on_cran()`, and eight examples that each ran the 20 s demo went from `\donttest{}` to `\dontrun{}`. Measured locally (macOS, scratch copy, `R CMD build` then `R CMD check --as-cran --no-manual --run-donttest`, NOT_CRAN=false): whole check 235 s (about 4 min; the CI run before the change took about 12 min), examples 61 s, tests 17 s, vignette rebuild 104 s. Result: `Status: 1 NOTE` (item 1). Tarball 1.37 MB (was 0.83 MB). Remaining cost: the two new workflow vignettes each run the full pipeline (about 25 s each), so the vignette rebuild is now the largest part; acceptable, but cut it if CRAN complains.
3. **Writes into the working directory by default.** `run_pipeline()`, `run_setup()`, `run_visualization()`, `run_report()`, `run_synthetic_demo()` have `project_dir = "."` and `figure12_step_flag_table()` has `output_dir = "."`. CRAN's policy is that a package must not write outside `tempdir()` unless the user chose the location. A reviewer may object. Options: leave as is and explain in cran-comments, or make the argument required. The second changes the interface.
4. **Version and NEWS.** Decision 2026-12-16 (Cai): submit the latest version, since development is still going on. So the number is set at submission, not now. Since 1.10.0 (2026-12-04) there are a breaking removal (`validate_thresholds()`, Figure F09) and a changed TST definition, so the next number should be at least 1.11.0. At submission: give the NEWS section its header, set DESCRIPTION and CITATION.cff to that number, regenerate cran-comments.md.
5. **Stale cran-comments.md.** It reports a check of version 1.8.0.9000 and 958 expectations. Regenerate it from a fresh run.
6. ~~Authors@R.~~ Done 2026-12-16: `cph` added for both authors, matching LICENSE (DESCRIPTION edited directly; parse checked).
7. ~~`magick` guard.~~ Done 2026-12-16: `requireNamespace("magick")` check added to `generate_figure_index()` in `inst/scripts/make_figure_index.R`.
8. **Not run yet:** `R CMD check --as-cran` on a fresh tarball here, R-devel on Windows (`devtools::check_win_devel()`) and a Linux R-devel run (rhub). A previous submission failed on Debian R-devel with a time-zone alias; that is fixed, but R-devel has not been re-tested. Building the tarball is on the "needs permission" list in AGENTS.md. Uploading to win-builder is sending the package to an outside service, so it is the maintainer's call.

### Decisions that are not technical

- Maintainer e-mail in DESCRIPTION receives the CRAN confirmation link and every later CRAN message. It must be an address you read.
- Submission is made by the maintainer through CRAN's web form.

## 4. Open questions that block both CRAN and the article

From the list at the top of `paper.md` (internal). Status as of 2026-12-16:

1. **Who owns the 2023 scripts the package grew from.** In plain terms: the package started from scripts written in 2023. The LICENSE says the copyright holders are Cai Dong and Maia ten Brink, and offers the code to everyone under the MIT licence. That is only safe if the people who wrote those scripts agree to it. Cai says the 2023 scripts were written by Maia herself, so the question reduces to asking Maia (owner: Cai, to ask Maia):
   - Did you write all of the 2023 scripts yourself, or did anyone else in the lab write or edit parts?
   - Do you agree that the code is released under the MIT licence with you as a copyright holder?
   - Was it written as part of a job or lab position, and does your university or the lab have a rule that gives it rights over code you write? If so, is the PI fine with it being released?
   Write her answers down here with the date. If they are all "yes / no rule applies", nothing more is needed for CRAN.
2. **PI agreement to name the laboratory and the study.** DESCRIPTION and README already name them publicly. Ask the PI (or Maia) once, together with item 1.
3. ~~Venue order~~ Decided: R Journal only. The BRM article is not being pursued, so there is no second article to declare. The `paper.md` blocker about the JOSS six-month rule no longer matters.

## 5. Next actions, in the order we would do them

1. Ask Maia the questions in section 4, item 1 (and the PI question, item 2). Not code.
2. Approve diffs for items 1, 6 and 7 of section 3 (small).
3. Decide item 3 (default write location) and item 4 (version).
4. Cut the `donttest` and test time (item 2); re-run CI.
5. Permission to build a tarball in a scratch copy and run `R CMD check --as-cran` here, and to run `install.packages("rjtools")`, so the article skeleton can be rendered in the Journal's own format.
6. Regenerate cran-comments.md; submit.


## 2026-12-16 rjtools render and initial check (real tool run, scratch copy)

- rjtools 1.0.21 (GitHub) installed into a scratch library, not into the user's R library. The CRAN release (1.0.18.1) stops its check early because it looks for a References heading the PDF template no longer writes; 1.0.21 completes.
- PDF (`rjtools::rjournal_pdf_article`): renders, 5 pages (most of it is still TODO text). The heading levels are now correct: top level is `\section`, subsections `\subsection`. Before this fix the skeleton used `##` for top-level sections, so every main section came out as a subsection.
- Web (`rjournal_web_article`): produces the HTML with all sections, but the render prints "Error: walk method does not exist" at the end. Probably a pandoc filter that needs a newer pandoc than the 2.12 on this machine. Not solved; do not treat the web format as verified.
- `initial_check_article()`: 10 SUCCESS, 4 NOTE, 1 WARNING, 0 ERROR. The warning is the title: it wants "Sleepcleanr: ...", but package names stay lowercase in R Journal titles (the sugarglider article does the same). Notes: remove .log/.aux/.out files before upload, no cover letter detected (ours is `cover-letter.md`), a spelling list, no proposed package named.
- The YAML date must be a fixed day equal to the submission day; it is set to 2026-12-16 and must be updated on submission.
- Side effect: the first PDF render made TinyTeX install missing LaTeX packages (placeins, environ, trimspaces, fpl, mathpazo and others) into the user's TinyTeX.


## 2026-12-16 later: unresolved items worked through

- **Full `R CMD check --as-cran --no-manual --run-donttest` after the NOTE fix, the magick guard and the `cph` roles** (scratch copy, `R CMD build` then check): `Status: OK`, no NOTE, no WARNING, no ERROR. Examples 53 s, tests 17 s, vignette rebuild 125 s, tarball 1.38 MB. Run with `_R_CHECK_CRAN_INCOMING_=false`, so the incoming-feasibility checks (new submission, URL and DOI lookups at CRAN) were not run; URLs were checked separately with `urlchecker`.
- **Title warning of `initial_check_article()`**: not a real problem. The function passes extra arguments to the title check, so `rjtools::initial_check_article(".", pkg = "sleepcleanr", ignore = "sleepcleanr", ask = FALSE)` treats the lowercase package name as allowed. Result: 11 SUCCESS, 4 NOTE, 0 WARNING, 0 ERROR.
- **`rjtools::check_proposed_pkg("sleepcleanr")`** (real call): "NOTE: No CRAN activities detected for package sleepcleanr". This is the hard gate; it clears only when the package is on CRAN.
- **Web format message "Error: walk method does not exist"**: it is a deliberate `print()` in rjtools' own filter (`sec-depth.lua`, line 69) when pandoc has no `walk` method for Lua lists. This machine has pandoc 2.12 (anaconda); `walk` needs pandoc 2.17 or newer. What is skipped with the old pandoc: shifting heading levels by one in the HTML, marking levels below 2 as unnumbered, and resolving section cross-references. The HTML is still produced and the headings are numbered 1, 1.1, ... (checked in the output). Not fully verified until the web format is rendered with a newer pandoc; that needs a pandoc download, which needs Cai's explicit permission.
- **Render time of the PDF**: 9 s (the article's chunks are cheap). The 10-minute reproduction limit is not a risk.
- **Page limit (20 pages)**: cannot be tested yet. The PDF is 6 pages, most of it TODO text; test again once the Introduction, related-software comparison, Discussion and Summary are written.
- **Cai's decision on Maia's wording**: kept as written (Data, Timestamps, Durations, Order, Flags), with only the six code corrections. The study counts she wrote are restored in the article; they come from an older run and must be regenerated (her comment 4).


## 2026-12-16 web format verified with a current pandoc

- Downloaded pandoc 3.14 (arm64 macOS zip, 43.7 MB, from the official jgm/pandoc GitHub release; Cai approved) into the scratch folder only, not installed on the system. The size was larger than the "about 30 MB" said when asking (the arm64 build is 43.7 MB; the 30 MB figure was the Intel build).
- With pandoc 3.14 the web format renders without the "walk method" message, and the PDF renders; both from `rjournal_web_article` and `rjournal_pdf_article`. `initial_check_article(".", pkg = "sleepcleanr", ignore = "sleepcleanr", ask = FALSE)`: 11 SUCCESS, 4 NOTE, 0 WARNING, 0 ERROR.
- **Bug found and fixed by this run:** Maia's `[[...]]` placeholder and `[below]`, `[SOL: 120 min; WASO: 60 min)` had been written in the Rmd with backslash-escaped brackets. With pandoc 3 the escaped `\[` went into the LaTeX as a math delimiter and the PDF failed ("Bad math environment delimiter"). Pandoc 2.12 had hidden this. The brackets are now written as `&#91;` and `&#93;`; the printed text is unchanged (checked in the PDF text). Her text in `methods_source/` is untouched.
- Still not tested: the 20-page limit (PDF is 6 pages, mostly TODO text).

## 2026-12-16 page budget (measured on the current PDF, pandoc 3.14)

- The PDF is 6 pages, of which page 6 holds 17 words; about 5 pages are used. A full text page of this template holds about 650 words.
- Written text now: Package design about 1,300 words (about 2 pages, almost all Maia's wording), the rest of the article about 200 words; the TODO text is placeholder.
- Sample articles run 6,000 to 8,700 words including code (blocking: 14 pages). At 650 words per page the 20-page limit is about 13,000 words including code and figures, so there is room: about 14 pages for the introduction, related software, worked example, evaluation, discussion and summary. This is a projection, not a test of the final article; test again when the text is written.

## 2026-12-16 page-limit test with filler text (scratch copy, not in the repo)

To test the 20-page limit before the text exists, a scratch copy of the article was filled with placeholder text at the planned lengths: Introduction 450 + 650 + 100 words with a table, worked example 500 words with 2 figures, evaluation 600 words with a table and a figure, discussion 700, summary 250 (3,250 words in all), on top of the real Package design text and the existing code chunks. Rendered with `rjournal_pdf_article` (pandoc 3.14): 11 pages. The bibliography holds one entry; about 25 references add roughly one page, so the expected length is about 12 pages. That leaves about 8 pages of margin under the 20-page limit. A placeholder is not the real text, so test again with the finished article.

## 2026-12-16 article drafted (everything except Maia's part is new text, written by Claude, not yet read by the authors)

Written: abstract (about 190 words), introduction (opening and 1.1), related software (1.2), outline (1.3), Review and audit trail, worked example (full pipeline, ledger, figure with alt text checked against the rendered figure), evaluation (numbers computed from the benchmark result files in `supplement_data/`), discussion, summary, supplementary-materials paragraph, cover letter. Render: PDF 10 pages, both formats render in about 60 s in total; `initial_check_article(".", pkg = "sleepcleanr", ignore = "sleepcleanr")`: 11 SUCCESS, 4 NOTE, 0 WARNING, 0 ERROR (the notes: remove log files before upload, cover letter is a separate file, a spelling list of function and column names, package not on CRAN yet). Preview: `preview/sleepcleanr-rj_preview_2026-12-16_drafted.pdf`.

Checks the authors must do before submission:
1. Related software (1.2): the descriptions come from CRAN descriptions and help pages read on 2026-12-16. Only `validate` was run (`supplement_data/competitor_check.R`: 227 of 280 nights fail the three ordering rules after naive parsing; 31 of 32 injected mistakes are among them; 196 are correct nights). Reread the others against the current CRAN versions; do not let any claim go further than the documentation.
2. Bibliography: `vanderloo2018`, `roenneberg2003`, `schmidt2021` were typed from memory around the DOIs given in CRAN descriptions. Check titles and authors against the publishers.
3. Evaluation numbers come from `validation/synthetic/results/` (re-run 2026-12-09). Per-type "detected" in the report is 100% for every type; the pooled "recall 0.988" in the report is detected minus misrepaired (5,110 - 62 = 5,048), which the article states as corrected or flagged and not misrepaired. Re-run the benchmark scripts after any change to the rules.
4. TODO(author) left on purpose: author emails, CRAN version and date, acknowledgements, evidence of outside use in the cover letter, whether to add the benchmark scripts to the supplement (10 MB limit).
5. New sentences not from Maia's text are marked in the Rmd with NEW or SOURCE comments.

Small problems found while drafting:
- `work_logs/small_fixes_DRAFT_2026-12-16.diff` (not applied; R/ needs approval): (a) the documented example key in `R/config.R` for `config_get` is a key that does not exist; (b) `eval_flag_severity()` has a comment saying a non-finite metric is "unknown, not clean", but the code returns "Clean" when all of SE, SOL and WASO are non-finite. The diff makes that case NA; it changes output for nights with missing times, so check what uses `flag_severity` (figures, ledger, tests) before applying.
- `clean_sleep_diary()` on the bundled raw diary (`synthetic_sleep_data.rds`) stops: the automatic column guess does not match the `_hhmm`/`_ampm` column names of the bundled diary, and then the config has no `data.tag`. Not a crash; the messages are clear. A usability gap rather than a bug: the guess does not know the split time/AM-PM naming.
- `figure_pipeline_workflow()` is designed for an 11 x 6.5 inch device; at smaller sizes the subtitle and the last box are clipped. The article uses 11 x 6.5.
