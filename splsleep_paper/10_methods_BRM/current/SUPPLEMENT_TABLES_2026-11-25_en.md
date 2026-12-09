# Supplementary tables

*Draft, 2026-11-25. All numbers are read from committed files: `validation/synthetic/results/mrr_magnitude.csv` (Table S1; benchmark re-run 2026-12-09), `validation/synthetic/results/real_mix_outcome.csv`, `validation/synthetic/error_catalog.yaml`, and the figure index in `vignettes/figure-reference.Rmd`. Counts only.*

## Table S1. The 13 error types injected in the synthetic benchmark, and what the pipeline did with each

The benchmark has 7,000 records: 5,110 with one injected error and 1,890 left untouched as controls (none of the 1,890 was flagged or changed). Each type was injected at its own target count (400 for most), independent of how common it is in real diaries. Every injected error was either corrected or flagged; none was missed.

| Error type | What was injected | Origin | n | Corrected to the true value | Flagged for review only | Corrected to a wrong value |
|---|---|---|---|---|---|---|
| Bedtime and sleep-onset time swapped | The two times typed into each other's field; gap under 3 h | seen in this study's data; reported in published diary studies | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| Sleep-onset and final-awakening time swapped | Same, for this pair | seen in this study's data; reported in published diary studies | 400 | 0 (0.0%) | 400 (100.0%) | 0 (0.0%) |
| Final-awakening and get-up time swapped | Same, for this pair | seen in this study's data; reported in published diary studies | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| Neighbouring pair reversed by more than 3 h | A reversal too large for the swap rule | seen in this study's data; a case the pipeline could not see until a check was added | 400 | 243 (60.8%) | 157 (39.2%) | 0 (0.0%) |
| Wrong AM/PM | AM/PM wrong on bedtime or sleep onset, creating a gap of 12 h or more | seen in this study's data; reported in published diary studies | 400 | 226 (56.5%) | 174 (43.5%) | 0 (0.0%) |
| Wrong AM/PM and a swap together | Both errors on one record | seen in this study's data; a case the pipeline could not see until a check was added | 400 | 152 (38.0%) | 248 (62.0%) | 0 (0.0%) |
| Clock time typed in the SOL field | For example a sleep time "10:30" typed as the SOL duration | seen in this study's data; a case the pipeline could not see until a check was added | 400 | 56 (14.0%) | 344 (86.0%) | 0 (0.0%) |
| Clock time typed in the WASO field | The same, in the WASO field | a case the pipeline could not see until a check was added | 400 | 0 (0.0%) | 400 (100.0%) | 0 (0.0%) |
| Duration without a colon | "130" instead of "1:30" | seen in this study's data | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| Misplaced colon | "1:2:34", ":1234", "123:4" | seen in this study's data | 400 | 400 (100.0%) | 0 (0.0%) | 0 (0.0%) |
| Short duration read as minutes:seconds | A true "15 min" typed so that it looks like mm:ss | seen in this study's data | 400 | 363 (90.8%) | 28 (7.0%) | 9 (2.2%) |
| Implausibly long SOL or WASO | For example SOL = 200 min, unrelated to the person's baseline | reported in published diary studies | 400 | 0 (0.0%) | 400 (100.0%) | 0 (0.0%) |
| One day far from the person's own baseline | SOL or WASO far above that participant's usual range, but plausible in isolation | seen in this study's data | 310 | 0 (0.0%) | 257 (82.9%) | 53 (17.1%) |
| **All** | | | **5,110** | **2640 (51.7%)** | **2408 (47.1%)** | **62 (1.2%)** |

Two catalogue entries are **not** among the 5,110: "final awakening answered as a night-time waking" has no injector yet, and "get-up time typed into the wake-time field" is opt-in and appears only in the separate stress test (0 of 236 flagged, because equal neighbouring times are treated as valid) [[not re-run since 2026-12-09 benchmark change]]. "SOL longer than the bedtime-to-sleep interval" is no longer injected: the sleep-time item is when the person tried to sleep (Carney et al., 2012), so SOL is not compared with that interval.

Source: `validation/synthetic/results/mrr_magnitude.csv` and `correction_level_recall_per_category.csv`; descriptions and origins from `validation/synthetic/error_catalog.yaml`. Figure S7 (F08) shows the same outcomes as percentages.

## Table S2. Injection in the proportions found in this study (7,000 records, 350 injected, 6,650 clean)

| Injected form | n | Corrected or flagged | 95% interval | Corrected to a wrong value |
|---|---|---|---|---|
| Sleep onset 12 h off | 102 | 102 (100.0%) | 96.4–100% | 0 (0.0%) |
| Bedtime and sleep onset swapped | 106 | 106 (100.0%) | 96.5–100% | 0 (0.0%) |
| Final awakening and get-up swapped | 25 | 25 (100.0%) | 86.7–100% | 0 (0.0%) |
| Get-up 12 h off | 17 | 17 (100.0%) | 81.6–100% | 0 (0.0%) |
| Bedtime 12 h off | 40 | 7 (17.5%) | 8.7–32% | 33 (82.5%) |
| Whole night 12 h off | 40 | 2 (5.0%) | 1.4–16.5% | 38 (95.0%) |
| Final awakening before bedtime | 17 | 0 (0.0%) | 0–18.4% | 17 (100.0%) |
| Final awakening 12 h off | 3 | 0 (0.0%) | 0–56.2% | 3 (100.0%) |
| **Total** | **350** | **259 (74.0%)** | | **91 (26.0%)** |

None of the 6,650 clean records was altered. The pipeline corrected directly in this test instead of only flagging, so "corrected to a wrong value" is what a reviewer would have to catch in a real run. Source: `validation/synthetic/results/real_mix_outcome.csv`.

## Table S3. Supplementary figures: paper number and pipeline file

The pipeline writes all 37 figures into `latest_visualization_<tag>_n<rows>/`. Figures that come from the study data are not committed to the repository.

| Paper number | F number | Shows | File |
|---|---|---|---|
| Figure S1 | F02 | Sleep Duration Post-Correction | `pipeline_cleaning/F02.png` |
| Figure S2 | F03 | Flag Composition Stacked | `pipeline_cleaning/F03.png` |
| Figure S3 | F04 | Extreme Sleep Durations | `pipeline_cleaning/F04.png` |
| Figure S4 | F05 | Flag Co-occurrence Heatmap | `pipeline_cleaning/F05.png` |
| Figure S5 | F06 | Error Category Distribution | `pipeline_cleaning/F06.png` |
| Figure S6 | F07 | Adjacent Timestamp Gaps | `pipeline_cleaning/F07.png` |
| Figure S7 | F08 | Detection Outcomes Heatmap | `pipeline_cleaning/F08.png` |
| Figure S8 | F09 | Threshold vs Measurement Noise | `pipeline_cleaning/F09.png` |
| Figure S9 | F10 | Sleep Duration Pre-Correction | `pipeline_cleaning/F10.png` |
| Figure S10 | F11 | Error Timeline | `pipeline_cleaning/F11.png` |
| Figure S11 | F12 | Common Error Patterns | `pipeline_cleaning/F12.png` |
| Figure S12 | F13 | Top Participants by Flag Rate | `pipeline_cleaning/F13.png` |
| Figure S13 | F14 | Auto-Detected Dashboard | `pipeline_cleaning/F14.png` |
| Figure S14 | F15 | Step Flag Ledger | `pipeline_cleaning/F15.png` |
| Figure S15 | F16 | Participants Worth a Second Look | `pipeline_cleaning/F16.png` |
| Figure S16 | F31 | Substance Use Availability | `research_ready/F31.png` |
| Figure S17 | F32 | Substance Use Value Distribution | `research_ready/F32.png` |
| Figure S18 | F33 | Caffeine Consumption | `research_ready/F33.png` |
| Figure S19 | F34 | Alcohol Consumption | `research_ready/F34.png` |
| Figure S20 | F17 | Out-of-Order Nights, by Mechanism | `pipeline_cleaning/F17.png` |
| Figure S21 | F18 | Clock-Time Rule Outcomes (SOL / WASO) | `pipeline_cleaning/F18.png` |
| Figure S22 | F19 | SOL Clock-Like Entries vs Own Times | `pipeline_cleaning/F19.png` |
| Figure S23 | F20 | Reversal Forms in a Synthetic Test | `pipeline_cleaning/F20.png` |
| Figure S24 | F21 | Out-of-Order Nights, Before and After | `pipeline_cleaning/F21.png` |

## Table S4. Figures in the main text

| Paper number | F number | Used in | Shows |
|---|---|---|---|
| Figure 1 | F01 | Methods | Pipeline Record Flow |
| Figure 2 | F22 | Methods | Correction Impact |
| Figure 3 | F23 | Results | Distribution of Sleep Variables |
| Figure 4 | F24 | Results | TST Distribution |
| Figure 5 | F25 | Results | Sleep Duration vs Time in Bed |
| Figure 6 | F26 | Results | SOL vs Sleep Duration |
| Figure 7 | F27 | Results | Variability of Sleep Variables |
| Figure 8 | F28 | Results | Bedtime vs Get-up Distribution |
| Figure 9 | F29 | Results | SOL Perception Bias |
| Figure 10 | F30 | Results | WASO Perception Bias |
| Figure 11 | F35 | Results | Sleep Regularity — Weekday vs Weekend |
| Figure 12 | F36 | Results | Sleep Composition — TIB Breakdown |
| Figure 13 | F37 | Results | Sleep Metrics Correlation Matrix |
