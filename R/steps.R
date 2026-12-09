#' Pipeline step adapters (wrapper layer)
#'
#' Every function here wraps ONE existing pipeline script from \code{v1.2.0}
#' without changing a line of its logic. The adapter is responsible only for:
#'   1. unboxing the data frame from the incoming \code{sleep_diary},
#'   2. calling the unchanged script function,
#'   3. timing the call and diffing rows/columns,
#'   4. calling \code{log_step()} so the flag ledger stays identical to v1.2.0,
#'   5. boxing the result back into a \code{sleep_diary}.
#'
#' This is the "wrapper-first" half of the v1.3.0 S3 migration. Once snapshot
#' tests pin each step's output, the bodies can be internalised one at a time
#' without the caller ever noticing.
#'
#' @name pipeline_steps
NULL

#' Run one step and record its provenance
#'
#' The single choke point every adapter goes through, so timing, column diffing,
#' ledger logging and validation are guaranteed to behave identically for all
#' steps rather than being re-implemented nine times.
#'
#' @param x A \code{sleep_diary} object.
#' @param step_id Character. Short ordered step id.
#' @param step_label Character. Human-readable step name.
#' @param fn Function taking a data frame and returning a data frame.
#' @param verbose Logical. Print progress. Defaults to the
#'   \code{sleepcleanr.verbose} option.
#' @return A new \code{sleep_diary} object.
#' @keywords internal
#' @noRd
.run_step <- function(x, step_id, step_label, fn,
                      verbose = getOption("sleepcleanr.verbose", TRUE)) {
  validate_sleep_diary(x)

  data_in <- x$data
  cols_in <- names(data_in)
  n_in <- nrow(data_in)

  t0 <- Sys.time()
  data_out <- fn(data_in)
  elapsed <- as.numeric(difftime(Sys.time(), t0, units = "secs")) * 1000

  if (!is.data.frame(data_out)) {
    stop(sprintf(paste0("Step %s (%s) returned a %s, not a data frame. ",
                        "The wrapper layer requires every step to return ",
                        "the working data frame."),
                 step_id, step_label, paste(class(data_out), collapse = "/")),
         call. = FALSE)
  }

  # Keep the v1.2.0 ledger behaviour byte-for-byte.
  log_step(data_out, step_id, step_label, x$cfg, verbose = verbose)

  history <- c(x$history, list(x$step))
  out <- new_sleep_diary(
    data       = data_out,
    step_id    = step_id,
    step_label = step_label,
    cfg        = x$cfg,
    history    = history,
    extra      = list(
      n_rows_in   = n_in,
      cols_added  = setdiff(names(data_out), cols_in),
      duration_ms = elapsed
    )
  )
  validate_sleep_diary(out)
}

# ---------------------------------------------------------------------------
# Step 2: parse timestamp strings into POSIXct + *_checkforerrors flags
# ---------------------------------------------------------------------------

#' Step 2 -- parse timestamps
#'
#' @param x A \code{sleep_diary} object.
#' @param vars Character vector of timestamp variables to process.
#' @param tz IANA time zone the diary times were written in. \code{NULL} (the
#'   default) uses the config value \code{data.timezone}, then
#'   \code{getOption("sleepcleanr.timezone", "America/Los_Angeles")}.
#' @return A \code{sleep_diary} object.
#' @examples
#' cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
#' raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
#' owd <- setwd(tempdir())
#' x <- new_sleep_diary(raw, cfg = cfg)
#' x <- step_process_timestamps(x)
#' setwd(owd)
#' x
#' x$step$label
#' @export
step_process_timestamps <- function(x,
                                    vars = c("time_bed_am", "time_sleep_am",
                                             "time_awake_am", "time_getup_am",
                                             "caffeinetoday_PM", "alcoholtoday_PM",
                                             "nicotine_amount_pm", "cannabis_amount_pm"),
                                    tz = NULL) {
  if (is.null(tz) && !is.null(x$cfg)) {
    tz <- config_get(x$cfg, "data.timezone", NULL)
  }
  .run_step(x, "2", "Process timestamps", function(df) {
    for (varname in vars) {
      df <- process_timestamp(df, varname = varname, format = "timestamp", tz = tz)
    }
    df
  })
}

# ---------------------------------------------------------------------------
# Step 3: parse duration/interval strings into numeric minutes
# ---------------------------------------------------------------------------

#' Step 3 -- parse interval durations
#'
#' @param x A \code{sleep_diary} object.
#' @param vars Character vector of interval variables to process.
#' @return A \code{sleep_diary} object.
#' @examples
#' cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
#' raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
#' owd <- setwd(tempdir())
#' x <- new_sleep_diary(raw, cfg = cfg)
#' x <- step_process_timestamps(x)
#' x <- step_process_intervals(x)
#' setwd(owd)
#' x
#' x$step$label
#' @export
step_process_intervals <- function(x,
                                   vars = c("duration_totalmin_sol_estimate_am",
                                            "duration_totalmin_waso_estimate_am",
                                            "duration_totalmin_napstoday_PM",
                                            "exercisetoday_PM_totalmin_Light",
                                            "exercisetoday_PM_totalmin_Moderate",
                                            "exercisetoday_PM_totalmin_Vigorous",
                                            "exercisetoday_PM_totalmin_Strength")) {
  .run_step(x, "3", "Process intervals", function(df) {
    if (!is.function(process_interval)) return(df)
    for (varname in vars) {
      df <- process_interval(df, varname = varname, format = "interval_hhmm", cfg = x$cfg)
    }
    df
  })
}

# ---------------------------------------------------------------------------
# Step 4: normalise the bed -> sleep -> awake -> getup sequence
# ---------------------------------------------------------------------------

#' Step 4 -- normalise sleep time sequence
#'
#' @param x A \code{sleep_diary} object.
#' @param flip_gap_hours Numeric. Gap above which an AM/PM flip is applied.
#'   Defaults to the configured \code{timestamp.sequence.max_gap_hours}, or 12.
#' @param swap_threshold_hours Numeric. Absolute gap below which a minor
#'   order error is corrected by swapping the pair. Defaults to the
#'   configured \code{normalize.swap_threshold_hours}, or 3.
#' @return A \code{sleep_diary} object.
#' @examples
#' cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
#' raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
#' owd <- setwd(tempdir())
#' x <- new_sleep_diary(raw, cfg = cfg)
#' x <- step_process_timestamps(x)
#' x <- step_process_intervals(x)
#' x <- step_normalize_sequence(x)
#' setwd(owd)
#' x
#' x$step$label
#' @export
step_normalize_sequence <- function(x, flip_gap_hours = NULL, swap_threshold_hours = NULL) {
  if (is.null(flip_gap_hours)) {
    flip_gap_hours <- tryCatch(cfg_get("timestamp.sequence.max_gap_hours", 12, cfg = x$cfg),
                               error = function(e) 12)
  }
  if (is.null(swap_threshold_hours)) {
    swap_threshold_hours <- tryCatch(cfg_get("normalize.swap_threshold_hours", 3, cfg = x$cfg),
                                     error = function(e) 3)
  }
  .run_step(x, "4", "Normalize sequence", function(df) {
    normalize_sleep_time_sequence(AM_rawdata = df,
                                  flip_gap_hours = flip_gap_hours,
                                  swap_threshold_hours = swap_threshold_hours)
  })
}

# ---------------------------------------------------------------------------
# Step 6: apply human correction decisions and recalculate
# ---------------------------------------------------------------------------

#' Step 6 -- apply manual corrections
#'
#' @param x A \code{sleep_diary} object.
#' @param corrections_df Data frame of manual error corrections.
#' @param manual_unusual_df Data frame of manual unusual-pattern decisions.
#' @return A \code{sleep_diary} object.
#' @examples
#' cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
#' raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
#' owd <- setwd(tempdir())
#' x <- new_sleep_diary(raw, cfg = cfg)
#' x <- step_process_timestamps(x)
#' x <- step_process_intervals(x)
#' x <- step_normalize_sequence(x)
#' x <- step_apply_corrections(x, data.frame(), data.frame())
#' setwd(owd)
#' x
#' x$step$label
#' @export
step_apply_corrections <- function(x, corrections_df, manual_unusual_df) {
  .run_step(x, "6", "Manual corrections", function(df) {
    res <- apply_manual_corrections_and_recalculate(
      ema_data          = df,
      corrections_df    = corrections_df,
      manual_unusual_df = manual_unusual_df
    )
    res$corrected_ema_data
  })
}

# ---------------------------------------------------------------------------
# Step 6.5: numeric duration corrections and human acceptances
# ---------------------------------------------------------------------------

#' Step 6.5 -- apply duration corrections
#'
#' Chains the correction appliers: nap/exercise, then sleep-metric durations
#' (manual file), then the clock-time rule for reinterpreted SOL / WASO text,
#' then human metric acceptances.
#'
#' @param x A \code{sleep_diary} object.
#' @return A \code{sleep_diary} object.
#' @examples
#' cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
#' raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
#' owd <- setwd(tempdir())
#' x <- new_sleep_diary(raw, cfg = cfg)
#' x <- step_process_timestamps(x)
#' x <- step_process_intervals(x)
#' x <- step_normalize_sequence(x)
#' x <- step_apply_corrections(x, data.frame(), data.frame())
#' x <- step_apply_duration_corrections(x)
#' setwd(owd)
#' x
#' x$step$label
#' @export
step_apply_duration_corrections <- function(x) {
  .run_step(x, "6.5", "Duration corrections", function(df) {
    df <- apply_nap_exercise_corrections(df, cfg = x$cfg)
    df <- apply_sleep_metric_duration_corrections(df, cfg = x$cfg)
    df <- apply_duration_clock_rule(df, cfg = x$cfg)
    df <- apply_metric_review_acceptances(df, cfg = x$cfg)
    df
  })
}

# ---------------------------------------------------------------------------
# Step 7: derive SOL / TST / sleep efficiency plus the public contract columns
# ---------------------------------------------------------------------------

#' Step 7 -- compute derived sleep metrics
#'
#' Produces the four public contract columns introduced in v1.2.0
#' (\code{sleep_efficiency_pct}, \code{sol_h}, \code{waso_h},
#' \code{sleep_duration_h}) that the flag evaluators consume.
#'
#' @param x A \code{sleep_diary} object.
#' @return A \code{sleep_diary} object.
#' @examples
#' cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
#' raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
#' owd <- setwd(tempdir())
#' x <- new_sleep_diary(raw, cfg = cfg)
#' x <- step_process_timestamps(x)
#' x <- step_process_intervals(x)
#' x <- step_normalize_sequence(x)
#' x <- step_apply_corrections(x, data.frame(), data.frame())
#' x <- step_apply_duration_corrections(x)
#' x <- step_compute_metrics(x)
#' setwd(owd)
#' x
#' x$step$label
#' @export
step_compute_metrics <- function(x) {
  .run_step(x, "7", "Compute metrics", function(df) {
    calculate_sleep_time_vars_end(df, cfg = x$cfg)
  })
}

#' Assert that a sleep_diary carries the public contract columns
#'
#' The interface contract Step 7 promises downstream consumers. Kept separate
#' from \code{step_compute_metrics()} so tests can assert the contract without
#' re-running the step.
#'
#' @param x A \code{sleep_diary} object or data frame.
#' @param error Logical. If TRUE (default) raise on a missing column; if FALSE
#'   return the missing names.
#' @return Character vector of missing columns, invisibly.
#' @examples
#' cfg <- load_config(system.file("extdata", "synthetic_config.yaml", package = "sleepcleanr"))
#' raw <- readRDS(system.file("extdata", "synthetic_sleep_data.rds", package = "sleepcleanr"))
#' owd <- setwd(tempdir())
#' invisible(utils::capture.output(
#'   cleaned <- as.data.frame(run_cleaning_chain(raw, cfg = cfg, verbose = FALSE))
#' ))
#' setwd(owd)
#' # Return the missing columns instead of stopping
#' assert_contract_columns(cleaned, error = FALSE)
#' # A data frame with no pipeline columns fails the contract
#' assert_contract_columns(data.frame(pid = 1), error = FALSE)
#' @export
assert_contract_columns <- function(x, error = TRUE) {
  df <- if (is_sleep_diary(x)) x$data else x
  required <- c("sleep_efficiency_pct", "sol_h", "waso_h", "sleep_duration_h")
  missing <- setdiff(required, names(df))
  if (length(missing) && isTRUE(error)) {
    stop("Contract columns missing after Step 7: ",
         paste(missing, collapse = ", "),
         "\nThese are produced by calculate_sleep_time_vars_end() and are ",
         "consumed by the flag evaluators in flag_standards.R.",
         call. = FALSE)
  }
  invisible(missing)
}
