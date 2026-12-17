# splsleep_paper: index (updated 2026-12-16)

The earlier version of this index (2026-10-01) is in git history. Since 2026-12-16 the **only target is the R Journal article** (`20_rjournal/`). The Behavior Research Methods article and the JOSS paper are not being pursued; their folders are kept for reference.

Everything here except `20_rjournal/` is a COPY. The originals were not moved or deleted: `~/Documents/splsleep/work_logs` and `~/Documents/opencode/proj_splclean` still exist; `splsleep_paper_work` no longer exists at `~/Documents/`, so this folder is now the only copy of what it held.

| Folder | What | Live file |
|---|---|---|
| 20_rjournal | R Journal software article (rjtools skeleton), cover letter, requirements and CRAN checklist, file timeline | `current/CHECKLIST.md`, `current/sleepcleanr-rj.Rmd`; Methods source text in `current/methods_source/` |
| 10_methods_BRM | Methods and Supplementary Methods (written for BRM, now source text for the R Journal article) | **Live text:** `current/METHODS_REVISION_2026-11-24_en.md` (and `_zh`), `METHODS_TABLES_FILLED_2026-11-25.md`, `SUPPLEMENT_TABLES_2026-11-25_*`. These carry the 2026-12-09/10 numbers even though their names say 11-24/25. **Frozen:** `METHODS_v5_2026-12-04_*` (old numbers, see below) |
| 20_software_JOSS | JOSS software paper, not being pursued | the repo's `paper.md` is the source of truth; this is a copy |
| 30_short_forms | Short Methods subsection for a sleep-research journal | `current/METHOD_SHORT_v4_2026-10-29.md` |
| 40_maia_originals | Maia and Cyra Word versions v0 to v5 (identical duplicates removed) | do not edit |
| 60_worklogs | Weekly worklogs; `older_opencode/` holds the August to September ones | one file per week |
| 70_drafts_and_notes | Drafts and notes (BRM style notes, intro and discussion draft, email and message drafts, the 81/88 reconciliation in `PAPER_DOCS_INDEX_*`, the 2026-10-05 BRM review record) | |

## Timeline

| Date | What |
|---|---|
| 2026-07-15 | Repository public |
| 2026-08-17 to 08-25 | First Methods drafts and short forms (`history/`) |
| 2026-09-29 | JOSS paper written |
| 2026-10-01 | This folder created; Methods v2 |
| 2026-10-05 to 10-11 | BRM pre-assessment, outline, manuscript draft |
| 2026-10-28/29 | Methods v4 (now in `history/`) |
| 2026-11-24/25 | Methods revision, supplementary methods and tables begun |
| 2026-12-03 | Pipeline and human-review rewrite drafts; Maia's comments on the v5 draft |
| 2026-12-04 | v5 frozen (git `2197f81`, text from `f063170`); release 1.10.0; the meeting version with Maia's edits and the reading marker saved in `20_rjournal/current/methods_source/` |
| 2026-12-09 | TST follows Carney et al. (2012); clock times typed as SOL/WASO flagged; benchmark re-run (13 types, 5,110 errors) |
| 2026-12-10 | `validate_thresholds()` and Figure F09 removed; Bland-Altman step retired from the write-up |
| 2026-12-16 | BRM article dropped, R Journal only |

To see the code and numbers behind v5: `git checkout 2197f81` (do this in a scratch clone).

## Rules

Edit only the file in `current/`. When you replace it, put the old one in `history/` with the date in its name. A file name's date is when it was started; check the last git commit for when its content last changed.

Word files (`*.docx`) are not tracked by git (`.gitignore`). They exist only on this disk; keep a copy elsewhere.

NOT copied on purpose: `splsleep_paper_work/audit_*`, `m4_188_*`, `human_review_package*` and `opencode/proj_splclean/sensitive_local/` contain participant ids. They stay where they are and must never go into the git repo.
