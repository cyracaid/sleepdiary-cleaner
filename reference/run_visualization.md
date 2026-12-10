# Run only the visualization stage on already-cleaned data

Loads config + inputs and regenerates the diagnostic figures.

## Usage

``` r
run_visualization(config = NULL, project_dir = ".")
```

## Arguments

- config:

  Character or list. Path to a config YAML, a configuration list (from
  [`load_config()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/load_config.md)),
  or NULL for the bundled default.

- project_dir:

  Character. Path to the project root. Default ".".

## Value

Invisibly TRUE.

## Examples

``` r
# \donttest{
proj <- file.path(tempdir(), "sleepcleanr_demo")
dir.create(proj)
#> Warning: '/tmp/RtmpvSLw38/sleepcleanr_demo' already exists
run_synthetic_demo(project_dir = proj, verbose = FALSE)   # about 20 s
#>   [log_step 1   ] Load data                              n=280 | computable: field_misentry
#> === Field-Misentry Check: SOL/WASO vs time columns ===
#>   No field-misentries found
#> === [cross_participant_field_misentry_check] Finished ===
#>   [log_step 1.5 ] Field-misentry check                   n=280 | computable: field_misentry
#> 
#> ── A After Step 4 (auto-normalize) ────────────────────
#>   Total: 280
#>   Clean:  0 (0.0%)  Error:  0 (0.0%)  Unusual:  0 (0.0%)
#>   Equal Time:  0  Skipped NA:  14
#> 
#> ========================================
#> Starting correction file generation
#> ========================================
#> Input dataframe: ema_data_release_timecalc
#> Dataframe rows: 280 
#> 
#> 1. Checking required columns...
#> ✓ All required columns exist
#> 
#> 2. Adding row identifiers...
#> 
#> 3. Calculating time differences...
#> 
#> 4. Assessing EQUAL_TIME_TYPE conditions...
#> 
#> Equal time type statistics:
#>     equal_time_type   n
#> 1 awake_getup_equal 248
#> 2        both_equal  18
#> 
#> 5. Assessing ERROR_TYPE conditions...
#> 
#> Error type statistics:
#> [1] error_type n         
#> <0 rows> (or 0-length row.names)
#> 
#> 6. Assessing UNUSUAL_TYPE conditions...
#> 
#> Unusual type statistics:
#> [1] unusual_type n           
#> <0 rows> (or 0-length row.names)
#> 
#> 7. Final classification statistics:
#> 
#> equal_time     normal 
#>        266         14 
#> 
#> Classification percentages:
#> 
#> equal_time     normal 
#>         95          5 
#> 
#> 8. Creating error_df_pre...
#> ✓ error_df_pre created: 0 rows
#> 
#> Detailed error type distribution:
#> [1] error_type n          percentage
#> <0 rows> (or 0-length row.names)
#> 
#> 9. Creating unusual_df_pre...
#> ✓ unusual_df_pre created: 0 rows
#> 
#> 10. Creating equal_time_df_pre...
#> ✓ equal_time_df_pre created: 266 rows
#> 
#> 11. Verifying classification mutual exclusivity:
#>   error_df_pre: 0 rows
#>   unusual_df_pre: 0 rows
#>   equal_time_df_pre: 266 rows
#>   normal: 14 rows
#>   Total: 280 rows (should match original data: 280)
#> 
#> 12. Creating manual_corrections_pre...
#> ✓ manual_corrections_pre created: 0 rows
#> 
#> 13. Creating manual_unusual_pre...
#> ✓ manual_unusual_pre created: 0 rows
#> 
#> 14. Saving review CSV files with [NEW] prefix...
#>   ✓ [NEW]manual_error_correction_review.csv (0 rows, verified on disk)
#>   ✓ [NEW]manual_unusual_review.csv (0 rows, verified on disk)
#> 
#>   Note: The following dataframes are available in environment but NOT saved to CSV:
#>     - error_df_pre (0 rows)
#>     - unusual_df_pre (0 rows)
#>     - equal_time_df_pre (266 rows)
#> 
#> ========================================
#> Generation Summary
#> ========================================
#> 
#> Error records (error_df_pre): 0 rows (0.0%)
#> Unusual records (unusual_df_pre): 0 rows (0.0%)
#> Equal time records (equal_time_df_pre): 266 rows (95.0%)
#> Normal records: 14 rows (5.0%)
#> 
#> Error type distribution:
#> [1] error_type n          percentage
#> <0 rows> (or 0-length row.names)
#> 
#> Unusual type distribution:
#> [1] unusual_type n            percentage  
#> <0 rows> (or 0-length row.names)
#> 
#> Equal time type distribution:
#>     equal_time_type   n percentage
#> 1 awake_getup_equal 248  93.233083
#> 2        both_equal  18   6.766917
#> 
#> ========================================
#> Correction file generation complete!
#> ========================================
#> 
#> Files saved:
#>   - [NEW]manual_error_correction_review.csv
#>   - [NEW]manual_unusual_review.csv
#> 
#> All other dataframes are available in the R environment.
#>   [log_step 5   ] Classify records                       n=280 | computable: data_category, field_misentry
#>   ⚠ second_review_checklist.csv not found — skipping second-review
#>   [log_step 5.75] Second-review consensus                n=280 | computable: data_category, field_misentry
#> === Starting manual corrections application to EMA data ===
#> 
#> Using time columns:
#>   Original bed column: time_bed_am_hhmm_ampm
#>   Original sleep column: time_sleep_am_hhmm_ampm
#>   Original awake column: time_awake_am_hhmm_ampm
#>   Original getup column: time_getup_am_hhmm_ampm
#>   Corrected bed column: time_bed_corrected
#>   Corrected sleep column: time_sleep_corrected
#>   Corrected awake column: time_awake_corrected
#>   Corrected getup column: time_getup_corrected
#>   Duration column: Not found
#> 
#> 1. Initializing modifications...
#>   [OK] Created manual columns
#>   [OK] Created sleep_awake_diff_min column
#> 
#> 2. Processing Manual unusual records...
#> 
#> 3. Processing regular correction instructions...
#> 
#> 4. Updating EMA corrected columns...
#>   [OK] Corrected columns updated
#> 
#> 5. Checking swap operations...
#>   Checking swap operation handling...
#>     No swap correction records to process
#> 
#> 6. Recalculating time differences and marking...
#>   Recalculating time differences and marking...
#> 
#> 7. Updating correction status...
#>   [OK] Saved updated corrections to manual_error_correction_updated.csv
#> 
#> === Correction Complete Statistics ===
#> Case1 (Skipped): 0
#> Case2 (Solution-based): 0
#> Case3 (Column/Value-based): 0
#> Case4 (Unprocessable): 0
#> 
#> EMA Data Correction Statistics:
#>   Total records: 280
#>   Manually corrected: 0 (0.0%)
#> 
#> 9. Creating classified dataframes...
#>   Using duration column: Not found
#> 
#> [OK] All dataframes kept for the rest of the run:
#>   equal_time_df: Equal time records
#>   error_df: Error records (with duration comparison)
#>   unusual_df: Unusual records (Reasonable unusual records removed by pid and row_id)
#>   clean_df: Clean records
#>   correction_summary: Correction statistics
#> 
#> === Applying nap/exercise manual corrections ===
#>   No corrections file found () — skipping
#> 
#> === Applying sleep metric duration corrections ===
#>   No corrections file found () - skipping
#>   Sleep metric duration corrections applied: 0
#>   Correction rows skipped: 0
#> 
#> === Clock-time rule for reinterpreted SOL / WASO text ===
#>   Reinterpreted entries seen: 0; recomputed: 0; set to missing: 0; kept: 0
#>   Each entry and what was done: output/duration_clock_rule_log.csv
#> 
#> === Applying human metric review acceptances ===
#>   No acceptances file found () - skipping
#> 
#> === Calculating sleep time variables for: df ===
#> 
#> [OK] All required columns found in df
#>   Starting calculation of sleep variables...
#> 
#> ── B After Step 6 (timestamp corrections) ─────────────
#>   Total: 280
#>   Clean:  0 (+0)  Error:  0 (+0)  Unusual:  0 (+0)
#>   Equal:  266  Skipped NA:  14
#>   Valid records:  257  Mean TST:  6.41 h (SD 1.70)  Mean SOL:  31.4 min
#> 
#> ── C After Step 6.5 (duration corrections) ────────────
#>   Total: 280
#>   Clean:  0 (+0)  Error:  0 (+0)  Unusual:  0 (+0)
#>   Equal:  266  Skipped NA:  14
#>   Valid records:  257  Mean TST:  6.41 h (SD 1.70)  Mean SOL:  31.4 min
#> 
#> ── D After Step 7 (metrics computed) ──────────────────
#>   Total: 280
#>   Clean:  0 (+0)  Error:  0 (+0)  Unusual:  0 (+0)
#>   Equal:  266  Skipped NA:  14
#>   Valid records:  257  Mean TST:  6.41 h (SD 1.70)  Mean SOL:  31.4 min
#> 
#> === [checkforerrors_processing] Starting ===
#> 
#> --- 1a. Pre-processing raw substance values ---
#> 
#> --- 1b. Building substance input anomaly reference table ---
#>   No anomalies found
#> 
#> --- 1c. Detecting substance value input anomalies ---
#>   caffeine (caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1): 253 non-NA entries, 0 anomalies detected
#>   alcohol (alcoholtoday_PM_NumAlcoholicDrinks_1): 233 non-NA entries, 0 anomalies detected
#>   nicotine (nicotine_amount_pm_doses): 225 non-NA entries, 0 anomalies detected
#>   cannabis (cannabis_amount_pm_doses): 203 non-NA entries, 0 anomalies detected
#> 
#> --- 2. Running generate_review_flags logic ---
#>   Excluding 5 non-sleep-relevant _checkforerrors columns (exercise, nap, substance timestamp); structural check applied in Part A3
#>   Part A: 6 logical, 4 character check columns processed
#>   Part B: 0 temporal rows flagged (from existing error_type/unusual_type)
#>   Part C: 4 metrics rows flagged
#>   Part C2: no manual metric review acceptances file found
#>   Part D: checkforerrors_df created with 14 rows
#> 
#> --- 3. Building unified classification summary (checkforerrors_summary) ---
#> Final status distribution (checkforerrors_summary):
#> 
#>              CLEAN     DURATION_ISSUE SELF_REPORTED_FLAG 
#>                266                 10                  4 
#> 
#> ============================================================
#> FLAG DISTRIBUTION REPORT
#> ============================================================
#>   TIMESTAMP_ISSUE (clock-time errors): 0
#>   DURATION_ISSUE  (interval errors):   10
#>   AMOUNT_FLAG     (substance/amount):  0
#>   SELF-REPORTED FLAG (SOL/WASO diary anomalies): 4
#>   CLEAN           (no issues):         266
#>   CLEAN (Manually Fixed):              0
#>   STILL FAILS (Manually Corrected):    0
#>   NOT CHECKABLE (Manually Corrected):  0
#>   ─────────────────────────────────────────
#>   TOTAL:                                280
#> ⚠️  DURATION_ISSUE records detected:
#>     pid day_num        flag_details
#> 1  1002       1  SOL interval error
#> 2  1005       1  SOL interval error
#> 3  1018       2 WASO interval issue
#> 4  1016       3  SOL interval error
#> 5  1014      10  SOL interval error
#> 6  1007      11  SOL interval error
#> 7  1001      12  SOL interval error
#> 8  1011      12 WASO interval issue
#> 9  1012      13 WASO interval issue
#> 10 1017      14  SOL interval error
#> 
#> 
#>   SELF-REPORTED FLAG breakdown:
#>     SOL excessive (>&nbsp;120min):         0
#>     TST/TIB very_low (<0.5):         4
#>     ────────────────────────────────
#>     Total SELF-REPORTED FLAG:        4
#> 
#> ============================================================
#> === [checkforerrors_processing] Finished ===
#> Objects created: review_output, checkforerrors_summary
#> 
#> ── E After Step 8 (auto-detection) ────────────────────
#>   Total: 280
#>   Clean:  0 (+0)  Error:  0 (+0)  Unusual:  0 (+0)
#>   Equal:  266  Skipped NA:  14
#>   TIMESTAMP_ISSUE: 0  DURATION_ISSUE: 10  AMOUNT_FLAG: 0  SELF_REPORTED_FLAG: 4
#>   Valid records:  257  Mean TST:  6.41 h (SD 1.70)  Mean SOL:  31.4 min
#>   [log_step 8   ] Auto-detect                            n=280 | computable: data_category, flag_severity, duration_extreme, checkforerrors, field_misentry
#> 
#> === Step 8.5: Cross-participant global consistency check ===
#>   Input: 280 rows from review_output$data_with_flags
#>   Subjective_SOL: 0 rows flagged
#>   WASO: 0 rows flagged
#>   Nap: 0 rows flagged
#>   Exercise_Light: 0 rows flagged
#>   Exercise_Moderate: insufficient data (0 rows), skipping
#>   Exercise_Vigorous: insufficient data (0 rows), skipping
#>   Exercise_Strength: insufficient data (0 rows), skipping
#>   No cross-participant flags detected
#> 
#>   Cross-participant check complete:
#>     Suspicious PIDs:          0
#>     Total CP-flagged rows:    0
#>     checkforerrors_df now:    14 rows
#> 
#> === [cross_participant_global_check] Finished ===
#>   [log_step 8.5 ] Cross-participant check                n=280 | computable: data_category, flag_severity, duration_extreme, checkforerrors, field_misentry
#> `geom_smooth()` using formula = 'y ~ x'
#> `geom_smooth()` using formula = 'y ~ x'
#> ✓ Bland-Altman plots + threshold_validation.csv written to ./verification/synth_n280/
#> 
#> Figures auto-saving to: latest_visualization_synth_n280/
#> ✓ Review PDF collation: latest_visualization_synth_n280/all_figures_review.pdf (14x9in per page, matches saved figures)
#> 
#> ================================================================================
#> STEP 1: DATA PREPARATION
#> ================================================================================
#> 
#> ✓ clean_df created with 280 rows
#> 
#> Checking clean_df for required columns:
#> 
#> Calculating sleep variables for clean_df:
#> 
#> === Calculating sleep time variables for: clean_df ===
#> 
#> ✓ All required columns found in clean_df
#> 
#> ⚠ unusual_df not found or empty
#> 
#> ⚠ error_df not found or empty
#> 
#> ================================================================================
#> STEP 2: CONVERTING MINUTES TO HOURS
#> ================================================================================
#> ✓ clean_df converted
#> 
#> ================================================================================
#> STEP 3: APPLYING DATA QUALITY FLAGS
#> ================================================================================
#> 
#> ✓ Quality flags added to clean_df
#> 
#> ================================================================================
#> STEP 4: PREPARING CHECKFORERRORS DATA (Auto-detection)
#> ================================================================================
#> 
#> ✓ Using existing review_output from checkforerrors_processing.R
#> 
#> ✓ checkforerrors_df has 14 rows
#> 
#> ================================================================================
#> STEP 5: PROCESSING CHECKFORERRORS DATA
#> ================================================================================
#> 
#> ✓ checkforerrors_df found with 14 rows
#> 
#> ✓ Merging checkforerrors_df with clean_df to get sleep metrics...
#>   (Only selecting calculated metrics, preserving original time columns)
#>   ✓ Merged 7 metrics columns (join by: pid, day_num, row_id)
#> 
#> ✓ Processed checkforerrors data with 14 rows
#>   Error categories found:
#> 
#>     Metric Threshold  SOL Interval Format WASO Interval Format 
#>                    4                    7                    3 
#> 
#>   Sleep duration data available in 4 out of 14 rows
#> 
#> ================================================================================
#> STEP 6: GENERATING FIGURES F01-F05, F22-F28 (Final Corrected Data)
#> ================================================================================
#> 
#> Generating Figure F01 (Pipeline Flow Diagram)...
#> ✓ Figure F01 completed (pipeline flow diagram)
#> 
#> Generating Figure F22 (Before/After Cleaning Impact)...
#> ✓ Figure F22 completed (before/after delta)
#> 
#> Generating Figure F23...
#> ✓ Figure F23 completed
#> 
#> Generating Figure F24...
#> ✓ Figure F24 completed
#> 
#> Generating F25 (Sleep Duration vs Time in Bed)...
#> `geom_smooth()` using formula = 'y ~ x'
#> `geom_smooth()` using formula = 'y ~ x'
#> ✓ Figure F25 completed
#> 
#> Generating F26 (SOL vs Sleep Duration)...
#> `geom_smooth()` using formula = 'y ~ x'
#> `geom_smooth()` using formula = 'y ~ x'
#> ✓ Figure F26 completed
#> 
#> Generating Figure F27...
#> ✓ Figure F27 completed
#> 
#> Generating Figure F02 (Post-correction: Clean vs Flagged)...
#>   Records after filtering: 0 
#>   Status counts:
#> < table of extent 0 >
#> ⚠ No valid data for Figure F02
#> 
#> Generating F03 (Stacked by flag severity)...
#> ✓ Figure F03 completed
#> 
#> Generating Figure F28...
#> ✓ Figure F28 completed
#> 
#> Generating F04...
#> ✓ Figure F04 completed
#> 
#> Generating F05 (Flag co-occurrence heatmap)...
#> ✓ Figure F05 (Heatmap) completed
#> 
#> 
#> ================================================================================
#> STEP 7: GENERATING DETECTION FIGURES F06-F14 (Auto-Detection Flags)
#> ================================================================================
#> 
#> Generating F06 (Error category distribution - Auto-detection)...
#> ✓ Figure F06 completed
#> 
#> Generating Figure F07 (Adjacent Timestamp Gap Distribution)...
#> ✓ Figure F07 completed (candidates: Bed -> Sleep=0, Sleep -> Awake (TST)=0, Awake -> Getup=0)
#> 
#> Generating Figure F08 (Detection Outcomes Heatmap)...
#> ✓ Figure F08 completed (13 categories, 5,110 total injected rows)
#> 
#> Generating Figure F09 (Threshold vs Noise Ratio)...
#> ✓ Figure F09 completed (SOL excessive (error)=6.8x, SOL high (severity)=3.4x, WASO high (severity)=3.1x)
#> 
#> Generating F10 (Pre-correction: Auto-detection flags)...
#> ✓ Figure F10 completed (using _checkforerrors auto-detection)
#> 
#> Generating F11 (Timing of flagged temporal patterns)...
#> ℹ Figure F11: no timestamped error_type/unusual_type records found -- nothing to plot.
#>   Why: 14 record(s) are still pending review, but none of them has a
#>        computable sleep duration (their timestamps are not yet reconciled),
#>        so the duration figures have nothing to plot. This is expected in a
#>        run without manual corrections.
#> Generating F12 (Common error patterns - Auto-detection)...
#>   Analyzing error patterns...
#>   Pattern distribution:
#> 
#>    SOL interval format TST/TIB ratio abnormal   WASO interval format 
#>                      7                      4                      3 
#> ✓ Figure F12 completed
#> 
#> Generating F13 (Flagged records by participant - Auto-detection, rate-normalized)...
#> ✓ Figure F13 completed (rate-normalized)
#> 
#> Generating F14 (Auto-detected review flags dashboard)...
#> ✓ Figure F14 completed (using checkforerrors_processing.R output)
#> 
#> 
#> --- Auto-Detected Issues Breakdown (Figure F14) ---
#> # A tibble: 2 × 3
#>   review_source          count percentage
#>   <fct>                  <int>      <dbl>
#> 1 Interval Format Errors    10       71.4
#> 2 Metrics Issues             4       28.6
#> 
#> --- Interpretation Guide for Figure F14 ---
#>   • Manually Corrected: Records fixed by human review (no longer need attention)
#>   • Auto-Detected: Algorithm-flagged records requiring human review
#>   • Temporal Issues: Chronological order errors (e.g., sleep before bed)
#>   • Metrics Issues: Abnormal SOL, SE, or TST/TIB ratio
#>   • Amount/Input Flags: Substance amount input anomalies
#>   • Interval Format: Duration values with formatting issues
#>   • Timestamp Format: Time values with formatting issues
#> 
#> --- Quality Check ---
#>   Overlap (corrected but still flagged by algorithm): 0
#>   ✓ Good: No corrected records appear in auto-detected list
#> 
#> ================================================================================
#> STEP 8: GENERATING FIGURES F16, F17-F21, F29-F37 (Unified Classification)
#> ================================================================================
#> 
#> Generating F16 (Per-Participant Flag Rate - Ranked Table)...
#> ✓ Figure F16 completed (table form)
#> 
#> Generating Figure F29 (SOL bias: subjective vs objective)...
#>   Objective SOL (time_sleep_corrected - time_bed_corrected), non-NA: 266 
#>   Subjective SOL, parsed: 273 
#>   Rows with both available: 260 
#>   Absolute bias: min = 0 max = 23 mean = 7.17 
#> ✓ Figure F29 completed
#> 
#> Generating Figure F30 (WASO bias: subjective vs objective)...
#> ✓ Figure F30 completed
#> 
#>   Objective WASO non-NA: 266 
#>   Subjective WASO parsed: 277 
#>   Valid pairs: 263 
#> 
#> Generating Figure F31...
#> ✓ Figure F31 completed
#> 
#> Generating Figure F32 (Substance Use Value Distribution)...
#> ✓ Figure F32 completed
#> 
#> --- Substance Use Statistics (Figure F32 data) ---
#>   Substance   N Missing Min Max Mean Median   SD            Unit
#> 1  Caffeine 253      27   0   5 1.67      1 1.46            cups
#> 2   Alcohol 233      47   0   3 0.71      0 0.95 standard drinks
#> 3  Nicotine 225      55   0   5 0.86      0 1.17           doses
#> 4  Cannabis 203      77   0   2 0.40      0 0.63           doses
#> 
#> 
#> ================================================================================
#> STEP 9: GENERATING FIGURES F33-F34 (Substance Consumption Distributions)
#> ================================================================================
#> 
#> Generating Figure F33 (Caffeine consumption)...
#> ✓ Figure F33 completed (253 non-NA records)
#> 
#> Generating Figure F34 (Alcohol consumption)...
#> ✓ Figure F34 completed (233 non-NA records)
#> 
#> Generating F35 (Sleep Regularity: Weekday vs Weekend)...
#>   R25: columns found, processing...
#>   R25: time_bed_corrected class: POSIXct 
#>   R25: non-NA time_bed: 266  time_getup: 266 
#>   R25: is POSIXct: TRUE 
#> ✓ Figure F35 completed
#> 
#> Generating F36 (Sleep Composition)...
#> ✓ Figure F36 completed
#> 
#> Generating F37 (Sleep Metrics Correlation Matrix)...
#> ✓ Figure F37 completed
#> 
#> Generating F17 (Out-of-order nights, by mechanism)...
#> ⚠ no night has out-of-order times — skipping Figure F17
#> 
#> Generating FIGURES F18-F19 (clock-time rule for SOL / WASO text)...
#> ⚠ no reinterpreted SOL / WASO entries — skipping F18-F19
#> 
#> Generating F20 (reversal forms: share put back to the true value)...
#> ✓ Figure F20 completed
#> 
#> Generating F21 (out-of-order nights: before and after correction)...
#> ⚠ no night has out-of-order times — skipping Figure F21
#> 
#> 
#> ================================================================================
#> COMPLETE FIGURE SUMMARY
#> ================================================================================
#> 
#> PIPELINE CLEANING FIGURES F01-F16 (final corrected data, post-correction):
#>   F01  Pipeline record flow diagram
#>   F02  Sleep duration distribution (post-correction)
#>   F03  Flag composition (stacked histogram)
#>   F04  Extreme sleep durations with efficiency context
#>   F05  Flag co-occurrence heatmap
#>   F06  Error category distribution (auto-detection)
#>   F07  Adjacent timestamp gap distribution (raw)
#>   F08  Detection outcomes heatmap (synthetic error injection)
#>   F09  Thresholds vs Bland-Altman measurement noise
#>   F10  Sleep duration distribution (pre-correction / auto-detection)
#>   F11  Timing of flagged temporal patterns over the study period
#>   F12  Most common error patterns (auto-detection)
#>   F13  Top 15 participants by flag rate (auto-detection)
#>   F14  Auto-detected review flags dashboard
#>   F15  Step flag ledger (per-step flag counts table)
#>   F16  Participants worth a second look (highest flagged-record rate)
#>   Detection figures in this group read the auto-detection output (pre-correction):
#>   F06, F10, F11, F12, F13, F14.
#> 
#> AUTO-DETECTION INPUT PRESENT: F06, F10, F11, F12, F13, F14 drawn from the review queue.
#> 
#> REVERSAL AND CLOCK-TIME FIGURES F17-F21 (pipeline_cleaning/):
#>   F17  Out-of-order nights, by mechanism
#>   F18  SOL / WASO entries read as a clock time (clock-time rule)
#>   F19  SOL entries typed like a clock time, against own times
#>   F20  Out-of-order nights in a synthetic test, by form
#>   F21  Out-of-order nights in this study, before and after the corrections
#> 
#> RESEARCH FIGURES F22-F37 (research_ready/):
#>   F22  Impact of corrections on sleep metrics
#>   F23  Distribution of sleep variables
#>   F24  Total sleep time distribution
#>   F25  Sleep duration vs time in bed
#>   F26  Sleep onset latency vs sleep duration
#>   F27  Variability of sleep variables
#>   F28  Bedtime vs get-up time distribution
#>   F29  SOL perception bias (self-reported vs calculated)
#>   F30  WASO perception bias (self-reported vs calculated)
#>   F31  Substance use data availability
#>   F32  Substance use value distribution
#>   F33  Caffeine consumption distribution
#>   F34  Alcohol consumption distribution
#>   F35  Sleep regularity -- weekday vs weekend
#>   F36  Sleep composition -- TIB = TST + SOL + WASO
#>   F37  Sleep metrics correlation matrix
#> 
#> FOLDER STRUCTURE:
#>   latest_visualization_synth_n280/pipeline_cleaning/  — Data cleaning pipeline progress & quality control
#>   latest_visualization_synth_n280/research_ready/     — Sleep metrics, substance use & perception for analysis
#> 
#> NOTE: F01-F05, F17-F21 and F22-F37 show the FINAL corrected data (after manual fixes)
#>       F06 and F10-F14 show AUTO-DETECTED issues (before manual review)
#>       These two sets serve different purposes and are not directly comparable.
#> 
#> ================================================================================
#> STATISTICAL SUMMARY
#> ================================================================================
#> 
#> --- Total Sleep Time (TST) - Based on Final Corrected Data ---
#>   Mean: 6.41 hours
#>   Median: 6.42 hours
#>   SD: 1.70 hours
#> 
#> --- AUTO-DETECTION SUMMARY (From checkforerrors_processing.R) ---
#>   Total records needing review: 14
#>   Percentage of all data: 5.00%
#> 
#> --- Data Quality Summary (From Flag System - Final Data) ---
#>   Clean records: 240 (85.7%)
#>   Minor issues: 32 (11.4%)
#>   Major issues: 8 (2.9%)
#> 
#> ✓ latest_visualization_synth_n280/ written
#>   ├── pipeline_cleaning/  (14 cleaning figures)
#>   ├── research_ready/     (16 research figures)
#>   └── RUN_INFO.txt        (data source + version provenance)
#> 
#> ✓ ./verification/synth_n280/ written (verification artifacts; survives future reruns)
#> 
#> ================================================================================
#> ✅ ANALYSIS COMPLETE!
#> ================================================================================
#> F15 (Per-Step Flag Ledger table) completed
#> ✓ Appendix Ledger: output/appendix_step_ledger.csv + latest_visualization_synth_n280/pipeline_cleaning/F15.png
#> 
#> ================================================================================
#> FIGURES NOT GENERATED THIS RUN
#> ================================================================================
#>   ✗ pipeline_cleaning/F02.png
#>       No record is classed Clean, Unusual, Reasonable Unusual, Manually Corrected or Error (for example, every record is Equal Time).
#>   ✗ pipeline_cleaning/F11.png
#>       No record has both a bed timestamp and an error_type/unusual_type classification.
#>   ✗ pipeline_cleaning/F17.png
#>       No night has its four times out of order (nothing to classify).
#>   ✗ pipeline_cleaning/F18.png
#>       The clock-time rule saw no reinterpreted SOL / WASO entry.
#>   ✗ pipeline_cleaning/F19.png
#>       The clock-time rule saw no reinterpreted SOL / WASO entry.
#>   ✗ pipeline_cleaning/F21.png
#>       No night has its four times out of order (nothing to compare).
#> ✓ Review PDF collation closed: latest_visualization_synth_n280/all_figures_review.pdf
#> 
#> [Audit ✓ PASS] rows=OK cols=OK untouched=OK dups=OK
#>   Report: output/audit_integrity_report.csv
#> 
#> ────────────────────────────────────────────────────────────
#>   FINAL CORRECTION STATUS  (run 20261210_0313)
#> ────────────────────────────────────────────────────────────
#>                    A (After Step 4 (auto-normalize)) E (After Step 8 (auto-detection))         Δ
#>   ──────────────────────────────────────────────────────
#>   Total                     280          280         +0
#>   Clean                       0            0         +0
#>   Error                       0            0         +0
#>   Unusual                     0            0         +0
#>   Equal Time                  0          266       +266
#>   Corrected                   -            0          -
#>   ──────────────────────────────────────────────────────
#>   Mean TST:  6.41 h  Mean SOL:  31.4 min
#>   TIMESTAMP_ISSUE: 0  DURATION_ISSUE: 10  AMOUNT_FLAG: 0  SELF_REPORTED_FLAG: 4
#> ────────────────────────────────────────────────────────────
#> 
#> [WARNING] Failed to process research_ready/F35.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F35.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F36.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F36.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F37.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F37.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F29.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F29.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F30.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F30.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F31.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F31.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F32.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F32.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F33.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F33.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] Failed to process research_ready/F34.png : R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F34.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] row_strip failed: R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F22.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] row_strip failed: R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F24.png' @ error/cache.c/OpenPixelCache/3996 
#> [WARNING] row_strip failed: R: cache resources exhausted `/tmp/RtmpvSLw38/sleepcleanr_demo/latest_visualization_synth_n280/research_ready/F26.png' @ error/cache.c/OpenPixelCache/3996 
#>   (6 figure(s) not generated this run -- listed on the contact sheet)
#> ✓ Figure index written to: latest_visualization_synth_n280/figure_index.png  (37 figures)
run_visualization(config = pipeline_results()$pipeline_config, project_dir = proj)
#> 
#> === SPL Sleep Pipeline (sleepcleanr (Synthetic Demo)) ===
#> `geom_smooth()` using formula = 'y ~ x'
#> `geom_smooth()` using formula = 'y ~ x'
#> ✓ Bland-Altman plots + threshold_validation.csv written to ./verification/synth_n280/
#> 
#> Figures auto-saving to: latest_visualization_synth_n280/
#> ✓ Review PDF collation: latest_visualization_synth_n280/all_figures_review.pdf (14x9in per page, matches saved figures)
#> 
#> ================================================================================
#> STEP 1: DATA PREPARATION
#> ================================================================================
#> 
#> ✓ clean_df created with 280 rows
#> 
#> Checking clean_df for required columns:
#> 
#> Calculating sleep variables for clean_df:
#> 
#> === Calculating sleep time variables for: clean_df ===
#> 
#> ✓ All required columns found in clean_df
#> 
#> ⚠ unusual_df not found or empty
#> 
#> ⚠ error_df not found or empty
#> 
#> ================================================================================
#> STEP 2: CONVERTING MINUTES TO HOURS
#> ================================================================================
#> ✓ clean_df converted
#> 
#> ================================================================================
#> STEP 3: APPLYING DATA QUALITY FLAGS
#> ================================================================================
#> 
#> ✓ Quality flags added to clean_df
#> 
#> ================================================================================
#> STEP 4: PREPARING CHECKFORERRORS DATA (Auto-detection)
#> ================================================================================
#> 
#> ✓ Using existing review_output from checkforerrors_processing.R
#> 
#> ✓ checkforerrors_df has 14 rows
#> 
#> ================================================================================
#> STEP 5: PROCESSING CHECKFORERRORS DATA
#> ================================================================================
#> 
#> ✓ checkforerrors_df found with 14 rows
#> 
#> ✓ Merging checkforerrors_df with clean_df to get sleep metrics...
#>   (Only selecting calculated metrics, preserving original time columns)
#>   ✓ Merged 7 metrics columns (join by: pid, day_num, row_id)
#> 
#> ✓ Processed checkforerrors data with 14 rows
#>   Error categories found:
#> 
#>     Metric Threshold  SOL Interval Format WASO Interval Format 
#>                    4                    7                    3 
#> 
#>   Sleep duration data available in 4 out of 14 rows
#> 
#> ================================================================================
#> STEP 6: GENERATING FIGURES F01-F05, F22-F28 (Final Corrected Data)
#> ================================================================================
#> 
#> Generating Figure F01 (Pipeline Flow Diagram)...
#> ✓ Figure F01 completed (pipeline flow diagram)
#> 
#> Generating Figure F22 (Before/After Cleaning Impact)...
#> ✓ Figure F22 completed (before/after delta)
#> 
#> Generating Figure F23...
#> ✓ Figure F23 completed
#> 
#> Generating Figure F24...
#> ✓ Figure F24 completed
#> 
#> Generating F25 (Sleep Duration vs Time in Bed)...
#> `geom_smooth()` using formula = 'y ~ x'
#> `geom_smooth()` using formula = 'y ~ x'
#> ✓ Figure F25 completed
#> 
#> Generating F26 (SOL vs Sleep Duration)...
#> `geom_smooth()` using formula = 'y ~ x'
#> `geom_smooth()` using formula = 'y ~ x'
#> ✓ Figure F26 completed
#> 
#> Generating Figure F27...
#> ✓ Figure F27 completed
#> 
#> Generating Figure F02 (Post-correction: Clean vs Flagged)...
#>   Records after filtering: 0 
#>   Status counts:
#> < table of extent 0 >
#> ⚠ No valid data for Figure F02
#> 
#> Generating F03 (Stacked by flag severity)...
#> ✓ Figure F03 completed
#> 
#> Generating Figure F28...
#> ✓ Figure F28 completed
#> 
#> Generating F04...
#> ✓ Figure F04 completed
#> 
#> Generating F05 (Flag co-occurrence heatmap)...
#> ✓ Figure F05 (Heatmap) completed
#> 
#> 
#> ================================================================================
#> STEP 7: GENERATING DETECTION FIGURES F06-F14 (Auto-Detection Flags)
#> ================================================================================
#> 
#> Generating F06 (Error category distribution - Auto-detection)...
#> ✓ Figure F06 completed
#> 
#> Generating Figure F07 (Adjacent Timestamp Gap Distribution)...
#> ✓ Figure F07 completed (candidates: Bed -> Sleep=0, Sleep -> Awake (TST)=0, Awake -> Getup=0)
#> 
#> Generating Figure F08 (Detection Outcomes Heatmap)...
#> ✓ Figure F08 completed (13 categories, 5,110 total injected rows)
#> 
#> Generating Figure F09 (Threshold vs Noise Ratio)...
#> ✓ Figure F09 completed (SOL excessive (error)=6.8x, SOL high (severity)=3.4x, WASO high (severity)=3.1x)
#> 
#> Generating F10 (Pre-correction: Auto-detection flags)...
#> ✓ Figure F10 completed (using _checkforerrors auto-detection)
#> 
#> Generating F11 (Timing of flagged temporal patterns)...
#> ℹ Figure F11: no timestamped error_type/unusual_type records found -- nothing to plot.
#>   Why: 14 record(s) are still pending review, but none of them has a
#>        computable sleep duration (their timestamps are not yet reconciled),
#>        so the duration figures have nothing to plot. This is expected in a
#>        run without manual corrections.
#> Generating F12 (Common error patterns - Auto-detection)...
#>   Analyzing error patterns...
#>   Pattern distribution:
#> 
#>    SOL interval format TST/TIB ratio abnormal   WASO interval format 
#>                      7                      4                      3 
#> ✓ Figure F12 completed
#> 
#> Generating F13 (Flagged records by participant - Auto-detection, rate-normalized)...
#> ✓ Figure F13 completed (rate-normalized)
#> 
#> Generating F14 (Auto-detected review flags dashboard)...
#> ✓ Figure F14 completed (using checkforerrors_processing.R output)
#> 
#> 
#> --- Auto-Detected Issues Breakdown (Figure F14) ---
#> # A tibble: 2 × 3
#>   review_source          count percentage
#>   <fct>                  <int>      <dbl>
#> 1 Interval Format Errors    10       71.4
#> 2 Metrics Issues             4       28.6
#> 
#> --- Interpretation Guide for Figure F14 ---
#>   • Manually Corrected: Records fixed by human review (no longer need attention)
#>   • Auto-Detected: Algorithm-flagged records requiring human review
#>   • Temporal Issues: Chronological order errors (e.g., sleep before bed)
#>   • Metrics Issues: Abnormal SOL, SE, or TST/TIB ratio
#>   • Amount/Input Flags: Substance amount input anomalies
#>   • Interval Format: Duration values with formatting issues
#>   • Timestamp Format: Time values with formatting issues
#> 
#> --- Quality Check ---
#>   Overlap (corrected but still flagged by algorithm): 0
#>   ✓ Good: No corrected records appear in auto-detected list
#> 
#> ================================================================================
#> STEP 8: GENERATING FIGURES F16, F17-F21, F29-F37 (Unified Classification)
#> ================================================================================
#> 
#> Generating F16 (Per-Participant Flag Rate - Ranked Table)...
#> ✓ Figure F16 completed (table form)
#> 
#> Generating Figure F29 (SOL bias: subjective vs objective)...
#>   Objective SOL (time_sleep_corrected - time_bed_corrected), non-NA: 266 
#>   Subjective SOL, parsed: 273 
#>   Rows with both available: 260 
#>   Absolute bias: min = 0 max = 23 mean = 7.17 
#> ✓ Figure F29 completed
#> 
#> Generating Figure F30 (WASO bias: subjective vs objective)...
#> ✓ Figure F30 completed
#> 
#>   Objective WASO non-NA: 266 
#>   Subjective WASO parsed: 277 
#>   Valid pairs: 263 
#> 
#> Generating Figure F31...
#> ✓ Figure F31 completed
#> 
#> Generating Figure F32 (Substance Use Value Distribution)...
#> ✓ Figure F32 completed
#> 
#> --- Substance Use Statistics (Figure F32 data) ---
#>   Substance   N Missing Min Max Mean Median   SD            Unit
#> 1  Caffeine 253      27   0   5 1.67      1 1.46            cups
#> 2   Alcohol 233      47   0   3 0.71      0 0.95 standard drinks
#> 3  Nicotine 225      55   0   5 0.86      0 1.17           doses
#> 4  Cannabis 203      77   0   2 0.40      0 0.63           doses
#> 
#> 
#> ================================================================================
#> STEP 9: GENERATING FIGURES F33-F34 (Substance Consumption Distributions)
#> ================================================================================
#> 
#> Generating Figure F33 (Caffeine consumption)...
#> ✓ Figure F33 completed (253 non-NA records)
#> 
#> Generating Figure F34 (Alcohol consumption)...
#> ✓ Figure F34 completed (233 non-NA records)
#> 
#> Generating F35 (Sleep Regularity: Weekday vs Weekend)...
#>   R25: columns found, processing...
#>   R25: time_bed_corrected class: POSIXct 
#>   R25: non-NA time_bed: 266  time_getup: 266 
#>   R25: is POSIXct: TRUE 
#> ✓ Figure F35 completed
#> 
#> Generating F36 (Sleep Composition)...
#> ✓ Figure F36 completed
#> 
#> Generating F37 (Sleep Metrics Correlation Matrix)...
#> ✓ Figure F37 completed
#> 
#> Generating F17 (Out-of-order nights, by mechanism)...
#> ⚠ no night has out-of-order times — skipping Figure F17
#> 
#> Generating FIGURES F18-F19 (clock-time rule for SOL / WASO text)...
#> ⚠ no reinterpreted SOL / WASO entries — skipping F18-F19
#> 
#> Generating F20 (reversal forms: share put back to the true value)...
#> ✓ Figure F20 completed
#> 
#> Generating F21 (out-of-order nights: before and after correction)...
#> ⚠ no night has out-of-order times — skipping Figure F21
#> 
#> 
#> ================================================================================
#> COMPLETE FIGURE SUMMARY
#> ================================================================================
#> 
#> PIPELINE CLEANING FIGURES F01-F16 (final corrected data, post-correction):
#>   F01  Pipeline record flow diagram
#>   F02  Sleep duration distribution (post-correction)
#>   F03  Flag composition (stacked histogram)
#>   F04  Extreme sleep durations with efficiency context
#>   F05  Flag co-occurrence heatmap
#>   F06  Error category distribution (auto-detection)
#>   F07  Adjacent timestamp gap distribution (raw)
#>   F08  Detection outcomes heatmap (synthetic error injection)
#>   F09  Thresholds vs Bland-Altman measurement noise
#>   F10  Sleep duration distribution (pre-correction / auto-detection)
#>   F11  Timing of flagged temporal patterns over the study period
#>   F12  Most common error patterns (auto-detection)
#>   F13  Top 15 participants by flag rate (auto-detection)
#>   F14  Auto-detected review flags dashboard
#>   F15  Step flag ledger (per-step flag counts table)
#>   F16  Participants worth a second look (highest flagged-record rate)
#>   Detection figures in this group read the auto-detection output (pre-correction):
#>   F06, F10, F11, F12, F13, F14.
#> 
#> AUTO-DETECTION INPUT PRESENT: F06, F10, F11, F12, F13, F14 drawn from the review queue.
#> 
#> REVERSAL AND CLOCK-TIME FIGURES F17-F21 (pipeline_cleaning/):
#>   F17  Out-of-order nights, by mechanism
#>   F18  SOL / WASO entries read as a clock time (clock-time rule)
#>   F19  SOL entries typed like a clock time, against own times
#>   F20  Out-of-order nights in a synthetic test, by form
#>   F21  Out-of-order nights in this study, before and after the corrections
#> 
#> RESEARCH FIGURES F22-F37 (research_ready/):
#>   F22  Impact of corrections on sleep metrics
#>   F23  Distribution of sleep variables
#>   F24  Total sleep time distribution
#>   F25  Sleep duration vs time in bed
#>   F26  Sleep onset latency vs sleep duration
#>   F27  Variability of sleep variables
#>   F28  Bedtime vs get-up time distribution
#>   F29  SOL perception bias (self-reported vs calculated)
#>   F30  WASO perception bias (self-reported vs calculated)
#>   F31  Substance use data availability
#>   F32  Substance use value distribution
#>   F33  Caffeine consumption distribution
#>   F34  Alcohol consumption distribution
#>   F35  Sleep regularity -- weekday vs weekend
#>   F36  Sleep composition -- TIB = TST + SOL + WASO
#>   F37  Sleep metrics correlation matrix
#> 
#> FOLDER STRUCTURE:
#>   latest_visualization_synth_n280/pipeline_cleaning/  — Data cleaning pipeline progress & quality control
#>   latest_visualization_synth_n280/research_ready/     — Sleep metrics, substance use & perception for analysis
#> 
#> NOTE: F01-F05, F17-F21 and F22-F37 show the FINAL corrected data (after manual fixes)
#>       F06 and F10-F14 show AUTO-DETECTED issues (before manual review)
#>       These two sets serve different purposes and are not directly comparable.
#> 
#> ================================================================================
#> STATISTICAL SUMMARY
#> ================================================================================
#> 
#> --- Total Sleep Time (TST) - Based on Final Corrected Data ---
#>   Mean: 6.41 hours
#>   Median: 6.42 hours
#>   SD: 1.70 hours
#> 
#> --- AUTO-DETECTION SUMMARY (From checkforerrors_processing.R) ---
#>   Total records needing review: 14
#>   Percentage of all data: 5.00%
#> 
#> --- Data Quality Summary (From Flag System - Final Data) ---
#>   Clean records: 240 (85.7%)
#>   Minor issues: 32 (11.4%)
#>   Major issues: 8 (2.9%)
#> 
#> ✓ latest_visualization_synth_n280/ written
#>   ├── pipeline_cleaning/  (14 cleaning figures)
#>   ├── research_ready/     (16 research figures)
#>   └── RUN_INFO.txt        (data source + version provenance)
#> 
#> ✓ ./verification/synth_n280/ written (verification artifacts; survives future reruns)
#> 
#> ================================================================================
#> ✅ ANALYSIS COMPLETE!
#> ================================================================================
#> F15 (Per-Step Flag Ledger table) completed
#> ✓ Appendix Ledger: output/appendix_step_ledger.csv + latest_visualization_synth_n280/pipeline_cleaning/F15.png
#> 
#> ================================================================================
#> FIGURES NOT GENERATED THIS RUN
#> ================================================================================
#>   ✗ pipeline_cleaning/F02.png
#>       No record is classed Clean, Unusual, Reasonable Unusual, Manually Corrected or Error (for example, every record is Equal Time).
#>   ✗ pipeline_cleaning/F11.png
#>       No record has both a bed timestamp and an error_type/unusual_type classification.
#>   ✗ pipeline_cleaning/F17.png
#>       No night has its four times out of order (nothing to classify).
#>   ✗ pipeline_cleaning/F18.png
#>       The clock-time rule saw no reinterpreted SOL / WASO entry.
#>   ✗ pipeline_cleaning/F19.png
#>       The clock-time rule saw no reinterpreted SOL / WASO entry.
#>   ✗ pipeline_cleaning/F21.png
#>       No night has its four times out of order (nothing to compare).
#> ✓ Review PDF collation closed: latest_visualization_synth_n280/all_figures_review.pdf
# }
```
