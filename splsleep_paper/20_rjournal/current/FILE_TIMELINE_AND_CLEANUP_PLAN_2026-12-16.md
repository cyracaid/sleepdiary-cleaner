# splsleep_paper: timeline and cleanup plan (2026-12-16)

Status: the survey was done first; on your approval (2026-12-16) section 4 items 1 to 4 were carried out: index rewritten, four files moved with plain `mv` (not `git mv`, so nothing is staged), one duplicate deleted, `20_rjournal/history/` created. Item 5 (backup of the .docx files) is yours to choose.

Dates below come from git commits where a file is tracked, otherwise from the file's modification time. File-name dates are shown separately because they often differ.

## 1. Timeline

| Date | What happened | Where it lives |
|---|---|---|
| 2026-07-15 | Repository public (first public commit) | git |
| 2026-08-17 to 08-25 | First Methods drafts, short forms, launch-week worklogs | `10_methods_BRM/history/`, `60_worklogs/` |
| 2026-09-29 | JOSS paper first written | `20_software_JOSS/current/paper.md` |
| 2026-10-01 | This folder was set up (`00_INDEX.md`), Methods v2 | `10_methods_BRM/current/..._v2_2026-10-01.md` |
| 2026-10-05 to 10-11 | BRM reviewer pre-assessment, outline, manuscript draft | `70_drafts_and_notes/`, `10_methods_BRM/current/` |
| 2026-10-28/29 | Methods v4 (English and Chinese); the files are named 10-29 but committed 10-28 | `10_methods_BRM/current/BRM_METHODS_v4_*` |
| 2026-11-24/25 | Methods revision, supplementary methods and tables started | `METHODS_REVISION_2026-11-24_*`, `SUPPLEMENT*_2026-11-25_*` |
| 2026-12-03 | Pipeline/review rewrite, data section and human-review drafts; Maia's 10 comments on the v5 draft | `A1_*`, `DATA_SECTION_*`, `PIPELINE_REVIEW_*`; comments in the Maia snapshot |
| 2026-12-04 | Methods and Supplementary v5 frozen (commit `2197f81`, text from `f063170`); release 1.10.0 (`6bf9c61`); the meeting version with Maia's edits and the reading marker (Downloads file, 13:16) | `METHODS_v5_*`; snapshot in `20_rjournal/current/methods_source/` |
| 2026-12-09 | TST follows Carney 2012; SOL/WASO clock-time flag; benchmark re-run without the SOL-window type (13 types, 5,110 errors) | code, `METHODS_REVISION_*`, `METHODS_TABLES_FILLED_*` edited |
| 2026-12-10 | `validate_thresholds()` and F09 removed; Bland-Altman retired from the write-up; supplement tables and JOSS `paper.md` edited | code, `SUPPLEMENT_TABLES_*`, `paper.md` |
| 2026-12-16 | Decision: Behavior Research Methods article dropped, R Journal only; R Journal folder created | `20_rjournal/` |

## 2. What is out of line

1. **`00_INDEX.md` is stale.** It still says BRM is the main line and JOSS is "optional, later". Since 2026-12-16 the R Journal article is the only target. (I added only the `20_rjournal` row on 2026-12-16.)
2. **The live Methods text is not v5.** v5 was frozen on 12-04. The code changed on 12-09 and 12-10, and the working text that was updated for it is `METHODS_REVISION_2026-11-24_en/zh.md` (last commit 12-10), plus `METHODS_TABLES_FILLED_2026-11-25.md` (12-09) and `SUPPLEMENT_TABLES_2026-11-25_*` (12-10). Those file names carry a date 2 to 3 weeks older than their content. v5 still has the old numbers (5,391 errors, "TST changed in 27"). Renaming would break links in commit history, so I propose to record this in the index instead.
3. **Maia's version of v5 existed only in Downloads.** The repository's `METHODS_v5_2026-12-04_en.docx` lacks her wording edits, comments, AI disclosure and the marker. It is now saved under `20_rjournal/current/methods_source/`.
4. **`.gitignore` has `*.docx`.** All Word files are untracked and exist only on this disk: the v5 and supplementary docx (English and Chinese), `METHODS_MAIA_ORIGINAL_WITH_ADDITIONS_TRACKED.docx`, the six in `40_maia_originals/`, and the snapshot docx I saved today. The `.md` copy of today's snapshot is trackable; its docx is not. If the disk fails, those docx are lost. I did not touch `.gitignore`; a copy outside the repository (for example cloud storage) is the safe route.
5. **One exact duplicate:** `METHODS_SECTION_COMPLETE_WITH_ALL_STAGES_v2_2026-10-01.md` is identical in `10_methods_BRM/current/` and `10_methods_BRM/history/`.
6. **Superseded files still in `current/`:** `BRM_METHODS_v4_2026-10-29.md` and `_zh.md` (v5 replaced them), `METHODS_SECTION_COMPLETE_WITH_ALL_STAGES_v2_2026-10-01.md` (v2), `BRM_INTRO_PROSE_DRAFT_2026-10-01.md`, `BRM_FULL_OUTLINE_2026-10-05.md` (a 10-06 copy; the 10-11 version is in `70_drafts_and_notes/`). The index rule says a replaced file goes to `history/` with its date.
7. **`00_INDEX.md` names three original locations.** `~/Documents/splsleep_paper_work` no longer exists; `~/Documents/opencode` and `~/Documents/splsleep/work_logs` do (383 files in `work_logs`, ignored by git).
8. **No tag for 1.10.0.** The newest tag is `v1.9.0`, though `6bf9c61` is "release 1.10.0" and `4e61388` records a Zenodo DOI for it. The v5 text itself cites 1.9.0 and "later development commits". Tagging is on the "ask first" list, so I did not check the remote or create anything.

## 3. Old versions worth keeping, and how to get them back

- Maia's meeting version of v5: saved (docx, md, comments, reading position).
- The code and numbers behind v5: `git checkout 2197f81` (or `f063170` for the text). The benchmark tables v5 quotes (5,391 errors, 14 types) come from that state; `43fc48c` replaced them.
- Methods v4: kept in git and in `current/`; v1 to v3 and the August drafts in `history/`.
- Nothing needs to be rescued from outside the repository except the docx files in point 4 above.

## 4. Proposed (none of this done)

1. Rewrite `00_INDEX.md`: R Journal is the only target; BRM and JOSS marked "not being pursued (2026-12-16), kept for reference"; name the live Methods source (`METHODS_REVISION_*`) and the frozen v5; add a short dated timeline like section 1.
2. Move to `10_methods_BRM/history/` with `git mv` (history stays in git): `BRM_METHODS_v4_2026-10-29.md`, `BRM_METHODS_v4_2026-10-29_zh.md`, `BRM_INTRO_PROSE_DRAFT_2026-10-01.md`, and the older `BRM_FULL_OUTLINE_2026-10-05.md`.
3. Delete only the duplicate `METHODS_SECTION_COMPLETE_WITH_ALL_STAGES_v2_2026-10-01.md` from `current/`; the identical copy stays in `history/`.
4. Create `20_rjournal/history/` for later replaced drafts, to follow the same rule.
5. Copy the docx files listed in point 4 of section 2 to a place outside the repository (you pick where).
6. Nothing else is renamed or deleted. Staging and commits stay with you.
