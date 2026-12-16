# Internalised sleep-time metrics (was calculate_sleep_time_end.R)
#
# Copied verbatim from inst/scripts/ during TECH_DEBT item 4. The script
# copy is retained (00_MAIN_entry.R and the snapshot verifier still source
# it); R/ and inst/scripts bodies are locked identical by
# tests/testthat/test-internalised-in-sync.R.
#
# cfg param (TECH_DEBT #9): explicit cfg wins, .GlobalEnv fallback kept
# for callers that do not pass one.
#
#' @keywords internal
#' @noRd
#' @importFrom dplyr mutate case_when if_else between n
#' @importFrom tidyr separate
#' @importFrom lubridate minutes interval duration period

# dplyr NSE column names inside the verbatim body (tidy-eval data variables).
# Registered here so R CMD check's undefined-global scan stays clean without
# touching the locked body.
utils::globalVariables(c(
  "time_bed_corrected", "time_sleep_corrected", "time_awake_corrected",
  "time_getup_corrected", "num_waso_estimate_am",
  "duration_totalmin_sol_estimate_am_mincalc",
  "duration_totalmin_sol_estimate_am_mincalc_for_review",
  "duration_totalmin_waso_estimate_am_mincalc",
  "duration_totalmin_waso_estimate_am_mincalc_used",
  "sol_duration_for_review_status", "waso_duration_for_metrics_status",
  "self_diffcalc_sleeponset", "self_diffcalc_sleepperiod_minutes",
  "self_diffcalc_totaltrysleep_minutes", "self_diffcalc_totalsleeptime_minutes"
))

# ============================================================================
# FUNCTION: calculate_sleep_time_vars
# ============================================================================
# Description: Calculate sleep variables based on corrected timestamps
# 
# Input: 
#   - data: dataframe containing corrected time columns
# 
# Required columns in input data:
#   - time_bed_corrected
#   - time_sleep_corrected
#   - time_awake_corrected
#   - time_getup_corrected
#   - duration_totalmin_sol_estimate_am_mincalc
#   - duration_totalmin_waso_estimate_am_mincalc
# 
# Output:
#   - Original dataframe with additional calculated sleep variables
#
# --- Computed metrics (plain-language summary) ---
#
#   self_diffcalc_sol_minutes          Bed-to-try-sleep interval in minutes
#                                      (time_sleep - time_bed). Not SOL: SOL is
#                                      the self-reported duration, counted from
#                                      the try-to-sleep time.
#
#   self_diffcalc_sleeponset           Calculated sleep onset: try-to-sleep time + SOL,
#                                      in minutes (Carney et al., 2012).
#
#   self_diffcalc_totaltrysleep_minutes Total time spent "trying to sleep,"
#                                       i.e. from initial sleep onset to the
#                                       final morning awakening (time_awake).
#                                       This excludes both pre-sleep latency
#                                       and the time awake out of bed after
#                                       final awakening.
#
#   self_diffcalc_timeinbed_minutes     Total time physically in bed, from the
#                                       bedtime attempt to the final get-up
#                                       time. This is the broadest interval
#                                       and includes SOL, WASO, and the final
#                                       awake-out-of-bed segment.
#
#   self_diffcalc_sleepperiod_minutes   Sleep Period: the window from actual
#                                       sleep onset (self_diffcalc_sleeponset)
#                                       to the final awakening. Contrast with
#                                       timeinbed, which starts at bedtime
#                                       (before SOL) and ends at get-up time
#                                       (after the final awakening).
#
#   self_diffcalc_totalsleeptime_minutes Total Sleep Time (TST): the amount
#                                        of actual sleep obtained. Equals
#                                        sleep period minus WASO interruptions.
#                                        This is the core metric for quantifying
#                                        sleep quantity.
#
#   self_diffcalc_sleepefficiency_percent Sleep efficiency: TST divided by
#                                         total try-sleep time, expressed as
#                                         a fraction (not percentage). A value
#                                         of 0.85 means 85% of the try-sleep
#                                         period was spent actually asleep.
#
#   avg_waso_estimate_am_minutes         Average length of each WASO
#                                        (Wake After Sleep Onset) interruption.
#                                        Computed as total WASO minutes divided
#                                        by the number of WASO bouts. Larger
#                                        values indicate fewer but longer
#                                        awakenings; smaller values indicate
#                                        many brief awakenings.
# ============================================================================

# TRUE for a night whose WASO-duration item was left blank AND whose reported
# number of night awakenings is 0. FALSE when either column is absent.
waso_none_reported <- function(data) {
  n <- nrow(data)
  if (!all(c("duration_totalmin_waso_estimate_am", "num_waso_estimate_am") %in% names(data)))
    return(rep(FALSE, n))
  txt <- trimws(as.character(data$duration_totalmin_waso_estimate_am))
  cnt <- suppressWarnings(as.numeric(as.character(data$num_waso_estimate_am)))
  (is.na(txt) | txt == "") & cnt %in% 0
}

calculate_sleep_time_vars_end <- function(data, cfg = NULL) {
  # dplyr + lubridate used via NAMESPACE imports

  # Print the name of the dataframe being processed
  data_name <- deparse(substitute(data))
  cat(sprintf("\n=== Calculating sleep time variables for: %s ===\n", data_name))
  
  # --- Input validation ---
  # Check that every required column exists in the input dataframe before
  # attempting any calculations. This prevents cryptic downstream errors and
  # provides a clear, actionable message when columns are missing.
  required_cols <- c(
    "time_bed_corrected",         # Bedtime (when they got into bed)
    "time_sleep_corrected",       # Time they tried to go to sleep (SOL comes after it)
    "time_awake_corrected",       # Final morning awakening time
    "time_getup_corrected",       # Time they got out of bed
    # "num_waso_estimate_am",       # Number of WASO bouts (OPTIONAL — may not be in source data)
    "duration_totalmin_sol_estimate_am_mincalc",  # Estimated SOL in minutes (from morning questionnaire)
    "duration_totalmin_waso_estimate_am_mincalc"  # Estimated total WASO duration in minutes
  )
  
  missing_cols <- setdiff(required_cols, names(data))
  
  if (length(missing_cols) > 0) {
    stop(sprintf(
      "\n[MISSING] Missing required columns in %s: %s\nPlease ensure these columns exist in the data.",
      data_name,
      paste(missing_cols, collapse = ", ")
    ))
  }
  
  cat(sprintf("\n[OK] All required columns found in %s\n", data_name))
  cat("  Starting calculation of sleep variables...\n")

  if (!"duration_totalmin_waso_estimate_am_checkforerrors" %in% names(data)) {
    data$duration_totalmin_waso_estimate_am_checkforerrors <- FALSE
  }
  if (!"duration_totalmin_sol_estimate_am_checkforerrors" %in% names(data)) {
    data$duration_totalmin_sol_estimate_am_checkforerrors <- FALSE
  }
  
  # WASO = 0 when nothing was typed in the WASO-duration item AND the person
  # reported 0 night awakenings: the diary skips the duration item after
  # "0 awakenings". Both conditions must hold; without an awakenings column
  # nothing changes.
  data$.waso_none_reported <- waso_none_reported(data)

  # --- Metric calculations ---
  # Each mutate() step derives a single sleep variable. The pipeline processes
  # one row per sleep episode (one night per participant).
  cleaned_data <- data %>%
    
    # 1. Bed-to-try-sleep interval (column name kept for compatibility)
    # = time_sleep_corrected - time_bed_corrected. time_sleep is when the person
    # TRIED to go to sleep, so this interval is NOT sleep-onset latency; SOL is
    # the self-reported duration (duration_totalmin_sol_estimate_am_mincalc).
    mutate(self_diffcalc_sol_minutes = as.numeric(difftime(time_sleep_corrected, time_bed_corrected, units = "mins"))) %>%

    # 3. Total try-sleep duration
    # The period from the try-to-sleep time (time_sleep_corrected) to the
    # final awakening (time_awake_corrected). It includes SOL.
    mutate(self_diffcalc_totaltrysleep_minutes = as.numeric(difftime(time_awake_corrected, time_sleep_corrected, units = "mins"))) %>%

    # 3b. SOL duration audit gate
    # Self-reported SOL is used for the calculated sleep onset (step 2) only
    # when it passes these checks; otherwise sleep onset and TST are NA.
    mutate(
      sol_duration_for_review_status = case_when(
        is.na(duration_totalmin_sol_estimate_am_mincalc) ~ "missing",
        duration_totalmin_sol_estimate_am_checkforerrors %in% TRUE ~ "untrusted_interval_flag",
        !is.na(self_diffcalc_totaltrysleep_minutes) & self_diffcalc_totaltrysleep_minutes >= 0 &
          duration_totalmin_sol_estimate_am_mincalc > self_diffcalc_totaltrysleep_minutes ~ "untrusted_exceeds_sleep_to_awake_window",
        duration_totalmin_sol_estimate_am_mincalc < 0 ~ "untrusted_negative",
        TRUE ~ "available_for_review"
      ),
      duration_totalmin_sol_estimate_am_mincalc_for_review = if_else(
        sol_duration_for_review_status == "available_for_review",
        as.numeric(duration_totalmin_sol_estimate_am_mincalc),
        NA_real_
      )
    ) %>%

    # 2. Calculated sleep onset = try-to-sleep time + self-reported SOL (Carney et al., 2012).
    #    The diary item asks when the person TRIED to go to sleep, so SOL comes after it.
    #    If SOL is missing or untrusted, the calculated sleep onset is NA and so is TST.
    mutate(self_diffcalc_sleeponset =
             time_sleep_corrected +
             duration_totalmin_sol_estimate_am_mincalc_for_review * 60) %>%   # minutes -> seconds
    
    # 4. Total time in bed
    # The full interval from bedtime attempt (time_bed_corrected) to getting
    # out of bed (time_getup_corrected). This is the broadest sleep-interval
    # metric and includes pre-sleep latency, WASO, and the final awake period.
    mutate(self_diffcalc_timeinbed_minutes = as.numeric(difftime(time_getup_corrected, time_bed_corrected, units = "mins"))) %>%
    
    # 5. Sleep period duration
    # Calculated sleep period: calculated sleep onset (self_diffcalc_sleeponset)
    # to the final morning awakening (time_awake_corrected).
    mutate(self_diffcalc_sleepperiod_minutes = as.numeric(difftime(time_awake_corrected, self_diffcalc_sleeponset, units = "mins"))) %>%

    # 5b. WASO duration trust gate
    # Keep the original WASO mincalc for audit, but only feed it into TST when
    # it passes its own parser flag and is possible inside the sleep period.
    mutate(
      waso_duration_for_metrics_status = case_when(
        is.na(duration_totalmin_waso_estimate_am_mincalc) & .waso_none_reported ~ "zero_no_awakenings",
        is.na(duration_totalmin_waso_estimate_am_mincalc) ~ "missing",
        duration_totalmin_waso_estimate_am_checkforerrors %in% TRUE ~ "untrusted_interval_flag",
        !is.na(self_diffcalc_sleepperiod_minutes) &
          duration_totalmin_waso_estimate_am_mincalc > self_diffcalc_sleepperiod_minutes ~ "untrusted_exceeds_sleep_period",
        duration_totalmin_waso_estimate_am_mincalc < 0 ~ "untrusted_negative",
        TRUE ~ "used"
      ),
      duration_totalmin_waso_estimate_am_mincalc_used = case_when(
        waso_duration_for_metrics_status == "used" ~ as.numeric(duration_totalmin_waso_estimate_am_mincalc),
        waso_duration_for_metrics_status == "zero_no_awakenings" ~ 0,
        TRUE ~ NA_real_
      )
    ) %>%
    
    # 6. Total Sleep Time (TST)
    # TST = (getup - try-to-sleep) - SOL - WASO - (getup - final awakening)
    #     = calculated sleep period - WASO          (Carney et al., 2012)
    # Get-up time cancels algebraically, but a night without it is incomplete,
    # so TST is left missing when get-up time is missing.
    mutate(self_diffcalc_totalsleeptime_minutes = if_else(
      is.na(time_getup_corrected), NA_real_,
      self_diffcalc_sleepperiod_minutes - duration_totalmin_waso_estimate_am_mincalc_used
    )) %>%
    
    # 7. Sleep efficiency
    # TST divided by total-try-sleep duration, expressed as a proportion.
    # Values range from 0 to 1 (typically 0.70-0.95 in healthy adults).
    # Higher values indicate that a greater proportion of the try-sleep
    # window was actually spent asleep.
    #
    # Denominator guard: a try-sleep duration of zero (or missing) means the
    # try-sleep window could not be established, so efficiency is UNKNOWN, not
    # infinite. Without this guard the bare division yields Inf, which then
    # propagates into the contract column sleep_efficiency_pct (Inf * 100),
    # breaks plot axes, and contaminates any un-guarded mean()/summary() of the
    # column -- is.na(Inf) is FALSE, so na.rm = TRUE does not remove it.
    # Leave it NA instead.
    mutate(self_diffcalc_sleepefficiency_percent = if_else(
      !is.na(self_diffcalc_totaltrysleep_minutes) & self_diffcalc_totaltrysleep_minutes > 0,
      self_diffcalc_totalsleeptime_minutes / self_diffcalc_totaltrysleep_minutes,
      NA_real_
    )) %>%
   
     # 8. WASO average bout duration
     # Average length of each trusted WASO interruption. If the bout count is
     # missing/zero or WASO is untrusted, leave this derived metric unknown.
     # If num_waso_estimate_am column is not available, avg_waso remains NA.
     {if ("num_waso_estimate_am" %in% names(.)) {
       mutate(., num_waso_estimate_am = as.numeric(num_waso_estimate_am)) %>%
       mutate(avg_waso_estimate_am_minutes = if_else(
         !is.na(duration_totalmin_waso_estimate_am_mincalc_used) &
           !is.na(num_waso_estimate_am) & num_waso_estimate_am > 0,
         duration_totalmin_waso_estimate_am_mincalc_used / num_waso_estimate_am,
         NA_real_
       ))
     } else {
       mutate(., avg_waso_estimate_am_minutes = NA_real_)
     }}
  
  # --- Calculation metadata ---
  # Store audit information on the returned dataframe so downstream consumers
  # can verify that sleep calculations have been applied. This is especially
  # useful when chaining multiple processing steps in a pipeline.
  cleaned_data$.waso_none_reported <- NULL

  attr(cleaned_data, "sleep_vars_calculated") <- TRUE
  attr(cleaned_data, "calculation_timestamp") <- Sys.time()
  attr(cleaned_data, "source_dataframe") <- data_name
  
  # ---- Block 1: 5 standard contract columns ----
  cleaned_data$sleep_efficiency_pct <- cleaned_data$self_diffcalc_sleepefficiency_percent * 100
  # sol_h is the self-reported SOL (Carney et al., 2012), like waso_h below.
  # It is not the bed-to-try-sleep interval (self_diffcalc_sol_minutes).
  cleaned_data$sol_h  <- cleaned_data$duration_totalmin_sol_estimate_am_mincalc / 60
  cleaned_data$waso_h <- ifelse(
    cleaned_data$waso_duration_for_metrics_status %in% "zero_no_awakenings", 0,
    cleaned_data$duration_totalmin_waso_estimate_am_mincalc / 60
  )
  cleaned_data$sleep_duration_h <- cleaned_data$self_diffcalc_totalsleeptime_minutes / 60
  cleaned_data$time_in_bed_h <- cleaned_data$self_diffcalc_timeinbed_minutes / 60

  # ---- Block 1b: Correction traceability ----
  if (!"manually_corrected" %in% names(cleaned_data)) cleaned_data$manually_corrected <- FALSE
  cleaned_data$has_correction <- dplyr::case_when(
    cleaned_data$corrected & cleaned_data$manually_corrected ~ "both",
    cleaned_data$corrected                                 ~ "algorithmic",
    cleaned_data$manually_corrected                        ~ "manual",
    TRUE                                                   ~ "none"
  )
  
  # ---- Block 2: Flag evaluators (single source of truth) ----
  if (is.null(cfg)) {
    cfg <- .sc_config()
  }
  if (!is.null(cfg)) {
    cleaned_data$flag_severity   <- eval_flag_severity(cleaned_data, cfg)
    cleaned_data$flag_duration_extreme <- eval_duration_extreme(cleaned_data, cfg)
  }
  
  # ---- Block 3: Persist clean data ----
  out_dir <- cfg_get("output.report.dir", "output", cfg = cfg)
  dir.create(out_dir, showWarnings = FALSE)
  saveRDS(cleaned_data, file.path(out_dir, "corrected_ema_data.rds"))
  
  return(cleaned_data)
}

# ============================================================================
# VERIFICATION FUNCTION: verify_sleep_calculations
# ============================================================================
# Checks that all expected derived sleep variables exist in a dataframe after
# calculate_sleep_time_vars_end() has been run. Operates as a post-condition
# assertion: it does NOT recompute values, it only confirms presence.
#
# What it checks:
#   1. Column presence: every variable in expected_vars must exist in the data.
#   2. Metadata attributes: confirms that sleep_vars_calculated, the
#      calculation_timestamp, and source_dataframe attributes are set.
#
# Returns TRUE if all expected variables are present, FALSE otherwise.
# The function prints a detailed report to the console regardless of outcome.
# ============================================================================

verify_sleep_calculations <- function(data) {
  cat("\n=== VERIFYING SLEEP VARIABLES CALCULATION ===\n")
  
  # The definitive list of variables that should have been created
  expected_vars <- c(
    "self_diffcalc_sol_minutes",
    "self_diffcalc_sleeponset", 
    "self_diffcalc_totaltrysleep_minutes",
    "self_diffcalc_timeinbed_minutes",
    "self_diffcalc_sleepperiod_minutes",
    "self_diffcalc_totalsleeptime_minutes",
    "self_diffcalc_sleepefficiency_percent"
    # "avg_waso_estimate_am_minutes"  # Commented out as it requires num_waso_estimate_am
  )
  
  # Partition into found vs. missing
  found_vars <- expected_vars[expected_vars %in% names(data)]
  missing_vars <- expected_vars[!expected_vars %in% names(data)]
  
  cat(sprintf("\nFound %d of %d expected variables:\n", length(found_vars), length(expected_vars)))
  if (length(found_vars) > 0) {
    for (var in found_vars) {
      cat(sprintf("  [OK] %s\n", var))
    }
  }
  
  if (length(missing_vars) > 0) {
    cat("\n[MISSING] Missing variables:\n")
    for (var in missing_vars) {
      cat(sprintf("  [X] %s\n", var))
    }
  }
  
  # Check attributes -- confirms the calculation pipeline ran end-to-end
  if (!is.null(attr(data, "sleep_vars_calculated"))) {
    cat(sprintf("\n[OK] Sleep variables calculated: %s\n", attr(data, "sleep_vars_calculated")))
    cat(sprintf("[OK] Calculation timestamp: %s\n", attr(data, "calculation_timestamp")))
    cat(sprintf("[OK] Source dataframe: %s\n", attr(data, "source_dataframe")))
  } else {
    cat("\n[WARN] No calculation metadata found\n")
  }
  
  return(length(missing_vars) == 0)
}
