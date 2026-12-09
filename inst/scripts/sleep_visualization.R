# ============================================================================
# SLEEP DATA ANALYSIS - COMPLETE COMBINED VERSION
# ============================================================================
# 
# DATA SOURCE HIERARCHY:
# ============================================================================
# Figure numbers are F numbers: the number in the file name, the in-figure
# title and the card heading in vignettes/figure-reference.Rmd are the same.
# They follow the two sections of that page:
#
#   F01-F16:  pipeline-cleaning figures (records kept) on `corrected_ema_data`
#             (post-correction final data). F06-F14 read the auto-detection
#             output from checkforerrors_processing.R instead.
#   F17-F21:  pipeline-cleaning reversal/clock-time families, on `corrected_ema_data`;
#             F20 reads the synthetic injection table in inst/extdata instead
#   F22-F37:  research-ready figures, on `corrected_ema_data`
#
# F01: pipeline record flow diagram (post-correction)
# F14: auto-detected issues dashboard (raw algorithm output)
# ============================================================================
# OVERVIEW
# ============================================================================
# Data sources:
#   - F01-F16, F17-F21, F22-F37: corrected_ema_data (post-correction final data)
#   - F06-F14 also read checkforerrors_processed (pre-correction auto-detection)
#   - F31-F34 also read the substance-use columns of corrected_ema_data
# 
# File output: All figures saved as PNG files in the working directory
# 
# Color scheme:
#   - Orange-red (#D32F2F, #FF8C00): flagged/problematic data
#   - Blue-gray (#2E7D32, #1976D2): clean/acceptable data
# ============================================================================

# Load required libraries
library(ggplot2)
library(dplyr)
library(tidyr)
library(patchwork)
library(lubridate)
library(RColorBrewer)
library(gridExtra)
library(grid)

# Set global theme
theme_set(theme_minimal(base_size = 14))

# --------------------------------------------------------------------------
# Colour palette: Okabe-Ito (colour-blind safe). One place to change colours.
# Roles used across figures (kept from the earlier colours, only the values moved):
#   green = clean / no change       orange = algorithm fixed / minor issue
#   blue  = fixed by hand / "other"  vermillion = error / major issue
#   pink  = accepted unusual / amount flags   grey = neutral / not applicable
# --------------------------------------------------------------------------
sc_palette <- c(
  green = "#009E73", green_light = "#7FCDB6", orange = "#E69F00", blue = "#0072B2",
  sky = "#56B4E9", vermillion = "#D55E00", vermillion_tint = "#F6D3BF", pink = "#CC79A7",
  yellow = "#F0E442", grey = "#7F7F7F", grey_dark = "#4D4D4D", grey_light = "#BFBFBF",
  ink = "#1A1A1A")
sc_col <- function(...) unname(sc_palette[c(...)])
# Categorical fill for a factor with no fixed meaning (replaces RColorBrewer "Set2")
scale_fill_sc <- function(...) {
  ggplot2::scale_fill_manual(values = sc_col("blue", "orange", "green", "pink", "sky", "vermillion", "grey"), ...)
}

# Journal-style theme for figures drawn at final print size (183 mm wide): Helvetica,
# 9 pt bold title, 8 pt labels, 7 pt tick labels and notes, no grid, thin axis lines,
# bold lower-case panel tags. The figure title stays on the figure. Used by the figures
# that have been redrawn at that size (F01, F22); the others keep the global theme above.
theme_nature <- function(base_size = 8) {
  ggplot2::theme_classic(base_size = base_size, base_family = "Helvetica") %+replace%
    ggplot2::theme(
      axis.line   = ggplot2::element_line(linewidth = 0.25, colour = sc_col("ink")),
      axis.ticks  = ggplot2::element_line(linewidth = 0.25, colour = sc_col("ink")),
      axis.text   = ggplot2::element_text(size = base_size - 1, colour = sc_col("ink")),
      axis.title  = ggplot2::element_text(size = base_size),
      plot.title    = ggplot2::element_text(size = base_size + 1, face = "bold", hjust = 0, margin = ggplot2::margin(b = 2)),
      plot.subtitle = ggplot2::element_text(size = base_size - 1, colour = sc_col("grey_dark"), hjust = 0,
                                            margin = ggplot2::margin(b = 4)),
      plot.caption  = ggplot2::element_text(size = base_size - 1, colour = sc_col("grey_dark"), hjust = 0),
      plot.tag    = ggplot2::element_text(size = base_size + 2, face = "bold"),
      legend.title = ggplot2::element_text(size = base_size),
      legend.text  = ggplot2::element_text(size = base_size - 1),
      legend.key.size = grid::unit(3, "mm"),
      plot.margin = ggplot2::margin(3, 4, 3, 3), complete = TRUE)
}
.sc_mm <- function(pt) pt / ggplot2::.pt   # ggplot text size (mm) for a font size in pt

# Config: use defaults if not running inside run_pipeline()
if (!exists("pipeline_config")) { pipeline_config <- list() }
if (!exists(".sc_step5_thresholds", mode = "function")) {
  .sc_step5_thresholds <- function(cfg = NULL) list(bed_sleep_error = 7, sleep_awake_error = 24, bed_sleep_unusual = 3)
}
.thr5 <- .sc_step5_thresholds(pipeline_config)

# ============================================================================
# AUTO-SAVE SETUP
# ============================================================================
# One directory per dataset, overwritten on every run -- no timestamped folders
# piling up. The name carries BOTH a human-readable tag and the row count:
#
#   output/latest_visualization_real_n13990/
#   latest_visualization_synth_n280/
#
# The tag says which dataset this is (a colleague can read it without being
# told); the row count is the fact that backs the tag up, and keeps a synthetic
# test run from overwriting real-data figures. On 2026-08-06 a devtools::test()
# run did exactly that, and only a distinct directory name saved the output.
#
# The base directory is configurable: only a run whose data_tag resolves to
# "real" defaults to output/ (kept with the delivered datasets). "synth" AND
# "unknown" (tag could not be determined) both default to the project root,
# outside output/ -- fail-closed, so nothing lands in the real-data zone
# unless it was positively confirmed as real. See output.figure.root_dir /
# output.figure.synth_root_dir in the config. figure_run_dir() (R/config.R)
# resolves the final path.
#
# IMPORTANT: .gitignore must match "latest_visualization*/" (with the star), or
# these directories are committed. Real data must never reach GitHub. Moving
# synth/unknown runs out of output/ is ONLY about preventing overwrite -- it
# does not make them git-tracked; that same gitignore pattern has no path
# anchor and still catches them at the project root.
#
# verification/ is a SEPARATE, stable directory tree (see verification_dir
# below and verification_run_dir() in R/config.R) -- it is not nested inside
# this wiped-every-run directory, so it survives reruns with no special
# rescue logic.
#
# Data guard: this script can only visualize data that a prior pipeline run
# left in memory. If nothing was loaded (e.g. run_visualization() called before
# run_pipeline()), fail fast BEFORE creating the output directory -- otherwise a
# stranded empty output/latest_visualization_real/ shell is left behind.
# NOTE: plain exists() (no envir=) checks the source() environment, which is
# run_pipeline's frame during a real run (the run's objects are restored into it).
if (!exists("ema_data_release_timecalc")) {
  stop("No pipeline data in memory. Run run_pipeline() (or 00_MAIN_entry.R) ",
       "first so it loads the data, then re-run the visualization.")
}

.n_records <- if (exists("corrected_ema_data"))
  nrow(get("corrected_ema_data")) else NA_integer_

# The tag is data.tag from the config, or the answer the person gave when the
# run started (see resolve_data_tag() in R/config.R). It is never guessed.
.rds_name <- tryCatch(
  basename(cfg_get("data.files.main", "", cfg = pipeline_config)),
  error = function(e) ""
)
.data_tag_info <- .sc_get("data_tag_info")
if (is.null(.data_tag_info)) .data_tag_info <- resolve_data_tag(pipeline_config)
.data_tag <- .data_tag_info$tag

output_dir <- figure_run_dir(cfg = pipeline_config, data_tag = .data_tag,
                             n_records = .n_records)

# verification_dir is a SIBLING of output_dir, not a child of it (see
# verification_run_dir() in R/config.R). Root-cause fix, 2026-08-11: this
# directory used to be nested inside output_dir and had to be rescued around
# the wipe below with a rename-out/rename-back dance. That dance was the only
# thing protecting it, and on 2026-08-11 a wipe ran before the dance existed
# and permanently, unrecoverably deleted that day's verification report (see
# the "History note" in verification_dir/VERIFICATION_*.md). Putting
# verification_dir outside the wiped path removes the failure mode instead of
# guarding it -- nothing below can reach it, so nothing needs to preserve it.
verification_dir <- verification_run_dir(cfg = pipeline_config, data_tag = .data_tag,
                                         n_records = .n_records)
dir.create(verification_dir, recursive = TRUE, showWarnings = FALSE)

if (dir.exists(output_dir)) unlink(output_dir, recursive = TRUE)
dir.create(file.path(output_dir, "pipeline_cleaning"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(output_dir, "research_ready"),    recursive = TRUE, showWarnings = FALSE)

# ── Bland-Altman advisory plots (self-reported vs pipeline-computed SOL/WASO) ──
# Regenerated on every run from THIS run's corrected_ema_data, via
# validate_thresholds() (R/bland_altman.R), which already knows the correct
# reported/computed column pairs. Previously these two PNGs were one-off
# artifacts from a 2026-08-06 manual analysis that nothing ever refreshed --
# they sat in verification/ looking like current output while actually being
# almost a week stale relative to the run they appeared to belong to, with no
# record anywhere of when or how they were made. Generating them here fixes
# that at the root: whatever is in verification_dir now really did come from
# this run. Wrapped in tryCatch so a plotting failure here degrades gracefully
# (skips the plots, logs why) instead of aborting the whole visualization run.
if (exists("corrected_ema_data")) {
  .ba_result <- tryCatch(
    validate_thresholds(get("corrected_ema_data"), cfg = pipeline_config),
    error = function(e) {
      cat(sprintf("⚠ Bland-Altman validation skipped: %s\n", conditionMessage(e)))
      NULL
    }
  )
  if (!is.null(.ba_result)) {
    .ba <- attr(.ba_result, "bland_altman")
    if (!is.null(.ba$sol$plot)) {
      ggsave(file.path(verification_dir, "bland_altman_sol.png"), .ba$sol$plot,
             width = 8, height = 6, dpi = 150)
    }
    if (!is.null(.ba$waso$plot)) {
      ggsave(file.path(verification_dir, "bland_altman_waso.png"), .ba$waso$plot,
             width = 8, height = 6, dpi = 150)
    }
    write.csv(.ba_result, file.path(verification_dir, "threshold_validation.csv"), row.names = FALSE)
    cat(sprintf("✓ Bland-Altman plots + threshold_validation.csv written to %s/\n", verification_dir))
  }
}
cat(sprintf("\nFigures auto-saving to: %s/\n", output_dir))

# ----------------------------------------------------------------------------
# Explicit default graphics device (2026-09-17 fix)
# ----------------------------------------------------------------------------
# WHY: every print(pN) call below draws to R's CURRENT graphics device. When
# this script runs non-interactively (Rscript / run.sh), nothing opens a
# device first, so R silently opens its own default device -- a PDF at its
# built-in 7x7in size -- completely independent of each figure's real
# save_png()/ggsave() dimensions (14x9in by default). The result was an
# unrequested Rplots.pdf: a ~27-page, 7x7in collation where wide legends,
# long subtitles, and dense tables get clipped or crowded (e.g. Figure F10's
# two-legend layout: subtitle and the "Duration Type" legend both run off
# the edge of the tiny page). The actual named PNG deliverables
# (pipeline_cleaning/*.png, research_ready/*.png, saved via ggsave() at
# their own correct size) were never affected by this -- confirmed by
# comparing F04.png (clean) against the same figure's
# page in Rplots.pdf (subtitle and legend clipped).
#
# Fix: open the default device ourselves, sized to match save_png()'s own
# default, and write it into output_dir under a real name instead of
# wherever Rscript happened to be invoked from. This also makes the
# collation useful for once -- a same-size, non-clipped, flip-through PDF
# of every figure in generation order.
# ----------------------------------------------------------------------------
.default_device_opened <- FALSE
if (!interactive()) {
  .pdf_w <- cfg_get("output.figure.width_inches", 14, cfg = pipeline_config)
  .pdf_h <- cfg_get("output.figure.height_inches", 9, cfg = pipeline_config)
  grDevices::pdf(file.path(output_dir, "all_figures_review.pdf"), width = .pdf_w, height = .pdf_h)
  .default_device_opened <- TRUE
  cat(sprintf("✓ Review PDF collation: %s/all_figures_review.pdf (%.0fx%.0fin per page, matches saved figures)\n",
              output_dir, .pdf_w, .pdf_h))
}

# ----------------------------------------------------------------------------
# Per-figure skip-reason registry (2026-09-17)
# ----------------------------------------------------------------------------
# WHY: some figures don't generate a PNG when their guard condition fails
# this run (e.g. no data of the relevant type) -- several of these had NO
# else branch at all, so a missing figure gave no indication whether that's
# expected (e.g. "review queue empty, nothing to plot" -- a GOOD outcome)
# or a real problem. This registry is filled in as figures skip; at the end
# of the script (see FIGURES NOT GENERATED THIS RUN) every actually-missing
# PNG is checked against output_dir and listed with whatever reason was
# recorded here, so a missing figure always comes with an explanation
# instead of a silent gap in the contact sheet.
# ----------------------------------------------------------------------------
.fig_skip_reason <- list()
.mark_skip <- function(file_key, reason) {
  .fig_skip_reason[[file_key]] <<- reason
}

# Write each figure ONCE, into its classified subfolder.
# Previously every figure was written twice (flat copy + subfolder copy) and the
# whole run directory was then copied into latest_visualization/, so ~30 figures
# became ~90 files. Nothing referenced the flat copy: make_figure_index.R
# addresses every figure as "<subdir>/<name>.png", and the README links to the
# folders rather than to individual files.
save_png <- function(plot, name, w = NULL, h = NULL, subdir = NULL, chars_per_inch = 9.5, dpi = NULL) {
  w  <- if (is.null(w)) cfg_get("output.figure.width_inches", 14, cfg = pipeline_config) else w
  h  <- if (is.null(h)) cfg_get("output.figure.height_inches", 9, cfg = pipeline_config) else h
  if (is.null(dpi)) dpi <- cfg_get("output.figure.dpi", 150, cfg = pipeline_config)
  rel  <- if (is.null(subdir)) paste0(name, ".png") else file.path(subdir, paste0(name, ".png"))
  path <- file.path(output_dir, rel)
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  # Long subtitles/captions ran off the right edge of the canvas (Figs 3, 4,
  # 4B, 6, 7, 13C, 13D, 20, 20B, R26). Wrap them to the figure width here so
  # every figure is covered without editing each labs() call. ~9.5 chars/inch
  # is conservative for 8-10pt text.
  # PNG devices on non-UTF-8 locales (CRAN's Windows check machines) hard-fail
  # on characters they cannot encode; transliterate before the text reaches
  # the device. Source-level strings are already ASCII; this also covers
  # dynamically built subtitles and captions.
  .fig_ascii <- function(x) {
    if (!is.character(x)) return(x)
    for (.m in list(c("\u2264","<="), c("\u2265",">="), c("\u2192","->"),
                    c("\u2212","-"), c("\u2014","-"), c("\u2013","-"),
                    c("\u00d7","x"), c("\u2260","!="), c("\u00b1","+/-"))) x <- gsub(.m[[1]], .m[[2]], x, fixed = TRUE)
    x
  }
  .wrap_txt <- function(x) {
    if (!is.character(x) || length(x) != 1 || is.na(x)) return(x)
    x <- .fig_ascii(x)
    paste(vapply(strsplit(x, "\n", fixed = TRUE)[[1]],
                 function(l) paste(strwrap(l, width = floor(w * chars_per_inch)), collapse = "\n"),
                 character(1)), collapse = "\n")
  }
  if (inherits(plot, "patchwork")) {
    ann <- plot$patches$annotation
    if (is.character(ann$subtitle)) plot <- plot + patchwork::plot_annotation(subtitle = .wrap_txt(ann$subtitle))
    if (is.character(ann$caption))  plot <- plot + patchwork::plot_annotation(caption  = .wrap_txt(ann$caption))
  } else if (inherits(plot, "ggplot")) {
    lb <- plot$labels
    if (is.character(lb$subtitle)) plot <- plot + ggplot2::labs(subtitle = .wrap_txt(lb$subtitle))
    if (is.character(lb$caption))  plot <- plot + ggplot2::labs(caption  = .wrap_txt(lb$caption))
  }
  # The dropped rows are the skipped_na population (records with no computable
  # duration) -- structural, not a defect. Muffle exactly that notice so real
  # warnings still surface.
  withCallingHandlers(
    ggsave(path, plot, width = w, height = h, dpi = dpi, limitsize = FALSE),
    warning = function(w) {
      if (grepl("^Removed .* rows containing", conditionMessage(w)))
        invokeRestart("muffleWarning")
    }
  )
}

# ============================================================================
# FUNCTION: apply_sleep_metrics (local helper for classified subsets)
# ============================================================================
# Purpose: Calculate derived sleep metrics from corrected timestamps
# Input: Dataframe with time_bed_corrected, time_sleep_corrected, etc.
# Output: Dataframe with added sleep metrics (sol, tst, se, etc.)
# ============================================================================
apply_sleep_metrics <- function(data) {
  
  data_name <- deparse(substitute(data))
  cat(sprintf("\n=== Calculating sleep time variables for: %s ===\n", data_name))
  
  required_cols <- c(
     "time_bed_corrected",
     "time_sleep_corrected", 
     "time_awake_corrected",
     "time_getup_corrected",
     # "num_waso_estimate_am",  # OPTIONAL — may not be in source data
     "duration_totalmin_sol_estimate_am_mincalc",
     "duration_totalmin_waso_estimate_am_mincalc"
   )
   
   missing_cols <- setdiff(required_cols, names(data))
   
   if (length(missing_cols) > 0) {
     stop(sprintf("\n❌ Missing required columns in %s: %s", data_name, paste(missing_cols, collapse = ", ")))
   }
   
   cat(sprintf("\n✓ All required columns found in %s\n", data_name))

   if (!"duration_totalmin_waso_estimate_am_checkforerrors" %in% names(data)) {
     data$duration_totalmin_waso_estimate_am_checkforerrors <- FALSE
   }
  if (!"duration_totalmin_sol_estimate_am_checkforerrors" %in% names(data)) {
    data$duration_totalmin_sol_estimate_am_checkforerrors <- FALSE
  }
  # WASO = 0 when nothing was typed in the WASO-duration item AND the person
  # reported 0 night awakenings (same rule as R/sleep_time_metrics.R).
  data$.waso_none_reported <- if (all(c("duration_totalmin_waso_estimate_am", "num_waso_estimate_am") %in% names(data))) {
    (is.na(trimws(as.character(data$duration_totalmin_waso_estimate_am))) |
       trimws(as.character(data$duration_totalmin_waso_estimate_am)) == "") &
      suppressWarnings(as.numeric(as.character(data$num_waso_estimate_am))) %in% 0
  } else rep(FALSE, nrow(data))

  cleaned_data <- data %>%
    mutate(self_diffcalc_sol_minutes = as.numeric(difftime(time_sleep_corrected, time_bed_corrected, units = "mins"))) %>%
    mutate(self_diffcalc_totaltrysleep_minutes = as.numeric(difftime(time_awake_corrected, time_sleep_corrected, units = "mins"))) %>%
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
    mutate(self_diffcalc_timeinbed_minutes = as.numeric(difftime(time_getup_corrected, time_bed_corrected, units = "mins"))) %>%
    mutate(self_diffcalc_sleepperiod_minutes = as.numeric(difftime(time_awake_corrected, self_diffcalc_sleeponset, units = "mins"))) %>%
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
     mutate(self_diffcalc_totalsleeptime_minutes = if_else(
      is.na(time_getup_corrected), NA_real_,
      self_diffcalc_sleepperiod_minutes - duration_totalmin_waso_estimate_am_mincalc_used
    )) %>%
     mutate(self_diffcalc_sleepefficiency_percent = self_diffcalc_totalsleeptime_minutes / self_diffcalc_totaltrysleep_minutes) %>%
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
   
   cleaned_data$.waso_none_reported <- NULL
   return(cleaned_data)
}

# ============================================================================
# FUNCTION: Add Data Quality Flags (for additional quality assessment)
# ============================================================================
# Purpose: Add flag columns for data quality assessment
# Input: Dataframe with sleep_duration_h, sol_h, waso_h, sleep_efficiency_pct
# Output: Dataframe with added flag columns
# ============================================================================
add_quality_flags <- function(data) {
  
  if(!"sleep_duration_h" %in% names(data)) {
    warning("sleep_duration_h not found, skipping flags")
    return(data)
  }
  
  # If flag_severity already computed (by Step 7), skip recomputation
  if (!"flag_severity" %in% names(data)) {
    .cfg <- pipeline_config
    data$flag_severity <- eval_flag_severity(data, .cfg)
    data$flag_duration_extreme <- eval_duration_extreme(data, .cfg)
  }
  
  data <- data %>%
    mutate(
      flag_poor_efficiency = ifelse(!is.na(sleep_efficiency_pct),
        sleep_efficiency_pct < cfg_get("classification.flag_severity.poor_efficiency_threshold_pct", 70, cfg = pipeline_config), FALSE),
      flag_high_sol = ifelse(!is.na(sol_h),
        sol_h > cfg_get("classification.flag_severity.high_sol_threshold_hours", 1, cfg = pipeline_config), FALSE),
      flag_high_waso = ifelse(!is.na(waso_h),
        waso_h > cfg_get("classification.flag_severity.high_waso_threshold_hours", 1.5, cfg = pipeline_config), FALSE),
      
      flag_sleep_calculation_issue = ifelse(
        !is.na(self_diffcalc_sol_minutes) & !is.na(duration_totalmin_sol_estimate_am_mincalc),
        abs(self_diffcalc_sol_minutes - duration_totalmin_sol_estimate_am_mincalc) > 30,
        FALSE
      )
    )
  
  return(data)
}

# ============================================================================
# STEP 1: DATA PREPARATION
# ============================================================================
# NOTE: F01-F05, F17-F21 and F22-F37 use `corrected_ema_data` (final corrected data, post-correction)
#       F06 and F10-F14 use `checkforerrors_df` from checkforerrors_processing.R (auto-detection, pre-correction)
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 1: DATA PREPARATION\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")

# Check if ema_data_release_timecalc exists
if(!exists("ema_data_release_timecalc")) {
  stop("❌ ema_data_release_timecalc not found! Please load your data first.")
}

# Create clean_df from ema_data_release_timecalc
clean_df <- ema_data_release_timecalc
cat(sprintf("\n✓ clean_df created with %d rows\n", nrow(clean_df)))

# Required duration columns for sleep metrics. Do not synthesize missing
# durations as zero; that would turn unknown input into false sleep facts.
missing_cols_list <- c(
  # "num_waso_estimate_am",  # OPTIONAL — may not be in source data
  "duration_totalmin_sol_estimate_am_mincalc",
  "duration_totalmin_waso_estimate_am_mincalc"
)

has_sleep_duration_inputs <- function(df, df_name, required = FALSE) {
  missing <- setdiff(missing_cols_list, names(df))
  if(length(missing) > 0) {
    msg <- sprintf(
      "Missing required sleep duration columns in %s: %s. Refusing to fill unknown durations with zero.",
      df_name,
      paste(missing, collapse = ", ")
    )
    if(required) {
      stop(msg)
    }
    cat(sprintf("  ⚠ %s Skipping sleep metric recalculation for %s.\n", msg, df_name))
    return(FALSE)
  }
  TRUE
}

cat("\nChecking clean_df for required columns:\n")
has_sleep_duration_inputs(clean_df, "clean_df", required = TRUE)

cat("\nCalculating sleep variables for clean_df:\n")
clean_df <- apply_sleep_metrics(clean_df)

# Process unusual_df if it exists (from error_unusual_sleep_time_corrections.R)
if(exists("unusual_df") && is.data.frame(unusual_df) && nrow(unusual_df) > 0) {
  cat("\nProcessing unusual_df:\n")
  if(has_sleep_duration_inputs(unusual_df, "unusual_df")) {
    unusual_df <- apply_sleep_metrics(unusual_df)
  }
} else {
  cat("\n⚠ unusual_df not found or empty\n")
  unusual_df <- data.frame()
}

# Process error_df if it exists (from error_unusual_sleep_time_corrections.R)
if(exists("error_df") && is.data.frame(error_df) && nrow(error_df) > 0) {
  cat("\nProcessing error_df:\n")
  if(has_sleep_duration_inputs(error_df, "error_df")) {
    error_df <- apply_sleep_metrics(error_df)
  }
} else {
  cat("\n⚠ error_df not found or empty\n")
  error_df <- data.frame()
}

# ============================================================================
# STEP 2: CONVERT MINUTES TO HOURS
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 2: CONVERTING MINUTES TO HOURS\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")

clean_df <- clean_df %>%
  mutate(
    sleep_duration_h = self_diffcalc_totalsleeptime_minutes / 60,
    time_in_bed_h = self_diffcalc_timeinbed_minutes / 60,
    sol_h = self_diffcalc_sol_minutes / 60,
    waso_h = duration_totalmin_waso_estimate_am_mincalc_used / 60,
    sleep_efficiency_pct = self_diffcalc_sleepefficiency_percent * 100
  )
cat("✓ clean_df converted\n")

if(nrow(unusual_df) > 0 && "self_diffcalc_totalsleeptime_minutes" %in% names(unusual_df)) {
  unusual_df <- unusual_df %>%
    mutate(
      sleep_duration_h = self_diffcalc_totalsleeptime_minutes / 60,
      time_in_bed_h = self_diffcalc_timeinbed_minutes / 60,
      sol_h = self_diffcalc_sol_minutes / 60,
      waso_h = duration_totalmin_waso_estimate_am_mincalc_used / 60,
      sleep_efficiency_pct = self_diffcalc_sleepefficiency_percent * 100
    )
  cat("✓ unusual_df converted\n")
}

if(nrow(error_df) > 0 && "self_diffcalc_totalsleeptime_minutes" %in% names(error_df)) {
  error_df <- error_df %>%
    mutate(
      sleep_duration_h = self_diffcalc_totalsleeptime_minutes / 60,
      time_in_bed_h = self_diffcalc_timeinbed_minutes / 60,
      sol_h = self_diffcalc_sol_minutes / 60,
      waso_h = duration_totalmin_waso_estimate_am_mincalc_used / 60,
      sleep_efficiency_pct = self_diffcalc_sleepefficiency_percent * 100
    )
  cat("✓ error_df converted\n")
}

# ============================================================================
# STEP 3: APPLY QUALITY FLAGS
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 3: APPLYING DATA QUALITY FLAGS\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")

if(exists("clean_df") && nrow(clean_df) > 0) {
  clean_df <- add_quality_flags(clean_df)
  cat("\n✓ Quality flags added to clean_df\n")
}

# ============================================================================
# STEP 4: GET CHECKFORERRORS OUTPUT (Auto-detection)
# ============================================================================
cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 4: PREPARING CHECKFORERRORS DATA (Auto-detection)\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")

# Initialize checkforerrors_df as NULL
checkforerrors_df <- NULL

# Check if review_output already exists (from checkforerrors_processing.R)
if (exists("review_output") && is.list(review_output) && 
    "checkforerrors_df" %in% names(review_output)) {
  cat("\n✓ Using existing review_output from checkforerrors_processing.R\n")
  checkforerrors_df <- review_output$checkforerrors_df
  data_with_flags <- review_output$data_with_flags  # optional, not used later
} else if (exists("generate_review_flags")) {
  # Fallback: run generate_review_flags if function exists
  cat("\n⚠ review_output not found, but generate_review_flags exists. Running it...\n")
  review_output <- generate_review_flags(ema_data_release_timecalc)
  if (!is.null(review_output) && is.list(review_output) && 
      "checkforerrors_df" %in% names(review_output)) {
    checkforerrors_df <- review_output$checkforerrors_df
  }
} else {
  cat("\n⚠ Neither review_output nor generate_review_flags found.\n")
  cat("  Please run checkforerrors_processing.R first.\n")
  checkforerrors_df <- data.frame()
}

# Explains, in one place, WHY F06 and F10-F14 are absent. Two situations produce
# an identical-looking output directory but mean opposite things:
#
#   (a) the detector raised candidates and a human cleared every one -> finished
#   (b) the detector could not run, or produced nothing usable       -> broken
#
# Printing a bare "skipping" for both is how a COMPLETED human review ends up
# looking like a failure. On the real dataset (2026-08-06) auto-detection raised
# 103 candidates and all 103 had already been accepted by a reviewer, leaving an
# empty queue -- a good result that read like missing figures.
.explain_no_review_figures <- function() {
  ro  <- get0("review_output", ifnotfound = NULL)
  aud <- if (is.list(ro)) ro$review_audit else NULL

  if (is.null(aud) || is.null(aud$n_flagged)) {
    cat("  Why: no review audit was returned by checkforerrors_processing.R,\n")
    cat("       so the reason cannot be determined. Treat this as a problem.\n")
    return(invisible(FALSE))
  }

  if (aud$n_flagged == 0) {
    cat("  Why: auto-detection raised no candidate records on this dataset.\n")
    cat("  Meaning: nothing was suspicious enough to queue for human review.\n")
    cat("  F06 and F10-F14 plot that queue, so there is nothing to draw.\n")
  } else if (aud$n_pending == 0) {
    # n_flagged and n_accepted are NOT nested: n_flagged counts distinct rows
    # raised by THIS run, n_accepted counts rows cleared by the standing
    # acceptance file, which also covers rows this run never raised. Printing
    # "accepted X of them" made n_accepted > n_flagged read as nonsense.
    cat(sprintf("  Why: auto-detection raised %d candidate record(s) in this run.\n",
                aud$n_flagged))
    cat(sprintf("       The standing acceptance list cleared %d record(s) as\n",
                aud$n_accepted))
    cat("       'reviewed, not an error' (manual_metric_review_acceptances.csv).\n")
    cat("       That list is broader than this run's candidates, so the two\n")
    cat("       counts are not nested -- every candidate was covered by it.\n")
    cat("  Records still awaiting human review: 0\n")
    cat("  Meaning: THE REVIEW IS COMPLETE. F06 and F10-F14 plot the outstanding\n")
    cat("  review queue; an empty queue is the finished state, not a missing figure.\n")
    cat(sprintf("  What to report: 'auto-detection proposed %d candidates, all\n",
                aud$n_flagged))
    cat("  human-reviewed, zero outstanding' -- a stronger statement than the figures.\n")
  } else if (is.data.frame(get0("checkforerrors_df", ifnotfound = NULL)) &&
             nrow(get0("checkforerrors_df")) > 0) {
    # The queue exists; what is missing is a sleep duration to plot. Rows that
    # are still pending have timestamps the pipeline could not reconcile (for
    # example an order error), so no total sleep time can be computed for them
    # until a correction is applied.
    cat(sprintf("  Why: %d record(s) are still pending review, but none of them has a\n",
                aud$n_pending))
    cat("       computable sleep duration (their timestamps are not yet reconciled),\n")
    cat("       so the duration figures have nothing to plot. This is expected in a\n")
    cat("       run without manual corrections.\n")
  } else {
    cat(sprintf("  Why: %d record(s) are still pending review, but checkforerrors_df\n",
                aud$n_pending))
    cat("       could not be used. This is UNEXPECTED -- the figures should exist.\n")
  }
  invisible(TRUE)
}

# Now check if checkforerrors_df is valid
checkforerrors_exists <- FALSE
if (is.data.frame(checkforerrors_df) && nrow(checkforerrors_df) > 0) {
  checkforerrors_exists <- TRUE
  cat(sprintf("\n✓ checkforerrors_df has %d rows\n", nrow(checkforerrors_df)))
} else {
  cat("\nℹ checkforerrors_df is empty -- F06 and F10-F14 will not be generated.\n")
  .explain_no_review_figures()
}

# ============================================================================
# STEP 5: PROCESS CHECKFORERRORS DATA FOR VISUALIZATION
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 5: PROCESSING CHECKFORERRORS DATA\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")

# Properly check if checkforerrors_df exists AND is a valid data frame
checkforerrors_exists <- FALSE

if (exists("checkforerrors_df")) {
  if (is.data.frame(checkforerrors_df)) {
    if (nrow(checkforerrors_df) > 0) {
      checkforerrors_exists <- TRUE
      cat(sprintf("\n✓ checkforerrors_df found with %d rows\n", nrow(checkforerrors_df)))
    } else {
      cat("\nℹ checkforerrors_df has 0 rows (empty review queue)\n")
    }
  } else {
    cat("\n⚠ checkforerrors_df exists but is not a data frame\n")
  }
} else {
  cat("\n⚠ checkforerrors_df not found in environment\n")
}

# Initialize data frames as empty
checkforerrors_processed <- data.frame()

if (checkforerrors_exists) {
  
  # Merge with clean_df to get sleep metrics (only calculated metrics, not time columns)
  if(all(c("pid", "day_num") %in% names(clean_df)) && 
     all(c("pid", "day_num") %in% names(checkforerrors_df))) {
    
    cat("\n✓ Merging checkforerrors_df with clean_df to get sleep metrics...\n")
    cat("  (Only selecting calculated metrics, preserving original time columns)\n")
    
    metrics_cols <- c("pid", "day_num", "row_id", "sleep_duration_h", "time_in_bed_h", 
                      "sol_h", "waso_h", "sleep_efficiency_pct", "flag_severity")
    
    existing_metrics <- metrics_cols[metrics_cols %in% names(clean_df)]
    
    if(length(existing_metrics) > 1) {
      join_cols <- intersect(c("pid", "day_num", "row_id"), names(checkforerrors_df))
      checkforerrors_processed <- checkforerrors_df %>%
        left_join(
          clean_df %>% select(all_of(existing_metrics)),
          by = join_cols
        )
      cat(sprintf("  ✓ Merged %d metrics columns (join by: %s)\n", 
                  length(existing_metrics) - 2, paste(join_cols, collapse=", ")))
    } else {
      cat("  ⚠ No metrics columns found in clean_df, using checkforerrors_df as is\n")
      checkforerrors_processed <- checkforerrors_df
    }
    
  } else {
    cat("\n⚠ Cannot merge - missing pid/day_num columns. Using checkforerrors_df as is.\n")
    checkforerrors_processed <- checkforerrors_df
  }
  
  # Parse error descriptions into categories
  if("auto_error_desc" %in% names(checkforerrors_processed)) {
    
    checkforerrors_processed <- checkforerrors_processed %>%
      mutate(
        error_category = case_when(
          grepl("\\[Interval\\].*SOL", auto_error_desc, ignore.case = TRUE) ~ "SOL Interval Format",
          grepl("\\[Interval\\].*WASO", auto_error_desc, ignore.case = TRUE) ~ "WASO Interval Format",
          grepl("\\[Temporal\\] Error:.*order_error", auto_error_desc, ignore.case = TRUE) ~ "Temporal: Time Order",
          grepl("\\[Temporal\\] Error:.*bed_sleep", auto_error_desc, ignore.case = TRUE) ~ "Temporal: Sleep Latency",
          grepl("\\[Temporal\\] Error:.*awake_getup", auto_error_desc, ignore.case = TRUE) ~ "Temporal: Awake-Getup",
          grepl("\\[Temporal\\] Error:.*24h", auto_error_desc, ignore.case = TRUE) ~ "Temporal: Duration >24h",
          grepl("\\[Temporal\\] Unusual:", auto_error_desc, ignore.case = TRUE) ~ "Temporal: Unusual Pattern",
          grepl("\\[Metrics\\]", auto_error_desc, ignore.case = TRUE) ~ "Metric Threshold",
          grepl("\\[Timestamp\\]", auto_error_desc, ignore.case = TRUE) ~ "Timestamp Format",
          grepl("\\[Amount\\]", auto_error_desc, ignore.case = TRUE) ~ "Substance Input",
          TRUE ~ "Other Issue"
        )
      )
    
    cat("\n✓ Processed checkforerrors data with", nrow(checkforerrors_processed), "rows\n")
    cat("  Error categories found:\n")
    error_table <- table(checkforerrors_processed$error_category)
    print(error_table)
    
    if("sleep_duration_h" %in% names(checkforerrors_processed)) {
      cat("\n  Sleep duration data available in", 
          sum(!is.na(checkforerrors_processed$sleep_duration_h)), 
          "out of", nrow(checkforerrors_processed), "rows\n")
    }
    
  } else {
    cat("\n⚠ 'auto_error_desc' column not found in checkforerrors_df\n")
    if(!"error_category" %in% names(checkforerrors_processed)) {
      checkforerrors_processed$error_category <- "Other Issue"
    }
  }
  
} else {
  cat("\n────────────────────────────────────────────────────────────\n")
  cat("  FIGURES 13-18 NOT GENERATED\n")
  cat("────────────────────────────────────────────────────────────\n")
  .explain_no_review_figures()
  cat("────────────────────────────────────────────────────────────\n")
}

# ============================================================================
# STEP 6: GENERATE FIGURES 1-12 (Based on corrected_ema_data)
# ============================================================================
# NOTE: These figures show the FINAL corrected data after all manual corrections
#       Source: corrected_ema_data from apply_manual_corrections_and_recalculate()
#       What they show: Sleep metrics and classifications in the final dataset
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 6: GENERATING FIGURES F01-F05, F22-F28 (Final Corrected Data)\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n\n")

# ----------------------------------------------------------------------------
# Figure F01: Pipeline Record Flow Diagram (Post-Correction)
# ----------------------------------------------------------------------------
# DATA SOURCE: corrected_ema_data (final dataset after all corrections)
# KEY COLUMNS: data_category, manually_corrected, corrected
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# A vertical flow diagram tracing every record through the pipeline: Raw
# Load -> Parsed (non-NA) -> Algo-Corrected -> Manual-Corrected -> Final
# Valid, each stage with count and % of total raw input. The two correction
# stages also show how many DISTINCT PARTICIPANTS (unique pid) contributed
# those corrected records, not just the row count -- added 2026-09-25 because
# row counts alone can't distinguish "10 corrections on 1 participant" from
# "10 corrections spread across 10 participants." A side annotation gives the
# final breakdown (Not Reported / Clean / Unusual / Error / Equal Time) plus
# the total participant count with >=1 correction.
#
# INTERPRETATION:
# Most records should reach "Final Valid" and land in Clean. A high share
# lost to "Not Reported" or ending in "Error (Reviewed)" suggests
# systematic issues in data collection or entry. This figure shows how
# much was corrected and how -- it does not mean corrected records are
# "less trustworthy": see Figure F22 for what correction changed and did
# not change.
# ============================================================================
# NOTE (2026-09-17): earlier revisions of this file described Figure 1 as
# a two-panel "quality dashboard" (metrics + pie chart) in this header and
# in the run-end summary. That was never implemented -- the flow diagram
# below is and has been the actual Figure 1. Comments and log text were
# corrected to match; the figure itself is unchanged.
# ============================================================================
cat("Generating Figure F01 (Pipeline Flow Diagram)...\n")

if(all(c("data_category", "manually_corrected", "corrected") %in% names(corrected_ema_data))) {

  .na_cat <- is.na(corrected_ema_data$data_category)
  .has_time <- !is.na(corrected_ema_data$time_bed_corrected)
  if (any(.na_cat & .has_time)) {
    warning(sum(.na_cat & .has_time), " record(s) have NA data_category despite ",
            "valid corrected timestamps. Step 6 may have been skipped.")
  }

  n_total     <- nrow(corrected_ema_data)
  n_not_rpt   <- sum(corrected_ema_data$data_category == "skipped_na", na.rm = TRUE)
  n_parsed    <- n_total - n_not_rpt
  n_algo      <- sum(corrected_ema_data$corrected == TRUE, na.rm = TRUE)
  n_manual    <- sum(corrected_ema_data$manually_corrected == TRUE, na.rm = TRUE)
  n_error     <- sum(corrected_ema_data$data_category == "error", na.rm = TRUE)
  n_clean     <- sum(corrected_ema_data$data_category == "clean", na.rm = TRUE)
  n_unusual   <- sum(corrected_ema_data$data_category == "unusual", na.rm = TRUE)
  n_equal     <- sum(corrected_ema_data$data_category == "equal_time_ok", na.rm = TRUE)
  n_reasonable <- sum(corrected_ema_data$data_category == "reasonable_unusual", na.rm = TRUE)
  n_valid     <- sum(!is.na(corrected_ema_data$self_diffcalc_totalsleeptime_minutes))

  # PARTICIPANT-LEVEL COUNTS (2026-09-25): row counts alone hide whether a
  # correction is concentrated in a handful of participants or spread across
  # the sample -- for judging data quality, "how many DIFFERENT people needed
  # a fix" is usually more informative than "how many diary entries." Added
  # alongside (not instead of) the record counts already above.
  .pid          <- corrected_ema_data$pid
  n_pid_total   <- length(unique(.pid))
  n_pid_algo    <- length(unique(.pid[which(corrected_ema_data$corrected == TRUE)]))
  n_pid_manual  <- length(unique(.pid[which(corrected_ema_data$manually_corrected == TRUE)]))
  n_pid_any_corr <- length(unique(.pid[which(corrected_ema_data$corrected == TRUE |
                                             corrected_ema_data$manually_corrected == TRUE)]))

  flow <- data.frame(
    stage  = c("Raw Load (all diary entries)",
               "Parsed (entries with timestamps)",
               "Auto-Corrected (AM/PM + order fixes)",
               "Manual-Corrected (human review fixes)",
               "Final Valid (usable for analysis)"),
    count  = c(n_total, n_parsed, n_algo, n_manual, n_valid),
    pid_n  = c(NA, NA, n_pid_algo, n_pid_manual, NA),
    color  = c(sc_col("green"), sc_col("green_light"), sc_col("orange"), sc_col("blue"), sc_col("green")),
    stringsAsFactors = FALSE
  )
  flow$pct  <- round(flow$count / n_total * 100, 1)
  flow$label <- sprintf("%s\nn = %s (%s%%)", flow$stage,
                        format(flow$count, big.mark = ","), flow$pct)
  # Append a participant count under the two correction stages only -- it is
  # not meaningful for Raw Load / Parsed / Final Valid (those are just "all
  # participants").
  flow$label <- ifelse(
    !is.na(flow$pid_n),
    paste0(flow$label, sprintf("\n(%s participants)", flow$pid_n)),
    flow$label
  )
  flow$y <- seq(length(flow$stage), 1, by = -1)

  # Right-hand key: one row per final record class (full definitions are in the
  # vignette and the figure caption, not on the figure).
  cls <- data.frame(
    cls = c("Not reported", "Error (reviewed)", "Equal time", "Unusual (accepted)",
            "Reasonable unusual", "Clean"),
    n   = c(n_not_rpt, n_error, n_equal, n_unusual, n_reasonable, n_clean),
    col = sc_col("grey", "vermillion", "grey_light", "orange", "pink", "green"),
    def = c("a time is missing",
            sprintf("order broken, or gap > %s h / span > %s h", .thr5$bed_sleep_error, .thr5$sleep_awake_error),
            "bed = sleep or awake = get-up",
            sprintf("order intact, gap > %s h", .thr5$bed_sleep_unusual),
            "unusual pattern marked reasonable",
            sprintf("order intact, no gap > %s h", .thr5$bed_sleep_unusual)),
    stringsAsFactors = FALSE)
  cls$y <- seq(max(flow$y) - 0.6, min(flow$y) + 0.4, length.out = nrow(cls))

  p1 <- ggplot() +
    geom_rect(data = flow, aes(xmin = 0.02, xmax = 0.52, ymin = y - 0.36, ymax = y + 0.36),
              fill = scales::alpha(flow$color, 0.14), colour = flow$color, linewidth = 0.4) +
    geom_text(data = flow, aes(x = 0.27, y = y, label = label), size = .sc_mm(8),
              lineheight = 0.95, colour = sc_col("ink")) +
    geom_segment(data = flow[flow$y > min(flow$y), ],
                 aes(x = 0.27, xend = 0.27, y = y - 0.36, yend = y - 0.64),
                 arrow = arrow(length = unit(1.4, "mm"), type = "closed"),
                 colour = sc_col("grey_dark"), linewidth = 0.3) +
    annotate("text", x = 0.62, y = max(flow$y) + 0.25, label = "Final record class",
             hjust = 0, fontface = "bold", size = .sc_mm(8)) +
    geom_point(data = cls, aes(x = 0.63, y = y), colour = cls$col, size = 2.2) +
    geom_text(data = cls, aes(x = 0.67, y = y + 0.13, label = sprintf("%s: %s", cls, format(n, big.mark = ","))),
              hjust = 0, size = .sc_mm(8), colour = sc_col("ink")) +
    geom_text(data = cls, aes(x = 0.67, y = y - 0.17, label = def),
              hjust = 0, size = .sc_mm(7), colour = sc_col("grey_dark")) +
    xlim(0, 1.0) + ylim(min(flow$y) - 0.45, max(flow$y) + 0.5) +
    labs(title = "Figure F01: Pipeline Record Flow Diagram",
         subtitle = sprintf("N = %s raw diary entries; %s records enter analysis (%s%%). Participants with at least one correction: %s of %s (%s%%).",
                            format(n_total, big.mark = ","), format(n_valid, big.mark = ","),
                            round(n_valid / n_total * 100, 1), n_pid_any_corr, n_pid_total,
                            round(n_pid_any_corr / n_pid_total * 100, 1))) +
    theme_void(base_size = 8, base_family = "Helvetica") +
    theme(plot.title = element_text(size = 9, face = "bold", hjust = 0, margin = margin(b = 2)),
          plot.subtitle = element_text(size = 7, colour = sc_col("grey_dark"), hjust = 0, margin = margin(b = 4)),
          plot.margin = margin(3, 4, 3, 3))

  print(p1)
  save_png(p1, "F01", w = 183 / 25.4, h = 105 / 25.4, subdir = "pipeline_cleaning",
           chars_per_inch = 18, dpi = 300)
  cat("✓ Figure F01 completed (pipeline flow diagram)\n\n")

} else {
  cat("⚠ Missing required columns for Figure F01 flow diagram\n")
}

# ----------------------------------------------------------------------------
# Figure F22: Impact of Corrections on Sleep Metrics
# ============================================================================
# (Note: the stray duplicate "Figure 2: Distribution of Sleep Variables" header
# that used to sit directly above this one has been removed -- that section is
# below, now correctly labeled Figure 18. See VISUALIZATION_TREE_PROPOSAL.md §0.)
# WHAT THIS FIGURE SHOWS:
# The magnitude of changes introduced by algorithmic and manual corrections.
# Only 81 / 13,990 records (0.58%) were modified, so this figure leads with
# a delta-focused view of those 81 records rather than showing all 13,990.
#
# Panel A: TST delta lollipop, one row per modified record
# Panel B: SOL delta lollipop, same structure
# Panel C: Identity scatter with unchanged mass as faint backdrop
# Summary table: Mean/SD before and after
# ============================================================================
cat("Generating Figure F22 (Before/After Cleaning Impact)...\n")

has_raw_times <- all(c("time_bed_am_hhmm_ampm", "time_sleep_am_hhmm_ampm",
                        "time_awake_am_hhmm_ampm") %in% names(corrected_ema_data))
has_metrics  <- all(c("self_diffcalc_sol_minutes",
                       "self_diffcalc_totalsleeptime_minutes") %in% names(corrected_ema_data))
has_n_waso   <- "duration_totalmin_waso_estimate_am_mincalc" %in% names(corrected_ema_data)

if (has_raw_times && has_metrics) {

  pre_post <- corrected_ema_data %>%
    mutate(
      .waso = if (has_n_waso) duration_totalmin_waso_estimate_am_mincalc else 0
    ) %>%
    filter(
      !is.na(time_bed_am_hhmm_ampm),
      !is.na(time_sleep_am_hhmm_ampm),
      !is.na(time_awake_am_hhmm_ampm)
    )
  # Use base R assignment for the difftime operations to avoid dplyr scoping issues
  pre_post$tst_before <- as.numeric(pre_post$time_awake_am_hhmm_ampm -
                                    pre_post$time_sleep_am_hhmm_ampm, units = "mins") -
                         pre_post$.waso
  pre_post$sol_before <- as.numeric(pre_post$time_sleep_am_hhmm_ampm -
                                    pre_post$time_bed_am_hhmm_ampm, units = "mins")
  pre_post$tst_after  <- pre_post$self_diffcalc_totalsleeptime_minutes
  pre_post$sol_after  <- pre_post$self_diffcalc_sol_minutes
  pre_post$delta_tst  <- pre_post$tst_after - pre_post$tst_before
  pre_post$delta_sol  <- pre_post$sol_after - pre_post$sol_before
  pre_post$status <- dplyr::case_when(
    pre_post$manually_corrected ~ "manual",
    pre_post$corrected ~ "algorithmic",
    TRUE ~ "none"
  )
  pre_post <- pre_post[!is.na(pre_post$tst_after) & !is.na(pre_post$sol_after) &
                       !is.na(pre_post$tst_before) & !is.na(pre_post$sol_before), ]

  n_mod <- sum(pre_post$status != "none")
  n_total <- nrow(pre_post)

  # --- Annotation bar (one line that tells the story) ---
  .anno <- sprintf(
    "%s of %s records with valid timestamps modified (%s algorithmic / %s manual)",
    n_mod, format(n_total, big.mark = ","),
    sum(pre_post$status == "algorithmic"),
    sum(pre_post$status == "manual")
  )

  # --- Panels A/B: Delta lollipops (modified records only) ---
  mod <- pre_post %>% filter(status != "none")

  if (nrow(mod) > 0) {
    p2a <- mod %>%
      arrange(desc(abs(delta_tst))) %>%
      mutate(id = row_number()) %>%
      ggplot(aes(x = delta_tst, y = id, color = status)) +
      geom_vline(xintercept = 0, linetype = "dashed", linewidth = 0.3, color = sc_col("grey")) +
      geom_segment(aes(xend = 0), linewidth = 0.3) +
      geom_point(size = 0.9) +
      scale_color_manual(values = c(algorithmic = sc_col("orange"), manual = sc_col("blue"))) +
      labs(x = expression(Delta ~ "TST (min)"), y = "Record") +
      theme_nature() + theme(legend.position = "none")

    p2b <- mod %>%
      arrange(desc(abs(delta_sol))) %>%
      mutate(id = row_number()) %>%
      ggplot(aes(x = delta_sol, y = id, color = status)) +
      geom_vline(xintercept = 0, linetype = "dashed", linewidth = 0.3, color = sc_col("grey")) +
      geom_segment(aes(xend = 0), linewidth = 0.3) +
      geom_point(size = 0.9) +
      scale_color_manual(values = c(algorithmic = sc_col("orange"), manual = sc_col("blue"))) +
      labs(x = expression(Delta ~ "SOL (min)"), y = "") +
      theme_nature() + theme(legend.position = "none", axis.title.y = element_blank())
  } else {
    .none_msg <- "No record was changed by a correction in this run\n(none needed, or the manual-correction files were not applied)"
    p2a <- ggplot() + annotate("text", x = 0, y = 0, label = .none_msg, size = .sc_mm(8)) + theme_void()
    p2b <- ggplot() + annotate("text", x = 0, y = 0, label = .none_msg, size = .sc_mm(8)) + theme_void()
  }

  # --- Panel C: Identity scatter (unchanged as faint backdrop) ---
  p2c <- ggplot(pre_post, aes(x = tst_before, y = tst_after, color = status)) +
    geom_abline(slope = 1, linetype = "dotted", linewidth = 0.3, color = sc_col("grey_light")) +
    geom_point(data = pre_post %>% filter(status == "none"),
               alpha = 0.03, size = 0.4, color = "gray60") +
    geom_point(data = pre_post %>% filter(status != "none"),
               alpha = 0.85, size = 1) +
    scale_color_manual(
      values = c(algorithmic = sc_col("orange"), manual = sc_col("blue"), none = "gray60"),
      name = "Correction"
    ) +
    labs(x = "TST before (min)", y = "TST after (min)") +
    coord_fixed() + theme_nature()

  # --- Summary table ---
  sum_tbl <- data.frame(
    Metric = c("TST (min)", "TST (min)", "SOL (min)", "SOL (min)"),
    Stage  = c("Before", "After", "Before", "After"),
    Mean   = c(round(mean(pre_post$tst_before), 1), round(mean(pre_post$tst_after), 1),
               round(mean(pre_post$sol_before), 1), round(mean(pre_post$sol_after), 1)),
    SD     = c(round(sd(pre_post$tst_before), 1), round(sd(pre_post$tst_after), 1),
               round(sd(pre_post$sol_before), 1), round(sd(pre_post$sol_after), 1)),
    stringsAsFactors = FALSE
  )
  tbl_grob <- tableGrob(sum_tbl, rows = NULL, theme = ttheme_minimal(base_size = 7))

  # When nothing was corrected (e.g. a clean dataset, or the manual-correction
  # files were not applied) the lollipop panels and the all-on-the-diagonal
  # scatter are empty -- show one plain message plus the before/after table.
  p2_body <- if (nrow(mod) > 0) (p2a | p2b | p2c) / tbl_grob else p2a / tbl_grob
  p2_heights <- if (nrow(mod) > 0) c(3, 0.9) else c(1, 1)
  p2_subtitle <- if (nrow(mod) > 0) NULL else
    "Purpose: an audit of how much, and in which direction, corrections changed the data.\nNo record was changed in this run, so there is nothing to plot; the table shows the data are identical before and after."

  # Title and "how to read" text live in the caption and the vignette, not on the figure.
  p2 <- p2_body +
    plot_layout(heights = p2_heights, guides = "collect") +
    plot_annotation(
      tag_levels = if (nrow(mod) > 0) "a" else NULL,
      title    = "Figure F22: Impact of Corrections on Sleep Metrics",
      subtitle = if (!is.null(p2_subtitle)) p2_subtitle else paste(strwrap(paste(
        "Purpose: how much, and in which direction, corrections changed the data.",
        "a, b: one row per corrected record; line length = change in TST or SOL (min, after minus before).",
        "c: TST before (x) against after (y); orange = algorithmic, blue = manual; a dot on the dotted diagonal did not change.",
        "Correction is non-destructive: only clear input errors are corrected; self-report/measured discrepancies stay as data."),
        width = 140), collapse = "\n"),
      caption  = paste0(.anno, if (nrow(mod) > 0) ". Unchanged records in c are drawn at 3% opacity." else ""),
      theme    = theme_nature()
    ) & theme(legend.position = "bottom")

  print(p2)
  save_png(p2, "F22", w = 183 / 25.4, h = 108 / 25.4, subdir = "research_ready",
           chars_per_inch = 18, dpi = 300)
  cat("✓ Figure F22 completed (before/after delta)\n\n")

} else {
  cat("⚠ Missing raw timestamp or metric columns for Figure F22\n\n")
}
#                - WASO (hours)
#                - SOL (hours)
#                - Sleep Efficiency (%)
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# Histograms with overlaid density curves for five key sleep metrics: sleep
# duration, time in bed, WASO, sleep onset latency, and sleep efficiency.
#
# INTERPRETATION:
# Each metric should follow a roughly bell-shaped distribution within clinically
# expected ranges. Bimodal or extremely skewed distributions may indicate
# subpopulations with different sleep patterns or data quality issues. Long
# tails in WASO or SOL suggest problematic records worth investigating.
# ============================================================================
cat("Generating Figure F23...\n")

vars_to_plot <- c()
if("sleep_duration_h" %in% names(clean_df)) vars_to_plot <- c(vars_to_plot, sleep_duration = "sleep_duration_h")
if("time_in_bed_h" %in% names(clean_df)) vars_to_plot <- c(vars_to_plot, time_in_bed = "time_in_bed_h")
if("waso_h" %in% names(clean_df)) vars_to_plot <- c(vars_to_plot, WASO = "waso_h")
if("sol_h" %in% names(clean_df)) vars_to_plot <- c(vars_to_plot, SOL = "sol_h")
if("sleep_efficiency_pct" %in% names(clean_df)) vars_to_plot <- c(vars_to_plot, sleep_efficiency = "sleep_efficiency_pct")

if(length(vars_to_plot) > 0) {
  # Wide -> long: reshape 5 sleep metrics into key-value pairs for faceted plotting
  long_df <- clean_df %>%
    select(all_of(vars_to_plot)) %>%
    pivot_longer(cols = everything(), names_to = "variable", values_to = "value") %>%
    filter(!is.na(value))
  
  p2 <- ggplot(long_df, aes(x = value)) +
    geom_histogram(na.rm = TRUE, aes(y = after_stat(density)), bins = 40, fill = sc_col("green"), alpha = 0.5) +
    geom_density(na.rm = TRUE, color = sc_col("vermillion"), linewidth = 1) +
    facet_wrap(~variable, scales = "free") +
    labs(title = "Figure F23: Distribution of Sleep Variables",
         subtitle = "Histograms with density curves for key sleep metrics (based on final corrected data)",
         x = "Value", y = "Density")
  print(p2)
  save_png(p2, "F23", subdir = "research_ready")
  cat("✓ Figure F23 completed\n\n")
}

# ----------------------------------------------------------------------------
# Figure F24: Sleep Duration Distribution
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Distribution of Total Sleep Time (TST) with mean/median lines
#                Mean and median annotated on the plot
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# Distribution of Total Sleep Time (TST) with the mean (blue solid line) and
# median (orange dashed line) annotated.
#
# INTERPRETATION:
# Typical adult sleep duration should center around 7-9 hours. If the mean
# deviates substantially from this range, check for systematic calculation
# errors or an unusual study population. A large gap between mean and median
# indicates skew from extreme values that may need correction.
# ============================================================================
cat("Generating Figure F24...\n")

if("sleep_duration_h" %in% names(clean_df)) {
  .mean_h   <- round(mean(clean_df$sleep_duration_h, na.rm = TRUE), 2)
  .median_h <- round(median(clean_df$sleep_duration_h, na.rm = TRUE), 2)
  .reflines <- data.frame(
    x  = c(mean(clean_df$sleep_duration_h, na.rm = TRUE),
           median(clean_df$sleep_duration_h, na.rm = TRUE)),
    lab = c(paste0("Mean (blue solid) = ", .mean_h, " h"),
            paste0("Median (orange dashed) = ", .median_h, " h")),
    stringsAsFactors = FALSE
  )
  p3 <- ggplot(clean_df, aes(x = sleep_duration_h)) +
    geom_histogram(na.rm = TRUE, aes(y = after_stat(density)), bins = 40, fill = sc_col("green"), alpha = 0.5) +
    geom_density(na.rm = TRUE, aes(color = "Density curve (red, smoothed)"), linewidth = 1, show.legend = TRUE) +
    geom_vline(data = .reflines, aes(xintercept = x, color = lab,
                                     linetype = ifelse(grepl("Median", lab), "dashed", "solid")),
               linewidth = 1, show.legend = TRUE) +
    scale_color_manual(values = setNames(
      c(sc_col("vermillion"), sc_col("blue"), sc_col("orange")),
      c("Density curve (red, smoothed)", .reflines$lab[1], .reflines$lab[2])), name = "Line shown") +
    scale_linetype_identity() +
    labs(title = "Figure F24: Distribution of Total Sleep Time (TST)",
         subtitle = "TST = Total Sleep Time, i.e. how long participants were actually asleep (final corrected data). Histogram = each bar counts records falling in that duration range.",
         x = "Sleep Duration (hours)", y = "Density") +
    theme(legend.position = "bottom") +
    annotate("text", x = Inf, y = Inf,
             label = paste("n =", sum(!is.na(clean_df$sleep_duration_h))),
             hjust = 1.1, vjust = 1.5, size = 3.5)
  print(p3)
  save_png(p3, "F24", subdir = "research_ready")
  cat("✓ Figure F24 completed\n\n")
}

# ----------------------------------------------------------------------------
# Figure F25: Sleep Duration vs Time in Bed (COLOR-CODED BY SEVERITY)
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Scatter plot of TST vs Time in Bed
#                Color-coded by data quality severity
#                Includes correlation coefficients
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# Scatter plot of Total Sleep Time vs. Time in Bed, color-coded by data quality
# severity. The dashed diagonal line represents perfect agreement
# (TST = TIB); points below it indicate wake time during the sleep period.
#
# INTERPRETATION:
# Healthy records should cluster near the diagonal (TST close to TIB). Points
# far below the line have high WASO or poor sleep efficiency. If most flagged
# records (orange/red) are in a specific region of the plot, this reveals
# systematic bias in how flags are assigned.
# ============================================================================
cat("Generating F25 (Sleep Duration vs Time in Bed)...\n")

if(all(c("time_in_bed_h", "sleep_duration_h", "flag_severity") %in% names(clean_df))) {
  
  plot_df_4 <- clean_df %>% 
    filter(!is.na(time_in_bed_h), !is.na(sleep_duration_h), !is.na(flag_severity),
           time_in_bed_h > 0, time_in_bed_h < 24,
           sleep_duration_h > 0, sleep_duration_h < 20)
  
  if(nrow(plot_df_4) > 0) {
    overall_cor <- cor(plot_df_4$time_in_bed_h, plot_df_4$sleep_duration_h, use = "complete.obs")
    clean_cor <- cor(plot_df_4$time_in_bed_h[plot_df_4$flag_severity == "Clean"],
                     plot_df_4$sleep_duration_h[plot_df_4$flag_severity == "Clean"],
                     use = "complete.obs")
    
    p4 <- ggplot(plot_df_4, aes(x = time_in_bed_h, y = sleep_duration_h,
                                color = flag_severity)) +
      geom_point(alpha = 0.25, size = 2) +
      geom_smooth(aes(group = 1), method = "lm", se = TRUE, color = "black", linewidth = 0.8) +
      geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50", alpha = 0.5) +
      scale_color_manual(values = c("Clean" = sc_col("green"),
                                    "Minor issues (1 flag)" = sc_col("orange"),
                                    "Major issues (2+ flags)" = sc_col("vermillion")),
                         name = "Data Quality") +
      labs(title = "Figure F25: Sleep Duration vs Time in Bed",
           subtitle = sprintf("TIME IN BED = from getting into bed to getting out. SLEEP DURATION = time actually asleep (TIB minus SOL minus WASO). | COLOR-CODED by data quality | r = %.3f (all records) / %.3f (clean only) | Black line = linear trend; gray band around it = uncertainty range of the trend | Dashed diagonal = TIB == TST (impossible to sleep all of TIB) (based on final corrected data)", overall_cor, clean_cor),
           x = "Time in Bed (hours)",
           y = "Total Sleep Time (hours)") +
      theme(legend.position = "bottom") +
      coord_cartesian(xlim = c(0, 16), ylim = c(0, 16))
    
    print(p4)
  save_png(p4, "F25", subdir = "research_ready")
    cat("✓ Figure F25 completed\n\n")
  }
}

# ----------------------------------------------------------------------------
# Figure F26: SOL vs Sleep Duration (COLOR-CODED)
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Scatter plot of Sleep Onset Latency vs TST
#                Color-coded by data quality severity
#                SOL > 3h filtered for clarity
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# Scatter plot of Sleep Onset Latency (SOL) vs. Sleep Duration, color-coded
# by data quality. SOL values over 3 hours are filtered out for clarity. The
# dotted vertical red line marks SOL = 1 hour (clinically significant).
#
# INTERPRETATION:
# Most records should have SOL under 1 hour (left of the dotted line). High
# SOL with short sleep duration may indicate genuine insomnia, but SOL > 2
# hours often reflects data entry errors (e.g., mis-typed bedtimes). If
# flagged points cluster at high SOL, focus correction efforts on those records.
# ============================================================================
cat("Generating F26 (SOL vs Sleep Duration)...\n")

if(all(c("sol_h", "sleep_duration_h", "flag_severity") %in% names(clean_df))) {
  
  plot_df_4b <- clean_df %>% 
    filter(!is.na(sol_h), !is.na(sleep_duration_h), !is.na(flag_severity),
           sol_h <= 3, sol_h >= 0,
           sleep_duration_h > 0, sleep_duration_h < 20)
  
  if(nrow(plot_df_4b) > 0) {
    p4b <- ggplot(plot_df_4b, aes(x = sol_h, y = sleep_duration_h, 
                                  color = flag_severity)) +
      geom_point(alpha = 0.25, size = 2) +
      geom_smooth(aes(group = 1), method = "lm", se = TRUE, color = "black", linewidth = 0.8) +
      scale_color_manual(values = c("Clean" = sc_col("green"), 
                                    "Minor issues (1 flag)" = sc_col("orange"),
                                    "Major issues (2+ flags)" = sc_col("vermillion")),
                         name = "Data Quality") +
      labs(title = "Figure F26: Sleep Onset Latency vs Sleep Duration",
           subtitle = "SOL = how long it took to fall asleep after getting into bed. Each dot = one diary night. | Black line = linear trend; gray band around it = uncertainty range of the trend. | SOL > 3h filtered for clarity (based on final corrected data)",
           x = "Sleep Onset Latency (hours)", 
           y = "Total Sleep Time (hours)") +
      theme(legend.position = "bottom") +
      geom_vline(xintercept = 1, linetype = "dotted", color = "red", alpha = 0.5) +
      annotate("text", x = 1, y = -Inf, label = "1 h", vjust = -0.5, size = 3,
               color = "red", alpha = 0.7)
    
    print(p4b)
  save_png(p4b, "F26", subdir = "research_ready")
    cat("✓ Figure F26 completed\n\n")
  }
}

# ----------------------------------------------------------------------------
# Figure F27: Variability of Sleep Variables (Violin Plot)
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Violin plots with internal box plots showing distribution shape
#                for each sleep variable
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# Violin plots with embedded box plots for all sleep variables, showing the
# full shape of each distribution including density, median, and outliers.
#
# INTERPRETATION:
# Each variable should have a reasonable spread: sleep duration ~4-12 h,
# SOL 0-2 h, WASO 0-3 h, efficiency 70-100%. Very wide distributions or
# extreme outliers suggest data quality problems. Variables with unusually
# shaped distributions (e.g., bimodal, flat) may need further investigation.
# ============================================================================
cat("Generating Figure F27...\n")

available_vars <- c()
if("sleep_duration_h" %in% names(clean_df)) available_vars <- c(available_vars, `Sleep Duration` = "sleep_duration_h")
if("time_in_bed_h" %in% names(clean_df)) available_vars <- c(available_vars, `Time in Bed` = "time_in_bed_h")
if("waso_h" %in% names(clean_df)) available_vars <- c(available_vars, `WASO` = "waso_h")
if("sol_h" %in% names(clean_df)) available_vars <- c(available_vars, `SOL` = "sol_h")
if("sleep_efficiency_pct" %in% names(clean_df)) available_vars <- c(available_vars, `Sleep Efficiency` = "sleep_efficiency_pct")

if(length(available_vars) > 0) {
  # Wide -> long: reshape sleep metrics into a single column for faceted violin plots
  long_df2 <- clean_df %>%
    select(all_of(available_vars)) %>%
    pivot_longer(cols = everything(), names_to = "variable", values_to = "value") %>%
    filter(!is.na(value))
  
  p5 <- ggplot(long_df2, aes(x = "  ", y = value, fill = variable)) +
    geom_violin(trim = FALSE, alpha = 0.5) +
    geom_boxplot(width = 0.1, outlier.shape = NA, fill = "white") +
    facet_wrap(vars(variable), scales = "free_y", ncol = 3) +
    scale_fill_sc() +
    labs(title = "Figure F27: Variability of Sleep Variables",
         subtitle = "Violin plots with free Y-axis per variable (based on final corrected data)",
         x = "", y = "") +
    theme(axis.text.x = element_blank(),
          axis.ticks.x = element_blank(),
          legend.position = "none")
  print(p5)
  save_png(p5, "F27", subdir = "research_ready")
  cat("✓ Figure F27 completed\n\n")
}

# ----------------------------------------------------------------------------
# Figure F02: Sleep Duration - Clean vs Flagged (POST-MANUAL-CORRECTION)
# DATA SOURCE: clean_df (has sleep_duration_h) + corrected_ema_data (has final categories)
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# Density curves comparing sleep duration distributions across five final
# classification groups: Clean, Unusual, Reasonable Unusual (accepted by a
# reviewer), Manually Corrected, and Error.
#
# INTERPRETATION:
# Clean and Manually Corrected distributions should overlap substantially,
# indicating corrections successfully restored plausible values. If Error
# records have a very different distribution from Clean, the flagging
# algorithm is detecting genuine anomalies. If all groups look similar,
# the classification criteria may need tightening.
# ============================================================================
cat("Generating Figure F02 (Post-correction: Clean vs Flagged)...\n")

if (exists("clean_df") && exists("corrected_ema_data") && 
    "sleep_duration_h" %in% names(clean_df)) {
  
  # 合并 clean_df 的睡眠时长和 corrected_ema_data 的分类信息
  p6_data <- clean_df %>%
    select(pid, day_num, row_id, sleep_duration_h) %>%
    filter(!is.na(sleep_duration_h)) %>%
    left_join(
      corrected_ema_data %>% select(pid, day_num, row_id, data_category, manually_corrected),
      by = c("pid", "day_num", "row_id")
    ) %>%
    mutate(
      status = case_when(
        manually_corrected == TRUE ~ "Manually Corrected",
        data_category == "clean" ~ "Clean",
        data_category == "unusual" ~ "Unusual",
        data_category == "reasonable_unusual" ~ "Reasonable Unusual (accepted)",
        data_category == "error" ~ "Error",
        data_category == "equal_time_ok" ~ "Equal Time",
        data_category == "skipped_na" ~ "Not Reported",
        TRUE ~ "Other"
      )
    ) %>%
    filter(status %in% c("Clean", "Unusual", "Reasonable Unusual (accepted)", "Manually Corrected", "Error"))
  
  cat("  Records after filtering:", nrow(p6_data), "\n")
  cat("  Status counts:\n")
  print(table(p6_data$status, useNA = "ifany"))
  
  if (nrow(p6_data) > 0) {
    
    color_map <- c(
      "Clean" = sc_col("green"),
      "Unusual" = sc_col("orange"),
      "Reasonable Unusual (accepted)" = sc_col("pink"),
      "Manually Corrected" = sc_col("green_light"),
      "Error" = sc_col("vermillion")
    )
    
    p6 <- ggplot(p6_data, aes(x = sleep_duration_h, fill = status, color = status)) +
      geom_density(na.rm = TRUE, alpha = 0.3, linewidth = 0.8) +
      scale_fill_manual(values = color_map, name = "Final Classification") +
      scale_color_manual(values = color_map, name = "Final Classification") +
      labs(title = "Figure F02: Sleep Duration Distribution (Post-Manual-Correction)",
      subtitle = paste0("WHAT THIS ANSWERS: did the human corrections distort the overall sleep-duration distribution? Each curve = the distribution of sleep durations for one record class after corrections (Steps 5-6.5). ",
                        "Clean: ", sum(p6_data$status == "Clean"),
                        " | Unusual: ", sum(p6_data$status == "Unusual"),
                        " | Reasonable Unusual (accepted): ", sum(p6_data$status == "Reasonable Unusual (accepted)"),
                        " | Manually Corrected: ", sum(p6_data$status == "Manually Corrected"),
                        " | Error: ", sum(p6_data$status == "Error")),
           x = "Sleep Duration (hours)", 
           y = "Density") +
      theme_minimal(base_size = 12) +
      theme(legend.position = "bottom")
    
    print(p6)
  save_png(p6, "F02", subdir = "pipeline_cleaning")
    cat("✓ Figure F02 completed\n\n")
  } else {
    cat("⚠ No valid data for Figure F02\n\n")
    .mark_skip("pipeline_cleaning/F02.png",
               "No record is classed Clean, Unusual, Reasonable Unusual, Manually Corrected or Error (for example, every record is Equal Time).")
  }
} else {
  cat("⚠ clean_df or corrected_ema_data missing required columns\n")
  cat("  Make sure apply_sleep_metrics() was run on clean_df\n\n")
  .mark_skip("pipeline_cleaning/F02.png",
             "clean_df or corrected_ema_data is missing required columns; apply_sleep_metrics() must run on clean_df first.")
}


# ----------------------------------------------------------------------------
# Figure F03: Flag Composition (Stacked Histogram)
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Stacked histogram showing data quality composition across sleep durations
#                Colors indicate Clean, Minor issues, Major issues
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# A stacked histogram showing how data quality (Clean, Minor Issues, Major
# Issues) distributes across the range of sleep durations.
#
# INTERPRETATION:
# Flags should be more frequent at the extremes (<4 h or >10 h), which is
# clinically expected. If many flags appear in the normal range (6-9 h),
# this suggests overly aggressive flagging thresholds. Conversely, if extreme
# values show no flags, thresholds may be too lenient.
# ============================================================================
cat("Generating F03 (Stacked by flag severity)...\n")

if(all(c("sleep_duration_h", "flag_severity") %in% names(clean_df))) {
  
  plot_df_7 <- clean_df %>% 
    filter(!is.na(sleep_duration_h), !is.na(flag_severity),
           sleep_duration_h > 0, sleep_duration_h < 20)
  
  if(nrow(plot_df_7) > 0) {
    n_minor <- sum(plot_df_7$flag_severity == "Minor issues (1 flag)", na.rm = TRUE)
    n_major <- sum(plot_df_7$flag_severity == "Major issues (2+ flags)", na.rm = TRUE)
    flag_text <- paste0(
      "Flag thresholds (corrected metrics):\n",
      "  SE < 70%     (poor sleep efficiency)\n",
      "  SOL > 1h     (long sleep onset latency)\n",
      "  WASO > 1.5h  (excessive wake after sleep onset)\n\n",
      sprintf("  Minor (1 flag): n = %d\n", n_minor),
      sprintf("  Major (2+ flags): n = %d", n_major)
    )

    p7 <- ggplot(plot_df_7, aes(x = sleep_duration_h, fill = flag_severity)) +
      geom_histogram(na.rm = TRUE, bins = 50, alpha = 0.7, position = "stack") +
      scale_fill_manual(values = c("Clean" = sc_col("green"), 
                                   "Minor issues (1 flag)" = sc_col("orange"),
                                   "Major issues (2+ flags)" = sc_col("vermillion")),
                        name = "Data Quality") +
      labs(title = "Figure F03: Data Quality Composition Across Sleep Durations",
           subtitle = "Each bar = number of records in that sleep-duration range. Colors = per-record quality class. Shows whether quality problems cluster at extreme durations (based on final corrected data)",
           x = "Sleep Duration (hours)", y = "Number of records") +
      scale_x_continuous(limits = c(0, 16), expand = c(0.02, 0)) +
      scale_y_continuous(expand = expansion(mult = c(0, 0.35))) +
      annotate("label", x = 15, y = Inf, label = flag_text,
               hjust = 1, vjust = 1, size = 3, fill = "white", alpha = 0.9,
               label.r = unit(0.15, "lines"), linewidth = 0.3) +
      theme(legend.position = "bottom")
    
    print(p7)
  save_png(p7, "F03", subdir = "pipeline_cleaning")
    cat("✓ Figure F03 completed\n\n")
  }
}

# ----------------------------------------------------------------------------
# Figure 8: REMOVED (was "Sleep Duration by Data Category")
# ----------------------------------------------------------------------------
# Dropped per VISUALIZATION_TREE_PROPOSAL.md: degenerated to a single violin
# whenever the clean/unusual/error categories were unbalanced (the common
# case, not an edge case) -- a named failure mode for grouped violin/box
# comparisons at unbalanced group sizes, not a one-off rendering issue.
# Figure F03 (Flag Composition Stacked) covers the same question -- data
# quality vs. sleep-duration range -- without this failure mode, since it
# keeps N visible as bar height rather than needing three comparable
# violin/box shapes.

# ----------------------------------------------------------------------------
# Figure F28: Bedtime vs Get-up Time Distribution
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Density plots of bedtime and get-up time across the day
#                Reveals circadian patterns of sleep timing
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# Density plots of bedtime (green) and get-up time (orange) across the 24-hour
# clock, revealing the circadian sleep-wake patterns in the data.
#
# INTERPRETATION:
# Bedtimes should peak in late evening (10 PM-midnight) and get-up times in
# early morning (6-8 AM). Multiple peaks or very flat distributions suggest
# heterogeneous sleep schedules or potential data quality issues. Bedtimes
# clustered near midnight with get-up times near noon could indicate a
# night-owl population or shift workers.
# ============================================================================
cat("Generating Figure F28...\n")

if(all(c("time_bed_corrected", "time_getup_corrected") %in% names(clean_df))) {
  clean_df_timing <- clean_df %>%
    filter(!is.na(time_bed_corrected), !is.na(time_getup_corrected)) %>%
    mutate(
      bedtime_hour = hour(time_bed_corrected) + minute(time_bed_corrected)/60,
      getup_hour = hour(time_getup_corrected) + minute(time_getup_corrected)/60
    )
  
  p9 <- ggplot(clean_df_timing) +
    geom_density(na.rm = TRUE, aes(x = bedtime_hour, fill = "Bedtime"), alpha = 0.4) +
    geom_density(na.rm = TRUE, aes(x = getup_hour, fill = "Get-up Time"), alpha = 0.4) +
    labs(title = "Figure F28: Bedtime vs Get-up Time Distribution",
         subtitle = "Circadian pattern of sleep timing (based on final corrected data)",
         x = "Hour of Day", y = "Density", fill = "Time") +
    scale_fill_manual(values = c("Bedtime" = sc_col("green"), "Get-up Time" = sc_col("orange"))) +
    scale_x_continuous(breaks = seq(0, 24, 2))
  print(p9)
  save_png(p9, "F28", subdir = "research_ready")
  cat("✓ Figure F28 completed\n\n")
}

# ----------------------------------------------------------------------------
# Figure F04: Extreme Sleep Duration with Efficiency Context
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Scatter plot of extreme sleep durations (<4h or >10h)
#                with sleep efficiency context, color-coded by data quality
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# A focused scatter plot of extreme sleep durations (<4 h or >10 h), plotting
# each record's sleep efficiency against its duration, color-coded by data
# quality. The horizontal dashed line marks 85% efficiency.
#
# INTERPRETATION:
# Very short sleep (<4 h) with low efficiency may reflect genuine insomnia,
# but extremely long sleep (>10 h) with low efficiency often points to
# calculation errors (e.g., time in bed was used instead of TST). If most
# extreme records are flagged as Major Issues, the flagging is working as
# intended. Unflagged extreme values warrant a closer look.
# ============================================================================
cat("Generating F04...\n")

if(all(c("sleep_duration_h", "sleep_efficiency_pct", "flag_severity") %in% names(clean_df))) {
  
  plot_df_10 <- clean_df %>%
    filter(!is.na(sleep_duration_h), !is.na(sleep_efficiency_pct), !is.na(flag_severity)) %>%
    mutate(
      extreme_type = case_when(
        sleep_duration_h < 4 ~ "Short sleep (<4h)",
        sleep_duration_h > 10 ~ "Long sleep (>10h)",
        TRUE ~ "Normal range"
      )
    )
  
  extreme_df <- plot_df_10 %>% filter(extreme_type != "Normal range")
  
  if(nrow(extreme_df) > 0) {
    p10 <- ggplot(extreme_df, aes(x = sleep_duration_h, y = sleep_efficiency_pct,
                                  color = flag_severity, shape = extreme_type)) +
      geom_point(size = 3, alpha = 0.7) +
      scale_color_manual(values = c("Clean" = sc_col("green"), 
                                    "Minor issues (1 flag)" = sc_col("orange"),
                                    "Major issues (2+ flags)" = sc_col("vermillion")),
                         name = "Data Quality") +
      labs(title = "Figure F04: Extreme Sleep Durations with Efficiency Context",
           subtitle = "COLOR-CODED by data quality | SHAPE indicates short vs long sleep (based on final corrected data)",
           x = "Sleep Duration (hours)", 
           y = "Sleep Efficiency (%)",
           shape = "Duration Type") +
      geom_hline(yintercept = 85, linetype = "dashed", color = "gray50", alpha = 0.7) +
      theme(legend.position = "bottom")
    
    print(p10)
  save_png(p10, "F04", subdir = "pipeline_cleaning")
    cat("✓ Figure F04 completed\n\n")
  } else {
    cat("⚠ No extreme values for Figure F04\n\n")
  }
}

# ----------------------------------------------------------------------------
# Figure F05: Flag Co-occurrence Heatmap
# ----------------------------------------------------------------------------
# DATA SOURCE: clean_df
# WHAT IT SHOWS: Heatmap showing how often different quality flags occur together
#                Helps identify clusters of related issues
# ============================================================================
# WHAT THIS FIGURE SHOWS:
# A heatmap showing how often pairs of data quality flags (Poor Efficiency,
# High SOL, High WASO, Extreme Duration) occur together in the same record.
# Darker cells indicate more frequent co-occurrence.
#
# INTERPRETATION:
# Some co-occurrence is clinically expected (e.g., high SOL with low
# efficiency). Isolated flags (light cells) suggest specific, isolated issues.
# If most flag pairs show high co-occurrence, it may indicate a general data
# quality problem affecting many records simultaneously, or that the flagging
# thresholds are correlated by design.
# ============================================================================
cat("Generating F05 (Flag co-occurrence heatmap)...\n")

if(!"flag_severity" %in% names(clean_df)) {
  .cfg <- pipeline_config
  clean_df$flag_severity <- eval_flag_severity(clean_df, .cfg)
  clean_df$flag_duration_extreme <- eval_duration_extreme(clean_df, .cfg)
}

# Co-occurrence is over the binary flag columns. flag_severity is a 3-level
# character label, not a flag: as.numeric() on it turned every row NA and the
# heatmap never drew (warnings 13 + "fewer than 2 complete flag columns").
# flag_duration_extreme is excluded: it is entirely NA on the study data, and
# one all-NA column empties complete.cases() and kills the heatmap.
binary_flag_cols <- c("flag_poor_efficiency", "flag_high_sol", "flag_high_waso",
                      "flag_sleep_calculation_issue")
flag_columns <- intersect(binary_flag_cols, names(clean_df))
names(flag_columns) <- gsub("^flag_", "", flag_columns)

if(length(flag_columns) >= 2) {
  
  flag_matrix <- clean_df %>%
    select(all_of(flag_columns)) %>%
    mutate(across(everything(), ~as.numeric(.)))
  
  flag_matrix <- flag_matrix[complete.cases(flag_matrix), ]
  
  if(nrow(flag_matrix) > 0 && ncol(flag_matrix) > 1) {
    n_flags <- ncol(flag_matrix)
    cooccurrence_matrix <- matrix(0, nrow = n_flags, ncol = n_flags)
    colnames(cooccurrence_matrix) <- names(flag_columns)
    rownames(cooccurrence_matrix) <- names(flag_columns)
    
    for(i in 1:n_flags) {
      for(j in 1:n_flags) {
        if(i != j) {
          cooccurrence_matrix[i, j] <- sum(flag_matrix[, i] == 1 & flag_matrix[, j] == 1, na.rm = TRUE)
        }
      }
    }
    
    heatmap_df <- as.data.frame(as.table(cooccurrence_matrix)) %>%
      rename(Flag1 = Var1, Flag2 = Var2, Count = Freq) %>%
      filter(Flag1 != Flag2, Count > 0)
    
    if(nrow(heatmap_df) > 0) {
      p11_heatmap <- ggplot(heatmap_df, aes(x = Flag1, y = Flag2, fill = Count)) +
        geom_tile(color = "white", linewidth = 1) +
        geom_text(aes(label = Count), size = 4, fontface = "bold") +
        scale_fill_gradient(low = sc_col("vermillion_tint"), high = sc_col("vermillion"), 
                            name = "Co-occurrence\nCount",
                            trans = "sqrt") +
        labs(title = "Figure F05: Data Quality Flag Co-occurrence Heatmap",
             subtitle = "Shows which quality issues tend to occur together (based on final corrected data)",
             x = "", y = "") +
        theme_minimal(base_size = 12) +
        theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 10),
              axis.text.y = element_text(size = 10),
              panel.grid = element_blank(),
              legend.position = "right")
      
      print(p11_heatmap)
  save_png(p11_heatmap, "F05", subdir = "pipeline_cleaning")
      cat("✓ Figure F05 (Heatmap) completed\n\n")
    } else {
      cat("⚠ Figure F05: no flag pairs co-occur in this run's data -- nothing to plot.\n\n")
      .mark_skip("pipeline_cleaning/F05.png",
                 "No flag pairs co-occurred in this run's data (all flags mutually exclusive or absent).")
    }
  } else {
    cat("⚠ Figure F05: fewer than 2 flag columns had complete (non-NA) data -- skipping.\n\n")
    .mark_skip("pipeline_cleaning/F05.png",
               "Fewer than 2 flag columns had complete (non-NA) data to compare this run.")
  }
} else {
  cat("⚠ Figure F05: fewer than 2 of the expected flag columns (flag_severity, flag_duration_extreme) exist -- skipping.\n\n")
  .mark_skip("pipeline_cleaning/F05.png",
             "Fewer than 2 of the expected flag columns (flag_severity, flag_duration_extreme) exist this run.")
}


# ============================================================================
# Figure 12 MERGED INTO STEP FLAG LEDGER (per VISUALIZATION_TREE_PROPOSAL.md §2 1.1)
# ============================================================================
# The former standalone "Figure 12: Pipeline Correction Progress" three-panel
# table (12_Pipeline_Correction_Progress.png) is removed. Its question --
# per-step counts and convergence -- is answered by the Step Flag Ledger
# (F15.png, generated by R/figure12_step_flag_table.R via
# generate_appendix_ledger() at the end of this script), which shows the same
# per-step counts against shared final standards, plus corrected/suppressed
# columns the old grid.arrange table lacked. The old figure also had a
# confirmed dead-space bug (grid.arrange fixed absolute row heights vs the
# 9-inch canvas, ~3.9in blank at bottom); merging removes it outright.
#
# Per-step metrics for reference (previously panels 1-3 of Fig 12) are still
# available in output/correction_status.csv (checkpoints A-E) and
# output/appendix_step_ledger.csv (full per-step ledger).
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 7: GENERATING DETECTION FIGURES F06-F14 (Auto-Detection Flags)\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n\n")

if(checkforerrors_exists && nrow(checkforerrors_processed) > 0) {
  
  # --------------------------------------------------------------------------
  # Figure F06: Error Category Distribution (Auto-Detection)
  # --------------------------------------------------------------------------
  # DATA SOURCE: checkforerrors_processed
  # WHAT IT SHOWS: Bar chart of error categories from algorithm detection
  #                Shows what types of issues are most common
  # ==========================================================================
  # WHAT THIS FIGURE SHOWS:
  # Bar chart of algorithm-detected error categories (Interval Format, Time
  # Order, Sleep Latency, WASO, Duration >24h, etc.), plus reference tables
  # for severity and current flag distribution.
  #
  # INTERPRETATION:
  # The most common error categories reveal systematic issues in data collection.
  # If one category dominates (e.g., Interval Format Errors), investigate the
  # root cause (e.g., inconsistent time entry format). High-severity categories
  # (Sleep Latency, Duration >24h) should be prioritized for manual correction.
  # ==========================================================================
  cat("Generating F06 (Error category distribution - Auto-detection)...\n")
  
  error_summary <- checkforerrors_processed %>%
    group_by(error_category) %>%
    summarise(count = n(), .groups = "drop") %>%
    mutate(percentage = count / sum(count) * 100,
           error_category = reorder(error_category, -count))
  
  # Bar chart (without title — will use patchwork annotation)
  p13_bar <- ggplot(error_summary, aes(x = error_category, y = count, fill = error_category)) +
    geom_bar(na.rm = TRUE, stat = "identity", alpha = 0.8) +
    geom_text(aes(label = paste0(format(count, big.mark=","), "\n(", round(percentage, 1), "%)")), 
              vjust = -0.3, size = 3) +
    scale_fill_sc() +
    # Headroom above the tallest bar: without it the count line of its label
    # sat outside the panel and was clipped (only "(82.7%)" showed).
    scale_y_continuous(expand = expansion(mult = c(0.02, 0.18))) +
    labs(x = "", y = "Count") +
    theme(axis.text.x = element_text(angle = 45, hjust = 1),
          legend.position = "none")
  
  # Severity reference table for error categories
  severity_df <- data.frame(
    Category = c("SOL Interval Format", "WASO Interval Format",
                 "Temporal: Time Order", "Temporal: Sleep Latency",
                 "Temporal: Awake-Getup", "Temporal: Duration >24h",
                 "Temporal: Unusual Pattern", "Metric Threshold",
                 "Timestamp Format", "Substance Input"),
    Severity = c("Low", "Low",
                 "Medium", "Medium", "Medium", "High",
                 "Low", "High",
                 "Medium", "Low"),
    Description = c("SOL entry format issue (e.g. MM:SS vs HH:MM)",
                    "WASO entry format issue",
                    "Sleep times in wrong chronological order",
                    "Bed-to-sleep latency exceeds threshold",
                    "Awake-to-getup interval exceeds threshold",
                    "Sleep period exceeds 24h boundary",
                    "Unusual but possibly valid sleep pattern",
                    "Sleep metric exceeds clinical threshold (SOL/SE/TST)",
                    "Clock-time entry format error",
                    "Substance count input anomaly"),
    stringsAsFactors = FALSE
  )
  
  severity_tab <- tableGrob(severity_df, rows = NULL,
                             theme = ttheme_minimal(
                               base_size = 9,
                               core = list(fg_params = list(hjust = 0, x = 0.03)),
                               colhead = list(fg_params = list(hjust = 0, x = 0.03, fontface = "bold"))
                             ))

  # Measure each table's ACTUAL rendered height instead of guessing a fixed
  # inch value (2026-09-17 fix). WHY: plot_layout(heights = unit(1.5, "in"))
  # below used to hardcode a guess for each table's height. tableGrob draws
  # at its natural size regardless of the panel it's given -- patchwork does
  # not rescale grob content to fit -- so when the real content (11 rows for
  # severity_tab, wrapped long descriptions) needed more room than the
  # guessed inches, it silently overflowed downward into whatever panel came
  # next (flag_tab), producing exactly the row-on-row text collision seen in
  # the rendered figure. This is the same dead-space/overflow bug class
  # already diagnosed and fixed for the old Figure 12 (see note above). The
  # fix: ask the grob itself how tall it is (sum of its own row heights,
  # converted to inches) and size its panel to match, with a small margin.
  .tbl_height_in <- function(tbl, margin_in = 0.15) {
    h <- tryCatch(
      grid::convertHeight(sum(tbl$heights), "in", valueOnly = TRUE),
      error = function(e) NA_real_
    )
    if (is.na(h) || h <= 0) return(1.5)  # fallback if measurement fails
    h + margin_in
  }
  severity_tab_h <- .tbl_height_in(severity_tab)
  
  # Current flag distribution from checkforerrors_summary
  flag_dist_df <- NULL
  if (exists("checkforerrors_summary") && is.list(checkforerrors_summary) &&
      "review_summary" %in% names(checkforerrors_summary)) {
    rs <- checkforerrors_summary$review_summary
    # One row per final status; the counts add up to the number of rows.
    flag_dist_df <- step8_status_counts(rs)
  }
  
  # Bar-chart and spacer panel heights are also fixed inches (not relative
  # "null" units) so the whole layout's total height is known up front and
  # save_png() can be told to render a canvas that's actually tall enough --
  # otherwise a tall pair of tables (measured above) would just squeeze the
  # bar chart into whatever was left of a hardcoded 9in canvas instead of
  # the canvas growing to fit the content.
  p13_bar_h <- 4.2
  p13_spacer_h <- 0.35

  if (!is.null(flag_dist_df)) {
    flag_tab <- tableGrob(flag_dist_df, rows = NULL,
                          theme = ttheme_minimal(
                            base_size = 9,
                            core = list(fg_params = list(hjust = 0, x = 0.03)),
                            colhead = list(fg_params = list(hjust = 0, x = 0.03, fontface = "bold"))
                          ))
    flag_tab_h <- .tbl_height_in(flag_tab)
    # Spacer row prevents the bar chart's rotated 45-degree x labels from
    # overflowing into severity_tab below (patchwork allocates panel height
    # from nominal geometry, not rendered label extent).
    p13_content <- (p13_bar / plot_spacer() / severity_tab / flag_tab)
    p13_heights <- unit(c(p13_bar_h, p13_spacer_h, severity_tab_h, flag_tab_h), "in")
  } else {
    flag_tab_h <- 0
    p13_content <- (p13_bar / plot_spacer() / severity_tab)
    p13_heights <- unit(c(p13_bar_h, p13_spacer_h, severity_tab_h), "in")
  }
  p13_total_h <- p13_bar_h + p13_spacer_h + severity_tab_h + flag_tab_h + 3.4
  # 3.4in = title/subtitle (~1.0) + rotated x labels and axis title of the bar
  # panel (~1.9) + margins. Absolute-height panels size the PANEL only, so
  # omitting the axis/label space clipped the top of the bar chart (2026-09-30).

  p13 <- p13_content +
    plot_layout(heights = p13_heights) +
    plot_annotation(
      title = "Figure F06: Distribution of Error/Review Categories (Auto-Detection)",
      subtitle = sprintf("Auto-detection (pre-correction): flags from timestamp parsing (Part A), temporal error_type (Part B), and sleep metrics validation (Part C: SOL>120min, SE<0 or >100%%, TST/TIB<0.5) | Total: %s (%.1f%% of all data)",
                         format(nrow(checkforerrors_processed), big.mark=","),
                         nrow(checkforerrors_processed)/nrow(clean_df) * 100),
      theme = theme(plot.title = element_text(hjust = 0.5, size = 14, face = "bold"),
                    plot.subtitle = element_text(hjust = 0.5, size = 10))
    )

  print(p13)
  save_png(p13, "F06", subdir = "pipeline_cleaning", h = p13_total_h)
  cat("✓ Figure F06 completed\n\n")
  
  # ----------------------------------------------------------------------------
  # Helper: compute adjacent timestamp gaps from clean_df's already-decoded,
  # already date-anchored *_hhmm_ampm columns (process_timestamp() output --
  # see R/timestamp_parse.R). Do not reimplement AM/PM decoding here; this is
  # exactly the class of bug that produced a false "590/126/134" candidate
  # count earlier in this audit (see 2026-09-04_work_log.md).
  # Recovered 2026-09-07: this block and Figures 13B/13C/13D below were
  # previously appended after the script's own COMPLETE FIGURE SUMMARY
  # section (and duplicated ~127x by a broken edit loop) instead of being
  # inserted here, so none of it ever ran. Rebuilt from the last-committed
  # clean baseline (git HEAD) plus this logic, recovered intact from the
  # corrupted working copy and re-verified line by line.
  # ----------------------------------------------------------------------------
  compute_adjacent_gaps <- function(df) {
    req <- c("time_bed_am_hhmm_ampm", "time_sleep_am_hhmm_ampm",
             "time_awake_am_hhmm_ampm", "time_getup_am_hhmm_ampm")
    if (!all(req %in% names(df))) return(NULL)
    df %>%
      transmute(
        gap_bed_sleep   = as.numeric(difftime(time_sleep_am_hhmm_ampm,
                                                 time_bed_am_hhmm_ampm,   units = "hours")),
        gap_sleep_awake = as.numeric(difftime(time_awake_am_hhmm_ampm,
                                                 time_sleep_am_hhmm_ampm, units = "hours")),
        gap_awake_getup = as.numeric(difftime(time_getup_am_hhmm_ampm,
                                                 time_awake_am_hhmm_ampm, units = "hours"))
      ) %>%
      tidyr::pivot_longer(everything(), names_to = "pair", values_to = "gap_hours") %>%
      filter(!is.na(gap_hours))
  }

  # --------------------------------------------------------------------------
  # Figure F07: Adjacent Timestamp Gap Distribution (raw, pre-correction)
  # --------------------------------------------------------------------------
  if (cfg_get("visualization.gap_analysis.enabled", TRUE, cfg = pipeline_config)) {
    cat("Generating Figure F07 (Adjacent Timestamp Gap Distribution)...\n")
    gaps <- compute_adjacent_gaps(clean_df)
    if (!is.null(gaps) && nrow(gaps) > 0) {
      pair_labels <- c(
        gap_bed_sleep   = "Bed -> Sleep",
        gap_sleep_awake = "Sleep -> Awake (TST)",
        gap_awake_getup = "Awake -> Getup"
      )
      gaps$pair_label <- factor(pair_labels[gaps$pair], levels = unname(pair_labels))

      # The 3-6h negative band is the locked candidate definition from
      # validation/derive_timegap_candidates.R (2026-09-02: 46 rows total,
      # gap_sleep_awake=39 / gap_awake_getup=6 / gap_bed_sleep=1). Counted
      # LIVE from this run's data, never hardcoded -- a label that can drift
      # out of sync with the real number is exactly what this audit exists
      # to prevent.
      band_counts <- gaps %>%
        filter(gap_hours < 0, abs(gap_hours) >= 3, abs(gap_hours) <= 6) %>%
        count(pair_label, name = "n_candidates", .drop = FALSE)

      flagged_color <- sc_col("vermillion")  # house convention: flagged/problematic data
      clean_color   <- sc_col("blue")  # house convention: clean/acceptable data

      p13b <- ggplot(gaps, aes(x = gap_hours)) +
        annotate("rect", xmin = -6, xmax = -3, ymin = 0, ymax = Inf,
                 fill = flagged_color, alpha = 0.12) +
        geom_vline(xintercept = c(-6, -3), linetype = "dashed",
                   color = flagged_color, linewidth = 0.6) +
        geom_histogram(na.rm = TRUE, binwidth = 0.25, fill = clean_color, alpha = 0.8, color = NA) +
        geom_text(data = band_counts,
                  aes(x = -4.5, y = Inf, label = paste0("n=", n_candidates)),
                  inherit.aes = FALSE, color = flagged_color, vjust = 1.6,
                  size = 3.2, fontface = "bold") +
        facet_wrap(~ pair_label, scales = "free", ncol = 1) +
        labs(
          title = "Figure F07: Adjacent Timestamp Gap Distribution (raw, pre-correction)",
          subtitle = paste0("Shaded band = 3-6h negative gap, the locked AM/PM-decode / ",
                            "field-swap candidate definition. Counts computed live from this run."),
          x = "Gap (hours) -- negative = the later event's clock time precedes the earlier one's",
          y = "Count"
        ) +
        theme_minimal(base_size = 13) +
        theme(strip.text = element_text(face = "bold"),
              plot.subtitle = element_text(size = 9))

      print(p13b)
      save_png(p13b, "F07", subdir = "pipeline_cleaning")
      cat(sprintf("✓ Figure F07 completed (candidates: %s)\n\n",
                  paste(sprintf("%s=%d", as.character(band_counts$pair_label),
                                band_counts$n_candidates), collapse = ", ")))
    } else {
      cat("⚠ Cannot generate Figure F07: timestamp columns missing or no valid gaps\n\n")
    }
  } else {
    cat("⊘ Figure F07 skipped (visualization.gap_analysis.enabled = false)\n\n")
  }

  # --------------------------------------------------------------------------
  # Figure F08: Synthetic Error-Injection Detection Outcomes (heatmap)
  # --------------------------------------------------------------------------
  if (cfg_get("visualization.detection_outcomes.enabled", TRUE, cfg = pipeline_config)) {
    cat("Generating Figure F08 (Detection Outcomes Heatmap)...\n")
    # This table is a benchmark result, not study data: it only exists after
    # validation/synthetic/ has been run. Until 2026-11-04 the path was
    # relative-only, so a run from an installed package could never produce
    # F08 and the reason given was just "not found". Look in the installed
    # package first (if the table is ever shipped in inst/extdata), then fall
    # back to the repository-relative path, and name what was searched when
    # neither exists.
    det_rel <- "validation/synthetic/results/detection_outcomes_v4_current.csv"
    det_candidates <- c(
      system.file("extdata", "detection_outcomes_v4_current.csv", package = "sleepcleanr"),
      det_rel
    )
    det_candidates <- det_candidates[nzchar(det_candidates)]
    det_found <- det_candidates[file.exists(det_candidates)]
    det_path <- if (length(det_found) > 0) det_found[[1]] else NA_character_
    if (!is.na(det_path)) {
      det_raw <- read.csv(det_path, stringsAsFactors = FALSE)
      det <- det_raw %>% filter(category != "no_error_control")
      outcome_cols <- c("CORRECT", "FLAGGED_UNRESOLVED", "MISREPAIRED", "MISSED", "NO_MATCH")
      outcome_cols <- outcome_cols[outcome_cols %in% names(det)]
      det_long <- det %>%
        select(category, n, all_of(outcome_cols)) %>%
        pivot_longer(all_of(outcome_cols), names_to = "outcome", values_to = "count") %>%
        mutate(pct = 100 * count / n,
               outcome = factor(outcome, levels = outcome_cols))
      cat_order <- det %>% arrange(desc(CORRECT / n)) %>% pull(category)
      det_long$category <- factor(det_long$category, levels = rev(cat_order))
      modal_n <- as.numeric(names(sort(table(det$n), decreasing = TRUE))[1])
      off_modal <- det %>% filter(n != modal_n)
      off_modal_note <- if (nrow(off_modal) > 0) {
        paste0(" ", paste(sprintf("%s n=%d (not %d)", off_modal$category, off_modal$n, modal_n),
                           collapse = "; "), " -- see category description in error_catalog.yaml.")
      } else ""

      p13c <- ggplot(det_long, aes(x = outcome, y = category, fill = pct)) +
        geom_tile(color = "white", linewidth = 0.6) +
        geom_text(aes(label = ifelse(pct > 0, sprintf("%.0f%%", pct), "")),
                   size = 3.2, color = "grey15") +
        scale_fill_gradient(low = "white", high = sc_col("blue"), limits = c(0, 100),
                             name = "% of n") +
        labs(
          title = "Figure F08: Synthetic Error-Injection Detection Outcomes",
          subtitle = paste0(
            "n = ", format(sum(det$n), big.mark = ","),
            " injected rows across ", length(unique(det$category)),
            " error categories (ground truth: validation/synthetic/ground_truth_enrichment.csv). ",
            off_modal_note,
            " no_error_control excluded (specificity check, reported separately)."
          ),
          x = NULL, y = NULL
        ) +
        theme_minimal(base_size = 12) +
        theme(axis.text.x = element_text(angle = 30, hjust = 1),
              plot.subtitle = element_text(size = 8),
              panel.grid = element_blank())

      print(p13c)
      save_png(p13c, "F08", subdir = "pipeline_cleaning")
      cat(sprintf("✓ Figure F08 completed (%d categories, %s total injected rows)\n\n",
                  length(unique(det$category)), format(sum(det$n), big.mark = ",")))
    } else {
      det_looked <- paste(det_candidates, collapse = ", ")
      cat(sprintf("⚠ Cannot generate Figure F08: detection_outcomes_v4_current.csv not found (looked in %s; run the validation/synthetic/ benchmark harness first)\n\n",
                    det_looked))
      .mark_skip("pipeline_cleaning/F08.png",
                 sprintf("detection_outcomes_v4_current.csv not found (looked in %s); run the validation/synthetic/ benchmark harness first.", det_looked))
    }
  } else {
    cat("⊘ Figure F08 skipped (visualization.detection_outcomes.enabled = false)\n\n")
  }

  # --------------------------------------------------------------------------
  # Figure F09: Cleaning Thresholds vs Bland-Altman Measurement-Noise Ratio
  # --------------------------------------------------------------------------
  if (cfg_get("visualization.threshold_noise.enabled", TRUE, cfg = pipeline_config)) {
    cat("Generating Figure F09 (Threshold vs Noise Ratio)...\n")
    if (exists(".ba_result") && !is.null(.ba_result)) {
      ba_df <- as.data.frame(.ba_result)
      n_no_ba <- sum(is.na(ba_df$ratio_to_noise))
      ba_df <- ba_df[!is.na(ba_df$ratio_to_noise), ]
      if (nrow(ba_df) > 0) {
        ba_df$threshold_name <- factor(ba_df$threshold_name,
                                        levels = ba_df$threshold_name[order(ba_df$ratio_to_noise)])
        p13d <- ggplot(ba_df, aes(x = ratio_to_noise, y = threshold_name, fill = ratio_to_noise)) +
          geom_vline(xintercept = c(2, 3), linetype = "dashed", color = "grey40", linewidth = 0.5) +
          geom_col(na.rm = TRUE, width = 0.6) +
          geom_text(aes(label = sprintf("%.1fx", ratio_to_noise)),
                    hjust = -0.15, size = 3.4, color = "grey20") +
          scale_fill_gradient2(low = sc_col("vermillion"), mid = "grey85", high = sc_col("blue"),
                                midpoint = 3, guide = "none") +
          labs(
            title = "Figure F09: Cleaning Thresholds vs Bland-Altman Measurement Noise",
            subtitle = paste0(
              "Ratio = threshold value / 95% limits-of-agreement half-width (self-report vs ",
              "pipeline-computed). Dashed lines at 2x (borderline) and 3x (safe) per ",
              "validate_thresholds()'s own rule.",
              if (n_no_ba > 0) sprintf(" %d threshold(s) omitted -- no self-report counterpart to validate against (e.g. SE, TST/TIB ratio).", n_no_ba) else ""
            ),
            x = "Threshold / measurement-noise ratio", y = NULL
          ) +
          theme_minimal(base_size = 13) +
          theme(plot.subtitle = element_text(size = 8.5))

        print(p13d)
        save_png(p13d, "F09", subdir = "pipeline_cleaning")
        cat(sprintf("✓ Figure F09 completed (%s)\n\n",
                    paste(sprintf("%s=%.1fx", ba_df$threshold_name, ba_df$ratio_to_noise), collapse = ", ")))
      } else {
        cat("⚠ Cannot generate Figure F09: no thresholds have a valid noise ratio (no BA data)\n\n")
      }
    } else {
      cat("⚠ Cannot generate Figure F09: .ba_result not available (corrected_ema_data missing or validate_thresholds() failed earlier in this run)\n\n")
    }
  } else {
    cat("⊘ Figure F09 skipped (visualization.threshold_noise.enabled = false)\n\n")
  }

  # --------------------------------------------------------------------------
  # Figure F10: Sleep Duration - Clean vs Flagged (PRE-CORRECTION / AUTO-DETECTION)
  # DATA SOURCE: checkforerrors_processed (from _checkforerrors flags)
  # WHAT IT SHOWS: Distribution of sleep duration for algorithm-detected issues
  #                - No Issues (Clean): Records with no _checkforerrors flags
  #                - Needs Review: Records flagged by algorithm (before manual review)
  # ==========================================================================
  # WHAT THIS FIGURE SHOWS:
  # Density curves comparing sleep duration for algorithm-flagged records vs.
  # a random sample of clean (unflagged) records. This reveals whether flagged
  # records have systematically different sleep durations.
  #
  # INTERPRETATION:
  # If flagged records cluster at extreme durations (<4 h or >10 h), the
  # algorithm is correctly identifying outliers. If flagged records overlap
  # heavily with clean ones, the algorithm may be too sensitive (high false
  # positive rate). A clean separation suggests the flagging criteria are
  # working well.
  # ==========================================================================
  cat("Generating F10 (Pre-correction: Auto-detection flags)...\n")
  
  if("sleep_duration_h" %in% names(checkforerrors_processed) && sum(!is.na(checkforerrors_processed$sleep_duration_h)) > 0) {
    
    clean_sample_size <- min(5000, sum(!is.na(clean_df$sleep_duration_h)))
    
    clean_sample <- clean_df %>% 
      filter(!is.na(sleep_duration_h)) %>%
      mutate(status = "No Issues (Clean) - No _checkforerrors flags") %>%
      slice_sample(n = clean_sample_size)
    
    flagged_data <- checkforerrors_processed %>%
      filter(!is.na(sleep_duration_h)) %>%
      mutate(status = "Needs Review (Auto-detected) - Has _checkforerrors flags")
    
    if(nrow(flagged_data) > 0) {
      comparison_df <- bind_rows(clean_sample, flagged_data)
      
      # Get counts for subtitle
      clean_count <- nrow(clean_sample)
      flagged_count <- nrow(flagged_data)
      
      p14 <- ggplot(comparison_df, aes(x = sleep_duration_h, fill = status, color = status)) +
        geom_density(na.rm = TRUE, alpha = 0.4, linewidth = 0.8) +
        scale_fill_manual(values = c("No Issues (Clean) - No _checkforerrors flags" = sc_col("green"), 
                                     "Needs Review (Auto-detected) - Has _checkforerrors flags" = sc_col("vermillion"))) +
        scale_color_manual(values = c("No Issues (Clean) - No _checkforerrors flags" = sc_col("green"), 
                                      "Needs Review (Auto-detected) - Has _checkforerrors flags" = sc_col("vermillion"))) +
        labs(title = "Figure F10: Sleep Duration Distribution (Pre-Correction / Auto-Detection)",
             subtitle = paste0("Based on _checkforerrors flags (algorithm only, no manual corrections) | ",
                               "Clean sample: ", clean_count, " records | ",
                               "Flagged: ", flagged_count, " records"),
             x = "Sleep Duration (hours)", 
             y = "Density",
             fill = "Status", color = "Status") +
        theme_minimal(base_size = 12) +
        theme(legend.position = "bottom")
      
      print(p14)
  save_png(p14, "F10", subdir = "pipeline_cleaning")
      cat("✓ Figure F10 completed (using _checkforerrors auto-detection)\n\n")
    } else {
      cat("⚠ No flagged data for Figure F10 -- review queue is empty (see below).\n\n")
      .mark_skip("pipeline_cleaning/F10.png",
                 "No records remain in the pre-correction review queue with usable sleep_duration_h.")
      .explain_no_review_figures()
    }
  } else {
    cat("⚠ No valid sleep duration data for Figure F10 -- review queue is empty (see below).\n\n")
    .mark_skip("pipeline_cleaning/F10.png",
               "No usable sleep_duration_h values in the pre-correction review queue.")
    .explain_no_review_figures()
  }
  
  # --------------------------------------------------------------------------
  # Figure F11: Timing of Flagged Temporal Patterns Over the Study Period
  # --------------------------------------------------------------------------
  # DATA SOURCE: clean_df$error_type / clean_df$unusual_type (2026-09-17:
  # was checkforerrors_processed$error_category -- see note below)
  # ==========================================================================
  # NOTE (2026-09-17): this figure was silently blank on the real (N=237)
  # dataset. Root cause, confirmed by Cyra: checkforerrors_processed only
  # carries records still in the auto-detection REVIEW QUEUE. On the real
  # run, 272 SELF_REPORTED_FLAG + 149 metric-threshold rows had all already
  # been reviewed and accepted as valid (confirmed_not_error_do_not_correct)
  # -- correctly suppressed, not a bug -- leaving 1 row (an exercise flag)
  # with no time_bed_corrected, filtered out below, so timeline_data had 0
  # rows and nothing was drawn. That's an empty review QUEUE, not an empty
  # error HISTORY -- exactly the queue-vs-broken distinction
  # .explain_no_review_figures() exists for (~L476), which this figure
  # wasn't wired into.
  #
  # Fix: read clean_df's error_type/unusual_type instead -- the pipeline's
  # original per-record temporal classification from Step 6, populated for
  # every record regardless of later human review, so this plots the full
  # study period rather than only whatever is still queued (34 real rows on
  # the N=237 dataset). If this is still empty, print the same explanation
  # used for F06 and F10-F14 instead of silently writing nothing.
  #
  # WHAT THIS FIGURE SHOWS:
  # Stacked area chart of when timestamp-order and awake/getup/bed-sleep
  # "suspicious pattern" flags occur over the study timeline, by type.
  #
  # INTERPRETATION (non-destructive framing): a flag here does not mean the
  # record was wrong. Most flagged records were manually reviewed and kept
  # unchanged (see Figure F22) -- self-report/measured mismatches are
  # preserved as data, not corrected toward an assumed ground truth. This
  # figure shows WHEN patterns worth a look occurred, not a defect count.
  # Patterns concentrated at the study start suggest a learning curve or
  # instruction issues; spikes on specific dates may indicate protocol
  # changes or data collection disruptions.
  # ==========================================================================
  cat("Generating F11 (Timing of flagged temporal patterns)...\n")

  # clean_df is the Step-4 frame (before classification), so it has no
  # error_type/unusual_type; those are attached at Steps 5-6 and live in
  # corrected_ema_data (2026-09-30).
  fig15_src <- get0("corrected_ema_data", ifnotfound = NULL)

  if (is.data.frame(fig15_src) &&
      all(c("time_bed_corrected", "error_type", "unusual_type") %in% names(fig15_src))) {

    timeline_data <- fig15_src %>%
      filter(!is.na(time_bed_corrected), !is.na(error_type) | !is.na(unusual_type)) %>%
      # Monthly bins: with a few dozen flagged records, a per-day stacked area
      # drew misleading slanted blocks between isolated dates.
      mutate(date = as.Date(format(as.Date(time_bed_corrected), "%Y-%m-01")),
             pattern_type = ifelse(!is.na(error_type), error_type, unusual_type)) %>%
      group_by(date, pattern_type) %>%
      summarise(count = n(), .groups = "drop")

    if (nrow(timeline_data) > 0) {
      p15 <- ggplot(timeline_data, aes(x = date, y = count, fill = pattern_type)) +
        geom_col(na.rm = TRUE, position = "stack", alpha = 0.85, width = 25) +
        scale_x_date(date_breaks = "3 months", date_labels = "%Y-%m") +
        scale_fill_sc(name = "Pattern Type") +
        labs(title = "Figure F11: Timing of Flagged Temporal Patterns Over the Study Period",
             subtitle = paste0("Records with a timestamp-order or awake/getup/bed-sleep pattern flag (Step 6 classification), counted per month. ",
                               "A flag is not a verdict that the record is wrong -- most were reviewed and kept unchanged (see Figure F22)."),
             x = "Month",
             y = "Number of Records") +
        theme(legend.position = "bottom",
              legend.text = element_text(size = 8))

      print(p15)
  save_png(p15, "F11", subdir = "pipeline_cleaning")
      cat("✓ Figure F11 completed\n\n")
    } else {
      cat("ℹ Figure F11: no timestamped error_type/unusual_type records found -- nothing to plot.\n")
      .mark_skip("pipeline_cleaning/F11.png",
                 "No record has both a bed timestamp and an error_type/unusual_type classification.")
      .explain_no_review_figures()
    }
  } else {
    cat("⚠ Missing time_bed_corrected/error_type/unusual_type in corrected_ema_data -- skipping Figure F11\n")
    .mark_skip("pipeline_cleaning/F11.png",
               "time_bed_corrected / error_type / unusual_type not present in corrected_ema_data.")
    .explain_no_review_figures()
  }
  
  # --------------------------------------------------------------------------
  # Figure F12: Most Common Error Patterns (Auto-Detection)
  # --------------------------------------------------------------------------
  # DATA SOURCE: checkforerrors_processed$auto_error_desc
  # WHAT IT SHOWS: Horizontal bar chart of most common specific error patterns
  # ==========================================================================
  # WHAT THIS FIGURE SHOWS:
  # A horizontal bar chart ranking the most frequent specific error patterns
  # (e.g., temporal order errors, SOL metric issues, interval format errors).
  #
  # INTERPRETATION:
  # The dominant error patterns reveal where to focus correction efforts.
  # Temporal errors suggest participants misunderstood the time entry interface.
  # SOL/WASO metric issues may indicate a problem with how these values were
  # calculated or reported. Patterns appearing in only a few records are likely
  # individual mistakes rather than systemic problems.
  # ==========================================================================
  cat("Generating F12 (Common error patterns - Auto-detection)...\n")
  
  if("auto_error_desc" %in% names(checkforerrors_processed)) {
    
    cat("  Analyzing error patterns...\n")
    
    pattern_data <- checkforerrors_processed %>%
      mutate(
        specific_pattern = case_when(
          grepl("\\[Temporal\\].*Error", auto_error_desc) ~ "Temporal order error",
          grepl("\\[Temporal\\].*Unusual", auto_error_desc) ~ "Unusual sleep pattern",
          grepl("\\[Metrics\\].*SOL:", auto_error_desc) ~ "SOL metric abnormal",
          grepl("\\[Metrics\\].*SE:", auto_error_desc) ~ "Sleep efficiency abnormal",
          grepl("\\[Metrics\\].*TST/TIB:", auto_error_desc) ~ "TST/TIB ratio abnormal",
          # SOL estimate checks: notes read "SOL_estimate:<reason>", not "SOL:"
          # -- without this every metric flag fell into "Other" and the figure
          # was skipped.
          grepl("\\[Metrics\\].*SOL_estimate:", auto_error_desc) ~ "SOL estimate inconsistent",
          grepl("\\[Metrics\\].*WASO_estimate:", auto_error_desc) ~ "WASO estimate inconsistent",
          grepl("duration_totalmin_sol_estimate_am", auto_error_desc) ~ "SOL interval format",
          grepl("duration_totalmin_waso_estimate_am", auto_error_desc) ~ "WASO interval format",
          grepl("\\[Amount\\]", auto_error_desc) ~ "Amount input anomaly",
          grepl("\\[Interval\\]", auto_error_desc) ~ "Other interval format error",
          grepl("\\[Timestamp\\]", auto_error_desc) ~ "Timestamp parse warning",
          TRUE ~ "Other"
        )
      )
    
    cat("  Pattern distribution:\n")
    pattern_dist <- table(pattern_data$specific_pattern)
    print(pattern_dist)
    
    # "Other" (no named pattern matched) is shown, labelled, and placed last so
    # a reader sees what share of the queue the named patterns do NOT explain.
    # The figure is still skipped when nothing at all was named.
    pattern_summary <- pattern_data %>%
      mutate(specific_pattern = ifelse(specific_pattern == "Other",
                                       "Other / unclassified", specific_pattern)) %>%
      group_by(specific_pattern) %>%
      summarise(count = n(), .groups = "drop") %>%
      arrange(specific_pattern == "Other / unclassified", desc(count)) %>%
      mutate(specific_pattern = factor(specific_pattern, levels = rev(unique(specific_pattern))))
    
    if(any(pattern_summary$specific_pattern != "Other / unclassified")) {
      p16 <- ggplot(pattern_summary, aes(x = specific_pattern, y = count, fill = count)) +
        geom_bar(na.rm = TRUE, stat = "identity", alpha = 0.8) +
        geom_text(aes(label = format(count, big.mark=",")), hjust = -0.1, size = 3.5) +
        scale_x_discrete(labels = function(x) {
          sapply(x, function(s) paste(strwrap(s, width = 35), collapse = "\n"))
        }) +
        scale_fill_gradient(low = sc_col("orange"), high = sc_col("vermillion"), name = "Count") +
        labs(title = "Figure F12: Most Common Error/Review Patterns (Auto-Detection)",
             x = "", y = "Count") +
        coord_flip() +
        scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
        theme_minimal(base_size = 11) +
        theme(legend.position = "bottom")
      
      print(p16)
  save_png(p16, "F12", subdir = "pipeline_cleaning")
      cat("✓ Figure F12 completed\n\n")
    } else {
      cat("⚠ No specific patterns identified (all 'Other') -- review queue is empty (see below).\n\n")
      .mark_skip("pipeline_cleaning/F12.png",
                 "All records remaining in the review queue fell into 'Other' -- no named pattern matched, or the queue is empty.")
      .explain_no_review_figures()
    }
  } else {
    cat("⚠ Figure F12: auto_error_desc column not available -- skipping.\n\n")
    .mark_skip("pipeline_cleaning/F12.png",
               "auto_error_desc column not present in checkforerrors_processed this run.")
  }
  
  # --------------------------------------------------------------------------
  # Figure F13: Flagged Records by Participant (Auto-Detection)
  # --------------------------------------------------------------------------
  # DATA SOURCE: checkforerrors_processed (flag count), clean_df (each
  # participant's own total observed days, used only as a denominator)
  # WHAT IT SHOWS: Top 15 participants by algorithm-detected flag RATE
  # (flags / that participant's own total observed days), not raw count.
  # ==========================================================================
  # WHAT THIS FIGURE SHOWS:
  # Bar chart of the 15 participants with the highest share of their
  # observed days carrying an algorithm-detected flag, ranked from most to
  # least.
  #
  # WHY RATE, NOT RAW COUNT: participants are observed for very different
  # numbers of days. A raw flag count confounds "flagged a lot" with
  # "observed for a long time" -- 5 flags out of 75 days (7%) is not the
  # same as 5 flags out of 5 days (100%). Normalizing by each participant's
  # own total observed days makes the bars comparable across participants.
  #
  # INTERPRETATION:
  # A few participants with a high flag RATE suggests individual-level
  # issues (non-compliance, misunderstanding instructions, consistently
  # lower data quality on the days they did report). A flag does not mean
  # the record is wrong -- many flags mark a self-report vs. measured
  # discrepancy that this pipeline deliberately preserves as data, not an
  # error to correct (see Figure F22 / F29 / F30). High-rate participants are
  # worth a manual look, not automatic exclusion.
  # ==========================================================================
  cat("Generating F13 (Flagged records by participant - Auto-detection, rate-normalized)...\n")

  if("pid" %in% names(checkforerrors_processed) && "pid" %in% names(clean_df)) {

    pid_totals <- clean_df %>%
      group_by(pid) %>%
      summarise(total_days = n(), .groups = "drop")

    participant_errors <- checkforerrors_processed %>%
      group_by(pid) %>%
      summarise(error_count = n(), .groups = "drop") %>%
      left_join(pid_totals, by = "pid") %>%
      filter(!is.na(total_days), total_days > 0) %>%
      mutate(flag_rate_pct = error_count / total_days * 100) %>%
      arrange(desc(flag_rate_pct)) %>%
      mutate(rank = row_number(),
             pid_label = ifelse(rank <= 15, as.character(pid), "Other")) %>%
      filter(pid_label != "Other")

    if(nrow(participant_errors) > 0) {
      p17 <- ggplot(participant_errors,
                    aes(x = reorder(pid_label, -flag_rate_pct), y = flag_rate_pct, fill = flag_rate_pct)) +
        geom_bar(na.rm = TRUE, stat = "identity", alpha = 0.7) +
        geom_text(aes(label = sprintf("%.0f%% (%d/%d)", flag_rate_pct, error_count, total_days)),
                  vjust = -0.3, size = 2.8) +
        scale_y_continuous(expand = expansion(mult = c(0, 0.10))) +
        scale_fill_gradient(low = sc_col("orange"), high = sc_col("vermillion"), name = "Flag Rate (%)") +
        labs(title = "Figure F13: Top 15 Participants by Flag Rate (Auto-Detection)",
             subtitle = sprintf("Flags as %% of each participant's own total observed days. Total participants with algorithm-detected issues: %d", length(unique(checkforerrors_processed$pid))),
             x = "Participant ID",
             y = "% of Observed Days Flagged") +
        guides(fill = guide_colorbar(barwidth = grid::unit(8, "cm"), barheight = grid::unit(0.4, "cm"),
                                     title.position = "top", title.hjust = 0.5)) +
        theme(axis.text.x = element_text(angle = 45, hjust = 1),
              legend.position = "bottom")

      print(p17)
  save_png(p17, "F13", subdir = "pipeline_cleaning")
      cat("✓ Figure F13 completed (rate-normalized)\n\n")
    }
  }
  
  # --------------------------------------------------------------------------
  # Figure F14: Auto-Detected Review Flags Dashboard
  # --------------------------------------------------------------------------
  # DATA SOURCE: review_output from checkforerrors_processing.R
  # WHAT IT SHOWS: Dashboard of algorithm-detected issues
  #                - Left: Key metrics (Total records, Manually Corrected, Auto-detected)
  #                - Right: Pie chart of issue types (Temporal, Metrics, Interval, etc.)
  # NOTE: This is PRE-correction detection, different from Figure F01 (POST-correction)
  # ==========================================================================
  cat("Generating F14 (Auto-detected review flags dashboard)...\n")
  
  if(exists("review_output") && is.list(review_output) && 
     "checkforerrors_df" %in% names(review_output) && 
     nrow(review_output$checkforerrors_df) > 0) {
    
    checkforerrors_df <- review_output$checkforerrors_df
    total_records <- nrow(corrected_ema_data)
    flagged_records <- nrow(checkforerrors_df)
    manually_corrected_count <- sum(corrected_ema_data$manually_corrected, na.rm = TRUE)
    
    if("auto_error_desc" %in% names(checkforerrors_df)) {
      
      review_classification <- checkforerrors_df %>%
        mutate(
          review_source = case_when(
            grepl("\\[Temporal\\]", auto_error_desc, ignore.case = TRUE) ~ "Temporal Issues",
            grepl("\\[Metrics\\]", auto_error_desc, ignore.case = TRUE) ~ "Metrics Issues",
            grepl("\\[Amount\\]", auto_error_desc, ignore.case = TRUE) ~ "Amount/Input Flags",
            grepl("\\[Interval\\]", auto_error_desc, ignore.case = TRUE) ~ "Interval Format Errors",
            grepl("\\[Timestamp\\]", auto_error_desc, ignore.case = TRUE) ~ "Timestamp Format Errors",
            TRUE ~ "Other Issues"
          )
        ) %>%
        group_by(review_source) %>%
        summarise(count = n(), .groups = "drop") %>%
        mutate(
          percentage = count / flagged_records * 100,
          review_source = factor(review_source,
                                 levels = c("Temporal Issues", "Metrics Issues",
                                            "Amount/Input Flags", "Interval Format Errors",
                                            "Timestamp Format Errors",
                                            "Other Issues"))
        )
      
      summary_stats <- data.frame(
        metric = c("Total Records", 
                   "Manually Corrected\n(Human-reviewed & fixed)", 
                   "Auto-Detected\n(Needs human review)"),
        value = c(format(total_records, big.mark=","),
                  sprintf("%d (%.1f%%)", manually_corrected_count, manually_corrected_count/total_records*100),
                  sprintf("%d (%.1f%%)", flagged_records, flagged_records/total_records*100))
      )
      
      p18_left <- ggplot(summary_stats, aes(x = metric)) +
        geom_text(aes(y = 1.06, label = value), size = 6, fontface = "bold") +
        geom_text(aes(y = 0.92, label = metric), size = 3.4, color = "gray30", lineheight = 1.05) +
        ylim(0.7, 1.3) +
        labs(title = "Key Metrics", 
             subtitle = "Manually corrected = fixed by human review\nAuto-detected = algorithm-identified potential issues") +
        theme_void() +
        theme(plot.title = element_text(hjust = 0.5, size = 12, face = "bold"),
              plot.subtitle = element_text(hjust = 0.5, size = 8, color = "gray50"))
      
      p18_right <- ggplot(review_classification, aes(x = "", y = percentage, fill = review_source)) +
        geom_bar(na.rm = TRUE, stat = "identity", width = 1, alpha = 0.85) +
        coord_polar("y", start = 0) +
        geom_text(aes(label = sprintf("%s\n%.1f%%", count, percentage)), 
                  position = position_stack(vjust = 0.5), size = 3) +
        scale_fill_manual(
          values = c("Temporal Issues" = sc_col("vermillion"),
                     "Metrics Issues" = sc_col("orange"),
                     "Amount/Input Flags" = sc_col("pink"),
                     "Interval Format Errors" = sc_col("blue"),
                     "Timestamp Format Errors" = sc_col("green"),
                     "Other Issues" = sc_col("grey")),
          name = "Issue Type"
        ) +
        labs(title = "Auto-Detected Issues Breakdown",
             subtitle = sprintf("Total: %s records flagged by algorithm", format(flagged_records, big.mark=","))) +
        theme_void() +
        theme(plot.title = element_text(hjust = 0.5, size = 11, face = "bold"),
              plot.subtitle = element_text(hjust = 0.5, size = 8, color = "gray50"),
              legend.position = "right",
              legend.text = element_text(size = 8))
      
      p18 <- (p18_left | p18_right) + 
        plot_layout(widths = c(0.45, 0.55)) +
        plot_annotation(
          title = "Figure F14: Auto-Detected Review Flags Dashboard",
          subtitle = sprintf("Based on auto-detection from checkforerrors_processing.R | %d records (%.1f%%) need review, %d (%.1f%%) already corrected",
                             flagged_records, flagged_records/total_records*100,
                             manually_corrected_count, manually_corrected_count/total_records*100),
          theme = theme(plot.title = element_text(hjust = 0.5, size = 14, face = "bold"),
                        plot.subtitle = element_text(hjust = 0.5, size = 9))
        )
      
      print(p18)
  save_png(p18, "F14", subdir = "pipeline_cleaning")
      cat("✓ Figure F14 completed (using checkforerrors_processing.R output)\n\n")
      
      cat("\n--- Auto-Detected Issues Breakdown (Figure F14) ---\n")
      print(review_classification)
      
      cat("\n--- Interpretation Guide for Figure F14 ---\n")
      cat("  • Manually Corrected: Records fixed by human review (no longer need attention)\n")
      cat("  • Auto-Detected: Algorithm-flagged records requiring human review\n")
      cat("  • Temporal Issues: Chronological order errors (e.g., sleep before bed)\n")
      cat("  • Metrics Issues: Abnormal SOL, SE, or TST/TIB ratio\n")
      cat("  • Amount/Input Flags: Substance amount input anomalies\n")
      cat("  • Interval Format: Duration values with formatting issues\n")
      cat("  • Timestamp Format: Time values with formatting issues\n")
      
      overlap <- sum(corrected_ema_data$manually_corrected & 
                       corrected_ema_data$row_id %in% checkforerrors_df$row_id, na.rm = TRUE)
      
      cat(sprintf("\n--- Quality Check ---\n"))
      cat(sprintf("  Overlap (corrected but still flagged by algorithm): %d\n", overlap))
      if(overlap == 0) {
        cat("  ✓ Good: No corrected records appear in auto-detected list\n")
      } else {
        cat("  ⚠ Warning: Some corrected records still flagged - may need re-review\n")
      }
      
    } else {
      cat("⚠ 'auto_error_desc' column not found in checkforerrors_df\n")
    }
    
  } else {
    cat("⚠ review_output or checkforerrors_df not available\n")
    cat("  Please run: source('checkforerrors_processing.R') to generate review_output\n")
  }
}

# ============================================================================
# FIGURES 19-21: UNIFIED CLASSIFICATION SUMMARY (Based on checkforerrors_summary)
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 8: GENERATING FIGURES F16, F17-F21, F29-F37 (Unified Classification)\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n\n")

if (exists("checkforerrors_summary") && is.list(checkforerrors_summary) && 
    "review_summary" %in% names(checkforerrors_summary)) {
  
  review_summary <- checkforerrors_summary$review_summary
  
  # --------------------------------------------------------------------------
  # Figure 19 FOLDED INTO FIGURE 13 (per VISUALIZATION_TREE_PROPOSAL.md §2 1.2)
  # --------------------------------------------------------------------------
  # The former standalone "Figure 19: Final Data Quality Status" bar chart is
  # dropped as a separate file. Its content -- the CLEAN vs DURATION_ISSUE vs
  # TIMESTAMP_ISSUE vs SELF_REPORTED_FLAG split -- is exactly what Figure 13's
  # flag_dist_df table (flag_tab above) already renders, coarser but identical
  # in source (checkforerrors_summary$review_summary). Keeping both was
  # redundant; the fold removes the duplicate, not the information.
  #
  # NEEDS_REVIEW detail (72 records, retained for reference):
  #   Source: checkforerrors_processing.R Part C -- auto-detected sleep metric
  #   anomalies that survive all corrections but are NOT timestamp/duration/
  #   substance-amount errors (those have zero flags in Parts A/B).
  #     SOL excessive ( > 120 min )          61
  #     SOL zero      ( == 0 min )            2
  #     SOL lt15      ( < 15 min )            3
  #     SE anomalies  ( efficiency < 0% )     6
  #                          Total:          72
  #   These require case-by-case human judgment (genuine insomnia vs data error).
  # --------------------------------------------------------------------------
  
  # --------------------------------------------------------------------------
  # Figure F16: Per-Participant Final Flag Rate (Ranked Table)
  # --------------------------------------------------------------------------
  # REDESIGNED (per VISUALIZATION_TREE_PROPOSAL.md; MultiQC "General
  # Statistics table" precedent for one-metric-per-sample at large N): the
  # per-participant rate calculation below is unchanged and was already
  # correct -- only the render form was the problem. At N in the hundreds
  # (this benchmark: N=237), one bar per participant is unreadable. This
  # now renders as a sorted table of the participants with the highest
  # flagged-record rate -- the ones worth a second look first -- instead
  # of a full-width bar-per-participant chart.
  #
  # Non-destructive framing: a high flag rate does NOT mean the data is
  # "bad" or "wrong". A flag marks a record that differs from an automatic
  # expectation, including self-report vs. measured discrepancies that
  # this pipeline deliberately preserves rather than corrects (see
  # F02 and F29/F30). "Worth a second look," not "discard."
  # --------------------------------------------------------------------------
  cat("Generating F16 (Per-Participant Flag Rate - Ranked Table)...\n")

  if ("flag_severity" %in% names(clean_df) && "pid" %in% names(clean_df)) {
    pid_flags <- clean_df %>%
      filter(!is.na(flag_severity)) %>%
      group_by(pid, flag_severity) %>%
      summarise(n = n(), .groups = "drop") %>%
      group_by(pid) %>%
      mutate(total = sum(n), pct = n / total * 100) %>%
      ungroup()

    n_participants <- length(unique(pid_flags$pid))

    pid_wide <- pid_flags %>%
      select(pid, flag_severity, pct) %>%
      pivot_wider(names_from = flag_severity, values_from = pct, values_fill = 0)
    for (col in c("Clean", "Minor issues (1 flag)", "Major issues (2+ flags)")) {
      if (!col %in% names(pid_wide)) pid_wide[[col]] <- 0
    }
    totals <- pid_flags %>% distinct(pid, total)
    pid_wide <- pid_wide %>%
      left_join(totals, by = "pid") %>%
      mutate(flagged_pct = 100 - Clean) %>%
      arrange(desc(flagged_pct))

    n_show <- min(20, nrow(pid_wide))
    worst_n <- pid_wide %>% slice_head(n = n_show)

    display_tbl <- data.frame(
      `Participant ID` = as.character(worst_n$pid),
      `Total Records`  = worst_n$total,
      `Clean %`        = sprintf("%.0f%%", worst_n$Clean),
      `Minor Flag %`   = sprintf("%.0f%%", worst_n$`Minor issues (1 flag)`),
      `Major Flag %`   = sprintf("%.0f%%", worst_n$`Major issues (2+ flags)`),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )

    # Light background tint on the higher-rate rows so a reader can scan
    # without reading every number -- reuses the same green/orange/red
    # identity as the Clean/Minor/Major legend below, just lightened. This
    # is a "worth a look first" ranking aid, not a judgment that the row
    # is bad data (see the non-destructive note above).
    row_fill <- ifelse(worst_n$flagged_pct >= 50, scales::alpha(sc_col("vermillion"), 0.15),
                 ifelse(worst_n$flagged_pct >= 20, scales::alpha(sc_col("orange"), 0.15), NA))
    core_bg <- matrix(rep(row_fill, ncol(display_tbl)), ncol = ncol(display_tbl))

    p26_tab <- tableGrob(display_tbl, rows = NULL,
                          theme = ttheme_minimal(
                            base_size = 12,
                            core = list(fg_params = list(hjust = 0.5, x = 0.5),
                                        bg_params = list(fill = core_bg)),
                            colhead = list(fg_params = list(hjust = 0.5, x = 0.5, fontface = "bold"))
                          ))

    overall_clean_pct <- clean_df %>%
      filter(!is.na(flag_severity)) %>%
      summarise(pct = mean(flag_severity == "Clean") * 100) %>%
      pull(pct)
    n_high_flag <- sum(pid_wide$flagged_pct >= 20)

    p26_title <- ggplot() + theme_void() +
      labs(title = "Figure F16: Participants Worth a Second Look (Highest Flagged-Record Rate)",
           subtitle = sprintf(
             paste0("Showing the %d of %d participants with the highest %% of their own records flagged ",
                    "(Minor + Major). Overall %.0f%% of all records are Clean; %d participant(s) are at or ",
                    "above 20%% flagged.\nA high rate marks records worth a manual look -- not data that is ",
                    "wrong. Self-report/measured discrepancies are preserved by design, not corrected ",
                    "(see Figure F22).\nMinor = 1 flag, Major = 2+ flags from {SE<%s%%, SOL>%sh, WASO>%sh}."),
             n_show, n_participants, overall_clean_pct, n_high_flag,
             cfg_get("classification.flag_severity.poor_efficiency_threshold_pct", 70, cfg = pipeline_config),
             cfg_get("classification.flag_severity.high_sol_threshold_hours", 1, cfg = pipeline_config),
             cfg_get("classification.flag_severity.high_waso_threshold_hours", 1.5, cfg = pipeline_config))) +
      theme(plot.title = element_text(hjust = 0.5, size = 15, face = "bold"),
            plot.subtitle = element_text(hjust = 0.5, size = 10, color = sc_col("grey_dark")))

    p_p26 <- (p26_title / p26_tab) + plot_layout(heights = c(0.14, 1))

    print(p_p26)
    save_png(p_p26, "F16", subdir = "pipeline_cleaning")
    cat("✓ Figure F16 completed (table form)\n\n")
  } else {
    cat("⚠ Missing flag_severity or pid — skipping Figure F16\n\n")
  }
  
  # --------------------------------------------------------------------------
  # Figure F29: SOL Perception Bias (主观 vs 客观)
  # 客观 SOL = time_sleep_corrected - time_bed_corrected
  # 主观 SOL = duration_totalmin_sol_estimate_am
  # --------------------------------------------------------------------------
  cat("Generating Figure F29 (SOL bias: subjective vs objective)...\n")
  
  # 客观 SOL（基于校正后的时间戳）
  obj_sol <- as.numeric(difftime(corrected_ema_data$time_sleep_corrected, 
                                 corrected_ema_data$time_bed_corrected, 
                                 units = "mins"))
  
  # 主观 SOL（用户填写的 HH:MM）
  subj_sol <- rep(NA_real_, nrow(corrected_ema_data))
  self_raw <- corrected_ema_data$duration_totalmin_sol_estimate_am
  valid_idx <- which(grepl("^\\d{1,2}:\\d{2}$", self_raw))
  if (length(valid_idx) > 0) {
    parts <- strsplit(self_raw[valid_idx], ":")
    hours <- as.numeric(sapply(parts, `[`, 1))
    minutes <- as.numeric(sapply(parts, `[`, 2))
    subj_sol[valid_idx] <- hours * 60 + minutes
  }
  
  valid_rows <- which(!is.na(obj_sol) & !is.na(subj_sol))
  
  if (length(valid_rows) > 0) {
    bias_sol <- abs(obj_sol[valid_rows] - subj_sol[valid_rows])
    bias_counts <- data.frame(bias = bias_sol) %>% group_by(bias) %>% summarise(count = n(), .groups = "drop")
    
    cat("  Objective SOL (time_sleep_corrected - time_bed_corrected), non-NA:", sum(!is.na(obj_sol)), "\n")
    cat("  Subjective SOL, parsed:", sum(!is.na(subj_sol)), "\n")
    cat("  Rows with both available:", length(valid_rows), "\n")
    cat("  Absolute bias: min =", min(bias_sol), "max =", max(bias_sol),
        "mean =", round(mean(bias_sol), 2), "\n")
    
    p20 <- ggplot(bias_counts, aes(x = bias, y = count)) +
      geom_col(na.rm = TRUE, fill = sc_col("blue"), alpha = 0.8, width = 1) +
      geom_vline(xintercept = c(15, 60), linetype = "dashed", color = c("orange", "red"), linewidth = 1) +
      annotate("text", x = c(15, 60), y = Inf, vjust = 2, hjust = -0.05,
               color = c("orange", "red"), size = 3.1,
               label = c("15 min: small mismatch (minor)",
                         "60 min: large mismatch (notable)")) +
      labs(caption = "bias = |computed - self-reported|  (minutes)") +
      labs(title = "Figure F29: SOL Perception Bias (Subjective vs Objective)",
      subtitle = paste0("Absolute difference: subjective SOL (self-reported) vs objective SOL (time_sleep - time_bed). N=", length(valid_rows), ".\n",
                        "This gap is preserved, not corrected -- perception/measurement mismatch is signal, not error. ",
                        "The >60min line flags cases worth a manual look for a possible input error, not a discrepancy to \"fix.\""),
           x = "Absolute difference (minutes)", y = "Count") +
      scale_x_continuous(limits = c(0, 200)) +
      theme_minimal(base_size = 12)
    
    print(p20)
  save_png(p20, "F29", subdir = "research_ready")
    cat("✓ Figure F29 completed\n\n")
  } else {
    cat("⚠ No valid SOL bias data.\n\n")
  }
  
  # --------------------------------------------------------------------------
  # Figure F30: WASO Perception Bias (with same thresholds as SOL)
  # 客观 WASO = time_getup_corrected - time_awake_corrected
  # 主观 WASO = duration_totalmin_waso_estimate_am
  # Thresholds: Minor = 15min, Red Line = 60min (same as SOL)
  # --------------------------------------------------------------------------
  cat("Generating Figure F30 (WASO bias: subjective vs objective)...\n")
  
  if (exists("corrected_ema_data")) {
    
    waso_cols_ok <- all(c("time_getup_corrected", "time_awake_corrected",
                          "duration_totalmin_waso_estimate_am") %in% names(corrected_ema_data))
    
    if (waso_cols_ok) {
      obj_waso <- as.numeric(difftime(corrected_ema_data$time_getup_corrected, 
                                      corrected_ema_data$time_awake_corrected, 
                                      units = "mins"))
      
      subj_waso <- rep(NA_real_, nrow(corrected_ema_data))
      waso_raw <- corrected_ema_data$duration_totalmin_waso_estimate_am
      valid_waso_idx <- which(grepl("^\\d{1,2}:\\d{2}$", waso_raw))
      if (length(valid_waso_idx) > 0) {
        parts <- strsplit(waso_raw[valid_waso_idx], ":")
        hours <- as.numeric(sapply(parts, `[`, 1))
        minutes <- as.numeric(sapply(parts, `[`, 2))
        subj_waso[valid_waso_idx] <- hours * 60 + minutes
      }
      
      valid_waso_rows <- which(!is.na(obj_waso) & !is.na(subj_waso))
      
      if (length(valid_waso_rows) > 0) {
        bias_waso <- abs(obj_waso[valid_waso_rows] - subj_waso[valid_waso_rows])
        waso_df <- data.frame(bias = bias_waso)
        
        p20b <- ggplot(waso_df, aes(x = bias)) +
          geom_histogram(na.rm = TRUE, binwidth = 5, fill = sc_col("orange"), alpha = 0.7, boundary = 0) +
          geom_vline(xintercept = c(15, 60), linetype = "dashed", color = c("orange", "red"), linewidth = 1) +
          annotate("text", x = c(15, 60), y = Inf, vjust = 2, hjust = -0.05,
                   color = c("orange", "red"), size = 3.1,
                   label = c("15 min: small mismatch (minor)",
                             "60 min: large mismatch (notable)")) +
          labs(caption = "bias = |computed - self-reported|  (minutes)") +
           labs(title = "Figure F30: Self-Reported Nighttime Wakefulness vs Post-Awakening Time in Bed",
            subtitle = paste0("Note: self-reported WASO (within sleep period) and post-awakening interval (getup - awake) are different time windows. ",
                              "The latter captures time spent in bed after final awakening, not wakefulness during sleep. N=", length(valid_waso_rows), ".\n",
                              "This gap is preserved, not corrected -- perception/measurement mismatch is signal, not error. ",
                              "The >60min line flags cases worth a manual look for a possible input error, not a discrepancy to \"fix.\""),
               x = "Absolute difference (minutes)", y = "Count") +
          scale_x_continuous(limits = c(0, 200)) +
          theme_minimal(base_size = 12)
        
        print(p20b)
  save_png(p20b, "F30", subdir = "research_ready")
        cat("✓ Figure F30 completed\n\n")
        
        cat("  Objective WASO non-NA:", sum(!is.na(obj_waso)), "\n")
        cat("  Subjective WASO parsed:", sum(!is.na(subj_waso)), "\n")
        cat("  Valid pairs:", length(valid_waso_rows), "\n\n")
        
      } else {
        cat("⚠ No valid WASO bias data.\n\n")
      }
    } else {
      cat("⚠ Missing WASO columns. Skipping Figure F30.\n\n")
    }
  } else {
    cat("⚠ corrected_ema_data not found. Skipping Figure F30.\n\n")
  }
  
  
  # --------------------------------------------------------------------------
  # Figure F31: Substance Use Data Availability
  # --------------------------------------------------------------------------
  cat("Generating Figure F31...\n")
  
  subst_cols <- list(
    Caffeine = "caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1",
    Alcohol = "alcoholtoday_PM_NumAlcoholicDrinks_1",
    Nicotine = "nicotine_amount_pm_doses",
    Cannabis = "cannabis_amount_pm_doses"
  )
  
  subst_summary <- data.frame()
  total_n <- nrow(corrected_ema_data)
  
  for (nm in names(subst_cols)) {
    col <- subst_cols[[nm]]
    if (col %in% names(corrected_ema_data)) {
      val <- corrected_ema_data[[col]]
      n_non_na <- sum(!is.na(val))
      vals <- val[!is.na(val)]
      rng <- if (length(vals) > 0) paste0(min(vals), " - ", max(vals)) else "NA"
      med <- if (length(vals) > 0) round(median(vals), 1) else NA
    } else {
      n_non_na <- 0
      rng <- "NA"
      med <- NA
    }
    n_missing <- total_n - n_non_na
    subst_summary <- rbind(subst_summary, data.frame(
      substance = nm,
      n_non_na = n_non_na,
      n_missing = n_missing,
      pct = round(n_non_na / total_n * 100, 1),
      range = rng,
      median = med,
      stringsAsFactors = FALSE
    ))
  }
  
  p21 <- ggplot(subst_summary, aes(x = reorder(substance, -n_non_na), y = pct, fill = substance)) +
    geom_col(na.rm = TRUE, alpha = 0.8, width = 0.7) +
    geom_text(aes(label = paste0(n_non_na, "/", total_n, " (", pct, "%)  range: ", range)),
              vjust = -0.3, size = 3.5) +
    labs(title = "Figure F31: Substance Use Data Availability",
         subtitle = paste("Non-NA entries and value range for each substance variable (total N =", total_n, ")"),
         x = "", y = "% of records with data") +
    scale_fill_sc() +
    scale_y_continuous(limits = c(0, max(10, subst_summary$pct + 5))) +
    theme_minimal(base_size = 12) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1),
          legend.position = "none")
  
  print(p21)
  save_png(p21, "F31", subdir = "research_ready")
  cat("✓ Figure F31 completed\n\n")
  
  # --------------------------------------------------------------------------
  # Figure F32: Substance Use Value Distribution (Detailed Statistics)
  # --------------------------------------------------------------------------
  cat("Generating Figure F32 (Substance Use Value Distribution)...\n")
  
  # Define substance columns and units
  subst_list <- list(
    Caffeine = list(
      col = "caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1",
      unit = "cups"
    ),
    Alcohol = list(
      col = "alcoholtoday_PM_NumAlcoholicDrinks_1", 
      unit = "standard drinks"
    ),
    Nicotine = list(
      col = "nicotine_amount_pm_doses",
      unit = "doses"
    ),
    Cannabis = list(
      col = "cannabis_amount_pm_doses",
      unit = "doses"
    )
  )
  
  # Prepare data for plotting
  plot_data <- data.frame()
  stats_table <- data.frame()
  
  # Non-NA/non-Inf numeric filter: exports may carry character or blank
  # values ("", "1.5", Inf) which seq/breaks and min/max/median then choke on.
  .finite_values <- function(x) {
    xv <- suppressWarnings(as.numeric(x))
    xv[is.finite(xv)]
  }

  for (subst in names(subst_list)) {
    info <- subst_list[[subst]]
    col_name <- info$col
    
    if (col_name %in% names(corrected_ema_data)) {
      values <- corrected_ema_data[[col_name]]
      non_na <- .finite_values(values)
      
      if (length(non_na) > 0) {
        # Add to plot data
        plot_data <- rbind(plot_data, data.frame(
          Substance = subst,
          Value = non_na,
          Unit = info$unit,
          stringsAsFactors = FALSE
        ))
        
        # Calculate statistics
        stats_table <- rbind(stats_table, data.frame(
          Substance = subst,
          N = length(non_na),
          Missing = sum(is.na(values)),
          Min = min(non_na),
          Max = max(non_na),
          Mean = round(mean(non_na), 2),
          Median = median(non_na),
          SD = round(sd(non_na), 2),
          Unit = info$unit,
          stringsAsFactors = FALSE
        ))
      } else {
        # No valid data
        stats_table <- rbind(stats_table, data.frame(
          Substance = subst,
          N = 0,
          Missing = nrow(corrected_ema_data),
          Min = NA,
          Max = NA,
          Mean = NA,
          Median = NA,
          SD = NA,
          Unit = info$unit,
          stringsAsFactors = FALSE
        ))
      }
    }
  }
  
  if (nrow(plot_data) > 0) {
    # Create boxplot with jitter
    p22 <- ggplot(plot_data, aes(x = Substance, y = Value, fill = Substance)) +
      geom_boxplot(alpha = 0.7, outlier.shape = NA) +
      geom_jitter(width = 0.2, alpha = 0.3, size = 0.8, color = "gray30") +
      labs(
        title = "Figure F32: Substance Use Value Distribution",
        subtitle = "Box = middle 50% of reports with the median line inside; each gray dot = one participant's report (jittered sideways to avoid overlap)",
        y = "Reported Value", 
        x = ""
      ) +
      scale_fill_sc() +
      theme_minimal(base_size = 12) +
      theme(legend.position = "none")
    
    print(p22)
  save_png(p22, "F32", subdir = "research_ready")
    cat("✓ Figure F32 completed\n\n")
    
    # Print statistics table to console
    cat("--- Substance Use Statistics (Figure F32 data) ---\n")
    print(stats_table)
    cat("\n")
    
  } else {
    cat("⚠ No substance use data available for Figure F32\n\n")
  }
}

# ============================================================================
# FIGURES F33-F34: SUBSTANCE CONSUMPTION DISTRIBUTIONS
# ============================================================================
# DATA SOURCE: corrected_ema_data
# WHAT THEY SHOW: Distribution of caffeine and alcohol self-report values
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTEP 9: GENERATING FIGURES F33-F34 (Substance Consumption Distributions)\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n\n")

# --------------------------------------------------------------------------
# Figure F33: Caffeine Consumption Distribution
# --------------------------------------------------------------------------
# Non-NA/non-Inf numeric filter (defined defensively here: the Figure F32
# block that usually carries it may be skipped entirely).
.finite_values <- function(x) {
  xv <- suppressWarnings(as.numeric(x))
  xv[is.finite(xv)]
}
# Axis labels for substance amounts: the x axis is categorical (one bar per
# distinct reported value, in numeric order) so every fractional answer stays
# visible; common fractions print as plain-text fractions (1/2, 1 1/2, ...).
.frac_label <- function(v) {
  x <- suppressWarnings(as.numeric(as.character(v)))
  out <- as.character(v)
  out[!is.na(x) & abs(x - 0.5)  < 1e-9] <- "1/2"
  out[!is.na(x) & abs(x - 1.5)  < 1e-9] <- "1 1/2"
  out[!is.na(x) & abs(x - 1.25) < 1e-9] <- "1 1/4"
  out[!is.na(x) & abs(x - 0.25) < 1e-9] <- "1/4"
  out
}
cat("Generating Figure F33 (Caffeine consumption)...\n")

caf_col <- "caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1"
if (exists("corrected_ema_data") && caf_col %in% names(corrected_ema_data)) {
  caf_vals <- corrected_ema_data[[caf_col]]
  caf_non_na <- .finite_values(caf_vals)

  if (length(caf_non_na) > 0) {
    caf_df <- data.frame(caffeine_cups = caf_non_na)

    caf_summary <- caf_df %>%
      group_by(caffeine_cups) %>%
      summarise(n = n(), .groups = "drop") %>%
      mutate(pct = n / sum(n) * 100)

    p23 <- ggplot(caf_summary, aes(x = factor(caffeine_cups), y = n)) +
      scale_x_discrete(labels = .frac_label) +
      geom_col(na.rm = TRUE, alpha = 0.85, width = 0.7, fill = sc_col("blue")) +
      geom_text(aes(label = paste0(n, " (", round(pct, 1), "%)")),
                vjust = -0.3, size = 3) +
      labs(title = "Figure F33: Caffeine Consumption Distribution",
           subtitle = sprintf("Based on %d non-NA records | Median: %s cups | Range: %s - %s | Fractional answers (e.g. half a cup) are kept as reported",
                              length(caf_non_na), format(median(caf_non_na)), format(min(caf_non_na)), format(max(caf_non_na))),
           x = "Caffeine (cups/day)", y = "Number of records") +
      theme_minimal(base_size = 12)

    print(p23)
  save_png(p23, "F33", subdir = "research_ready")
    cat(sprintf("✓ Figure F33 completed (%d non-NA records)\n\n", length(caf_non_na)))
  }
}

# --------------------------------------------------------------------------
# Figure F34: Alcohol Consumption Distribution
# --------------------------------------------------------------------------
cat("Generating Figure F34 (Alcohol consumption)...\n")

alc_col <- "alcoholtoday_PM_NumAlcoholicDrinks_1"
if (exists("corrected_ema_data") && alc_col %in% names(corrected_ema_data)) {
  alc_vals <- corrected_ema_data[[alc_col]]
  alc_non_na <- .finite_values(alc_vals)

  if (length(alc_non_na) > 0) {
    alc_df <- data.frame(alcohol_drinks = alc_non_na)

    alc_summary <- alc_df %>%
      group_by(alcohol_drinks) %>%
      summarise(n = n(), .groups = "drop") %>%
      mutate(pct = n / sum(n) * 100)

    p24 <- ggplot(alc_summary, aes(x = factor(alcohol_drinks), y = n)) +
      scale_x_discrete(labels = .frac_label) +
      geom_col(na.rm = TRUE, alpha = 0.85, width = 0.7, fill = sc_col("orange")) +
      geom_text(aes(label = paste0(n, " (", round(pct, 1), "%)")),
                vjust = -0.3, size = 3) +
      labs(title = "Figure F34: Alcohol Consumption Distribution",
           subtitle = sprintf("Based on %d non-NA records | Median: %s drinks | Range: %s - %s | Fractional answers are kept as reported",
                              length(alc_non_na), format(median(alc_non_na)), format(min(alc_non_na)), format(max(alc_non_na))),
           x = "Alcohol (drinks/day)", y = "Number of records") +
      theme_minimal(base_size = 12)

    print(p24)
  save_png(p24, "F34", subdir = "research_ready")
    cat(sprintf("✓ Figure F34 completed (%d non-NA records)\n\n", length(alc_non_na)))
  }
}

# --------------------------------------------------------------------------
# Figure F35: Sleep Regularity — Weekday vs Weekend
# --------------------------------------------------------------------------
cat("Generating F35 (Sleep Regularity: Weekday vs Weekend)...\n")

if (all(c("time_bed_corrected", "time_getup_corrected") %in% names(corrected_ema_data))) {
  cat("  R25: columns found, processing...\n")
  cat("  R25: time_bed_corrected class:", class(corrected_ema_data$time_bed_corrected)[1], "\n")
  
  n_bed <- sum(!is.na(corrected_ema_data$time_bed_corrected))
  n_getup <- sum(!is.na(corrected_ema_data$time_getup_corrected))
  cat("  R25: non-NA time_bed:", n_bed, " time_getup:", n_getup, "\n")
  
  if (n_bed > 0 && n_getup > 0) {
    is_posix <- inherits(corrected_ema_data$time_bed_corrected, "POSIXct")
    cat("  R25: is POSIXct:", is_posix, "\n")
    
    if (is_posix) {
      sr <- corrected_ema_data %>%
        filter(!is.na(time_bed_corrected), !is.na(time_getup_corrected)) %>%
        mutate(
          wd = lubridate::wday(time_bed_corrected, week_start = 1),
          day_type = ifelse(wd >= 6, "Weekend", "Weekday"),
          bed_hour = as.numeric(format(time_bed_corrected, "%H")) + 
            as.numeric(format(time_bed_corrected, "%M")) / 60,
          getup_hour = as.numeric(format(time_getup_corrected, "%H")) + 
            as.numeric(format(time_getup_corrected, "%M")) / 60
        )
    } else {
      sr <- corrected_ema_data %>%
        filter(!is.na(time_bed_corrected), !is.na(time_getup_corrected)) %>%
        mutate(
          wd = lubridate::wday(time_bed_corrected, week_start = 1),
          day_type = ifelse(wd >= 6, "Weekend", "Weekday"),
          bed_hour = lubridate::hour(time_bed_corrected) + lubridate::minute(time_bed_corrected) / 60,
          getup_hour = lubridate::hour(time_getup_corrected) + lubridate::minute(time_getup_corrected) / 60
        )
    }
    sr$bed_hour <- ifelse(sr$bed_hour < 12, sr$bed_hour + 24, sr$bed_hour)

    sr_long <- sr %>%
      select(pid, day_type, bed_hour, getup_hour) %>%
      tidyr::pivot_longer(cols = c("bed_hour", "getup_hour"), names_to = "event", values_to = "hour") %>%
      mutate(event = ifelse(event == "bed_hour", "Bedtime", "Get-up Time"))

    p_r25 <- ggplot(sr_long, aes(x = day_type, y = hour, fill = day_type)) +
      geom_violin(alpha = 0.4, trim = FALSE) +
      geom_boxplot(width = 0.2, outlier.alpha = 0.3, outlier.size = 0.5) +
      stat_summary(fun = median, geom = "point", size = 2, color = "black") +
      facet_wrap(~event, scales = "free_y") +
      scale_fill_manual(values = c("Weekday" = sc_col("blue"), "Weekend" = sc_col("orange"))) +
      labs(title = "Figure F35: Sleep Regularity - Weekday vs Weekend",
           subtitle = paste0("Violin + boxplot of bedtime and get-up time by day type (weekend = Sat/Sun); N = ", nrow(sr), " records.\n",
                             "Bedtime = time_bed_corrected, get-up = time_getup_corrected. Bedtime hours above 24 are after midnight (26 = 02:00)."),
           x = "", y = "Clock Hour") +
      theme_minimal(base_size = 11) +
      theme(legend.position = "bottom",
            strip.text = element_text(face = "bold", size = 13))
    print(p_r25)
    save_png(p_r25, "F35", subdir = "research_ready")
    cat("✓ Figure F35 completed\n\n")
  } else {
    cat("  R25: no non-NA records found — skipping\n\n")
  }
} else {
  cat("⚠ Missing required columns (time_bed_corrected, time_getup_corrected) — skipping Figure F35\n\n")
}

# --------------------------------------------------------------------------
# Figure F36: Sleep Composition — TIB = TST + SOL + WASO
# --------------------------------------------------------------------------
cat("Generating F36 (Sleep Composition)...\n")

if (all(c("self_diffcalc_totalsleeptime_minutes", "self_diffcalc_sol_minutes",
          "duration_totalmin_waso_estimate_am_mincalc_used") %in% names(corrected_ema_data))) {
  sc <- corrected_ema_data %>%
    filter(
      !is.na(self_diffcalc_totalsleeptime_minutes),
      !is.na(self_diffcalc_sol_minutes),
      !is.na(duration_totalmin_waso_estimate_am_mincalc_used),
      self_diffcalc_totalsleeptime_minutes > 0
    ) %>%
    mutate(
      total = self_diffcalc_totalsleeptime_minutes + self_diffcalc_sol_minutes + duration_totalmin_waso_estimate_am_mincalc_used,
      sol_pct = self_diffcalc_sol_minutes / total * 100,
      waso_pct = duration_totalmin_waso_estimate_am_mincalc_used / total * 100,
      tst_pct = self_diffcalc_totalsleeptime_minutes / total * 100
    )

  avg_comp <- data.frame(
    component = c("Total Sleep Time (TST)", "Sleep Onset Latency (SOL)", "Wake After Sleep Onset (WASO)"),
    pct = c(mean(sc$tst_pct, na.rm = TRUE), mean(sc$sol_pct, na.rm = TRUE), mean(sc$waso_pct, na.rm = TRUE)),
    stringsAsFactors = FALSE
  )

  # Pie -> single stacked bar: the 5.6% / 3.0% slices' labels collided in the pie.
  avg_comp$component <- factor(avg_comp$component, levels = avg_comp$component)
  p_r26 <- ggplot(avg_comp, aes(x = pct, y = "TIB", fill = component)) +
    geom_col(na.rm = TRUE, width = 0.35, alpha = 0.85, position = position_stack(reverse = TRUE)) +
    geom_text(aes(label = sprintf("%.1f%%", pct)), position = position_stack(vjust = 0.5, reverse = TRUE),
              size = 4.5, color = "white", fontface = "bold") +
    scale_x_continuous(limits = c(0, 100), expand = c(0, 0)) +
    scale_fill_manual(name = NULL, values = c("Total Sleep Time (TST)" = sc_col("green"),
                                 "Sleep Onset Latency (SOL)" = sc_col("orange"),
                                 "Wake After Sleep Onset (WASO)" = sc_col("vermillion"))) +
    labs(title = "Figure F36: Sleep Composition - TIB Breakdown",
         subtitle = paste0("Average proportion of Time in Bed (TIB) spent in each stage (N=", nrow(sc),
                           " valid records after pipeline correction). TIB = TST (Total Sleep Time, asleep) + SOL (Sleep Onset Latency, falling asleep) + WASO (Wake After Sleep Onset, awake in the night)."),
         x = "", y = "") +
    theme_void(base_size = 12) +
    theme(legend.position = "bottom", plot.margin = margin(10, 30, 10, 30))
  print(p_r26)
  save_png(p_r26, "F36", subdir = "research_ready")
  cat("✓ Figure F36 completed\n\n")
} else {
  cat("⚠ Missing required columns — skipping Figure F36\n\n")
}

# --------------------------------------------------------------------------
# Figure F37: Sleep Metrics Correlation Matrix
# --------------------------------------------------------------------------
cat("Generating F37 (Sleep Metrics Correlation Matrix)...\n")

if (requireNamespace("corrplot", quietly = TRUE) &&
    all(c("self_diffcalc_totalsleeptime_minutes", "self_diffcalc_sol_minutes",
          "duration_totalmin_waso_estimate_am_mincalc_used", "self_diffcalc_sleepefficiency_percent",
          "self_diffcalc_timeinbed_minutes") %in% names(corrected_ema_data))) {

  cor_data <- corrected_ema_data %>%
    select(
      TST = self_diffcalc_totalsleeptime_minutes,
      SOL = self_diffcalc_sol_minutes,
      WASO = duration_totalmin_waso_estimate_am_mincalc_used,
      SE = self_diffcalc_sleepefficiency_percent,
      TIB = self_diffcalc_timeinbed_minutes
    ) %>%
    na.omit()

  if (nrow(cor_data) > 50) {
    M <- cor(cor_data, use = "pairwise.complete.obs")

    png(file.path(output_dir, "research_ready", "F37.png"),
        width = 8, height = 7, units = "in", res = 150)
    par(oma = c(0, 0, 4.5, 0))  # outer top margin holds the title/subtitle clear of the rotated labels
    corrplot::corrplot(M, method = "color", type = "upper",
                       tl.col = "black", tl.cex = 0.8,
                       addCoef.col = "black", number.cex = 0.7,
                       col = colorRampPalette(c(sc_col("vermillion"), "white", sc_col("blue")))(200),
                       title = "", mar = c(2, 2, 1, 2))
    mtext("Figure F37: Sleep Metrics Correlation Matrix", side = 3, outer = TRUE, line = 2.4, cex = 1.3, font = 2)
    mtext(side = 3, outer = TRUE, line = 0.9, cex = 0.8,
          sprintf("Pairwise Pearson correlations (N=%d valid records after pipeline correction). Vermillion = negative, Blue = positive.", nrow(cor_data)))
    dev.off()
    # No flat top-level copy: subfolders are the single location for figures
    # (see save_png above).
    cat("✓ Figure F37 completed\n\n")
  } else {
    cat("⚠ Too few records for correlation matrix — skipping Figure F37\n\n")
  }
} else {
  cat("⚠ corrplot package or required columns missing — skipping Figure F37\n\n")
}

# --------------------------------------------------------------------------
# Figure F17: Nights whose self-reported times are out of order
# --------------------------------------------------------------------------
cat("Generating F17 (Out-of-order nights, by mechanism)...\n")

if (exists("corrected_ema_data") && nrow(corrected_ema_data) > 0) {
  rev_tab <- try(classify_reversals(corrected_ema_data), silent = TRUE)
  if (!inherits(rev_tab, "try-error") && nrow(rev_tab) > 0) {
    sumr <- attr(rev_tab, "summary")
    n_all <- sumr$counts[["all"]]
    n_broken <- n_all - sumr$counts[["reported"]]
    # One fixed row per mechanism, empty rows included; anything outside the
    # catalogue is pooled in "Other forms".
    f33_rows <- data.frame(
      detail = c("swap:bed-sleep", "swap:awake-getup",
                 "pm12h:sleep-12h", "pm12h:sleep+12h", "pm12h:getup+12h",
                 "pm12h:awake+12h", "pm12h:bed-12h", "pm12h_x2:whole_night",
                 "D2_awake_before_bed:awake", "D3_near_tie:clock",
                 "D1_value_broken:getup", "E_unexplained:value"),
      label = c("Bed and sleep-onset times swapped", "Wake and rise times swapped",
                "Sleep-onset time 12 h early", "Sleep-onset time 12 h late",
                "Rise time 12 h late", "Wake time 12 h late",
                "Bed time 12 h early", "Whole night shifted 12 h",
                "Wake time before bed time", "Gaps within rounding",
                "Impossible rise value (reported apart)", "No simple explanation"),
      group = c(rep("Two times exchanged", 2), rep("One time 12 h away", 5),
                "Two times moved together", rep("Visibly wrong", 3), "Unexplained"),
      stringsAsFactors = FALSE)
    f33_rows$n <- as.integer(table(factor(rev_tab$detail, levels = f33_rows$detail)))
    if (sum(f33_rows$n) < nrow(rev_tab)) {
      f33_rows <- rbind(f33_rows, data.frame(
        detail = "other", label = "Other forms", group = "Unexplained",
        n = nrow(rev_tab) - sum(f33_rows$n), stringsAsFactors = FALSE))
    }
    pal <- c("Two times exchanged" = sc_col("blue"), "One time 12 h away" = sc_col("orange"),
             "Two times moved together" = sc_col("green"), "Visibly wrong" = sc_col("vermillion"),
             "Unexplained" = sc_col("grey"))
    k <- nrow(f33_rows)
    ys <- rev(seq_len(k))
    xmax <- max(f33_rows$n, 1)
    sub_txt <- sprintf("N = %d of %d complete nights (%.1f%%)",
                       n_all, sumr$n_complete, sumr$rates[["all"]])
    if (n_broken > 0) {
      sub_txt <- paste0(sub_txt, sprintf("; %d of them an impossible get-up value, reported separately", n_broken))
    }
    png(file.path(output_dir, "pipeline_cleaning", "F17.png"),
        width = 10, height = 6, units = "in", res = 150)
    par(mar = c(1, 0.5, 7, 0.5))
    plot(NA, xlim = c(-1.9, 1.3), ylim = c(0.4, k + 1.2), axes = FALSE, xlab = "", ylab = "")
    text(-1.02, k + 0.95, "Form of the reversal", adj = 1, font = 2, cex = 0.85)
    text(-0.5, k + 0.95, "Nights", font = 2, cex = 0.85)
    text(0.08, k + 0.95, "Share of all", adj = 0, font = 2, cex = 0.85)
    for (i in seq_len(k)) {
      y <- ys[i]
      rect(-1.0, y - 0.32, 0, y + 0.32, col = "grey92", border = NA)
      if (f33_rows$n[i] > 0) {
        rect(-1.0, y - 0.32, -1.0 + f33_rows$n[i] / xmax, y + 0.32,
             col = pal[[f33_rows$group[i]]], border = NA)
      }
      text(-1.02, y, f33_rows$label[i], adj = 1, cex = 0.8)
      text(-1.0 + f33_rows$n[i] / xmax + 0.02, y, f33_rows$n[i], adj = 0, cex = 0.8)
      text(0.08, y, sprintf("%.1f%%", 100 * f33_rows$n[i] / n_all), adj = 0, cex = 0.8, col = "grey30")
    }
    legend("bottomright", legend = names(pal), fill = pal, border = NA, bty = "n", cex = 0.75)
    title(main = "Figure F17: Nights with out-of-order times, by mechanism", cex.main = 1.1, line = 5.2)
    mtext("WHAT THIS ANSWERS: when bedtime <= sleep onset <= awakening <= get-up fails, which kind of slip is it, and what can the rules do about it?", side = 3, line = 3.7, cex = 0.7)
    mtext("Each bar = nights of one mechanism (two fields exchanged, one field 12 h out, a whole night moved, ...). Colour = family of mechanism.", side = 3, line = 2.7, cex = 0.7)
    mtext(sub_txt, side = 3, line = 1.4, cex = 0.72)
    dev.off()
    counts <- f33_rows$n[f33_rows$n > 0]
    cat(sprintf("  %d reversed nights across %d mechanisms\n", nrow(rev_tab), length(counts)))
    cat("\u2713 Figure F17 completed\n\n")
  } else if (!inherits(rev_tab, "try-error")) {
    cat("\u26a0 no night has out-of-order times \u2014 skipping Figure F17\n\n")
    .mark_skip("pipeline_cleaning/F17.png",
               "No night has its four times out of order (nothing to classify).")
  } else {
    cat("\u26a0 classify_reversals() failed \u2014 skipping Figure F17\n\n")
    .mark_skip("pipeline_cleaning/F17.png",
               "classify_reversals() failed; its pre-correction time columns may be missing.")
  }
} else {
  cat("\u26a0 corrected_ema_data missing \u2014 skipping Figure F17\n\n")
  .mark_skip("pipeline_cleaning/F17.png", "corrected_ema_data is missing or empty.")
}

# --------------------------------------------------------------------------
# F18-F19: SOL / WASO entries the clock-time rule looked at (Step 6.5)
# --------------------------------------------------------------------------
cat("Generating FIGURES F18-F19 (clock-time rule for SOL / WASO text)...\n")

.f34_log_file <- file.path(cfg_get("output.report.dir", "output", cfg = pipeline_config), "duration_clock_rule_log.csv")
.f34_log <- if (file.exists(.f34_log_file)) try(utils::read.csv(.f34_log_file, stringsAsFactors = FALSE), silent = TRUE) else NULL

if (is.data.frame(.f34_log) && nrow(.f34_log) > 0) {
  # F18: what the rule did, one bar per outcome, coloured by field
  f34_lab <- c("minutes typed in the hours slot"  = "Kept as minutes\n(e.g. typed 5:00, meant 5 minutes)",
               "SOL typed sleep onset"            = "SOL recomputed from the clock time\n(typed time close to own sleep onset)",
               "SOL typed bedtime"                = "Set to missing: typed the bedtime",
               "WASO probable clock time"         = "Set to missing: WASO looks like a clock time",
               "SOL clock-like, left for review"  = "Left for review\n(clock-like, rule does not decide)",
               "SOL clock-like, own times unavailable" = "Left for review\n(own bed / sleep times missing)")
  lg <- .f34_log
  lg$label <- unname(ifelse(lg$class %in% names(f34_lab), f34_lab[lg$class], lg$class))
  lg$field <- factor(lg$field, levels = c("SOL", "WASO"))
  f34_tab <- table(lg$label, lg$field)
  f34_tab <- f34_tab[order(rowSums(f34_tab)), , drop = FALSE]
  png(file.path(output_dir, "pipeline_cleaning", "F18.png"), width = 10, height = 6, units = "in", res = 150)
  par(mar = c(4.5, 15, 7, 2))
  b <- barplot(t(f34_tab), horiz = TRUE, las = 1, border = "white", cex.names = 0.8,
               col = c(SOL = sc_col("blue"), WASO = sc_col("vermillion"))[colnames(f34_tab)],
               xlim = c(0, max(rowSums(f34_tab)) * 1.15), xlab = "entries",
               legend.text = colnames(f34_tab), args.legend = list(x = "bottomright", bty = "n", title = "Field"))
  text(rowSums(f34_tab), b, labels = rowSums(f34_tab), pos = 4, cex = 0.9, font = 2)
  title(main = "Figure F18: SOL / WASO entries read as a clock time or a mistyped duration", cex.main = 1.0, line = 5.2)
  mtext("WHAT THIS ANSWERS: of the SOL / WASO entries the interval parser had to reinterpret, what did the Step 6.5 rule do with each?", side = 3, line = 3.7, cex = 0.7)
  mtext("Each bar = entries with one outcome (kept as minutes, recomputed, set to missing, left for a person). Colour = SOL or WASO.", side = 3, line = 2.7, cex = 0.7)
  mtext(sprintf("N = %d reinterpreted entries (Step 6.5 log)", nrow(lg)), side = 3, line = 1.4, cex = 0.72)
  dev.off()
  cat("✓ Figure F18 completed\n")

  # F19: SOL entries typed like a clock time, as a distance from the person's own bed and sleep-onset times
  ok <- exists("corrected_ema_data") && all(c("pid", "day_num", "row_id", "time_bed_corrected", "time_sleep_corrected") %in% names(corrected_ema_data))
  sol <- lg[lg$field == "SOL" & lg$class != "minutes typed in the hours slot", , drop = FALSE]
  if (ok && nrow(sol) > 0) {
    ce <- corrected_ema_data
    ix <- match(paste(sol$pid, sol$day_num, sol$row_id), paste(ce$pid, ce$day_num, ce$row_id))
    tod <- function(t) as.numeric(format(t, "%H")) * 60 + as.numeric(format(t, "%M"))
    fold <- function(m) ((m + 360) %% 720) - 360
    p <- strsplit(sol$raw_text, ":")
    typed <- sapply(p, function(v) (as.numeric(v[1]) %% 12) * 60 + as.numeric(v[2]))
    sol$from_bed   <- fold(typed - tod(ce$time_bed_corrected[ix]))
    sol$from_onset <- fold(typed - tod(ce$time_sleep_corrected[ix]))
    sol <- sol[is.finite(sol$from_bed) & is.finite(sol$from_onset), , drop = FALSE]
  }
  if (ok && nrow(sol) > 0) {
    col <- ifelse(sol$action == "recomputed", sc_col("green"), ifelse(sol$action == "set to missing", sc_col("vermillion"), sc_col("grey")))
    tol <- as.numeric(cfg_get("duration_clock_rule.tolerance_min", 5, cfg = pipeline_config))
    win <- as.numeric(cfg_get("duration_clock_rule.window_min", 60, cfg = pipeline_config))
    rng <- function(v, lo, hi) c(min(lo, floor(min(v) / 30) * 30), max(hi, ceiling(max(v) / 30) * 30))
    png(file.path(output_dir, "pipeline_cleaning", "F19.png"), width = 8, height = 7, units = "in", res = 150)
    par(mar = c(4.5, 4.5, 7, 1))
    plot(sol$from_bed, sol$from_onset, pch = 16, cex = 1.3, col = adjustcolor(col, 0.7),
         xlim = rng(sol$from_bed, -60, win + 60), ylim = rng(sol$from_onset, -60, 60),
         xlab = "typed time minus own bedtime (min, 12-hour dial)",
         ylab = "typed time minus own sleep onset (min, 12-hour dial)")
    abline(h = 0, v = 0, col = "grey85")
    rect(0, -tol, win, tol, border = sc_col("green"), lty = 2)
    text(win / 2, tol + 4, "recompute zone", cex = 0.7, col = sc_col("green"))
    legend("topright", bty = "n", cex = 0.8, pch = 16, col = c(sc_col("green"), sc_col("vermillion"), sc_col("grey")),
           legend = c("recomputed", "set to missing", "left for review"))
    title(main = "Figure F19: SOL entries typed like a clock time, against the person's own times", cex.main = 1.0, line = 5.2)
    mtext("WHAT THIS ANSWERS: when someone typed a clock time in the SOL field, was it their sleep onset or their bedtime?", side = 3, line = 3.7, cex = 0.7)
    mtext("Each dot = one entry: typed time minus own bedtime (x) and minus own sleep onset (y), on a 12-hour dial. Near y = 0: sleep onset.", side = 3, line = 2.7, cex = 0.7)
    mtext(sprintf("N = %d entries; the dashed box is the rule's tolerance (%g min) and window (%g min)", nrow(sol), tol, win),
          side = 3, line = 1.4, cex = 0.72)
    dev.off()
    cat("✓ Figure F19 completed\n\n")
  } else {
    cat("⚠ no SOL entry typed like a clock time, or own times missing — skipping Figure F19\n\n")
    .mark_skip("pipeline_cleaning/F19.png", "No SOL entry was read as a clock time, or the person's bed / sleep times are missing.")
  }
} else {
  cat("⚠ no reinterpreted SOL / WASO entries — skipping F18-F19\n\n")
  .mark_skip("pipeline_cleaning/F18.png", "The clock-time rule saw no reinterpreted SOL / WASO entry.")
  .mark_skip("pipeline_cleaning/F19.png", "The clock-time rule saw no reinterpreted SOL / WASO entry.")
}


# --------------------------------------------------------------------------
# Figure F20: What the rules do with each form of a reversed night (synthetic test)
# --------------------------------------------------------------------------
if (cfg_get("visualization.detection_outcomes.enabled", TRUE, cfg = pipeline_config)) {
  cat("Generating F20 (reversal forms: share put back to the true value)...\n")
  rv_rel <- "validation/synthetic/results/reversal_injection_outcomes.csv"
  rv_candidates <- c(system.file("extdata", "reversal_injection_outcomes.csv", package = "sleepcleanr"), rv_rel)
  rv_candidates <- rv_candidates[nzchar(rv_candidates)]
  rv_found <- rv_candidates[file.exists(rv_candidates)]
  if (length(rv_found) > 0) {
    rv <- read.csv(rv_found[[1]], stringsAsFactors = FALSE)
    rv_lab <- c(swap_awake_getup = "Wake and rise times swapped",
                swap_bed_sleep = "Bed and sleep-onset times swapped",
                shift_sleep_12h = "Sleep-onset time 12 h out",
                shift_getup_12h = "Rise time 12 h out",
                shift_bed_12h = "Bed time 12 h out",
                shift_night_12h = "Whole night shifted 12 h",
                awake_before_bed = "Wake time before bed time",
                shift_awake_12h = "Wake time 12 h out")
    rv <- rv[rv$form %in% names(rv_lab), , drop = FALSE]
    rv <- rv[order(-rv$flagged_or_corrected_pct, -rv$n_injected), , drop = FALSE]
    k <- nrow(rv)
    ys <- rev(seq_len(k))
    png(file.path(output_dir, "pipeline_cleaning", "F20.png"),
        width = 11, height = 5.6, units = "in", res = 150)
    par(mar = c(1, 0.5, 6.5, 0.5))
    plot(NA, xlim = c(-2.1, 1.75), ylim = c(0.4, k + 1.2), axes = FALSE, xlab = "", ylab = "")
    text(-1.02, k + 0.95, "Form of the reversal", adj = 1, font = 2, cex = 0.8)
    text(-0.5, k + 0.95, "Put back to the true value", font = 2, cex = 0.8)
    text(0.08, k + 0.95, "Rate (95% CI)", adj = 0, font = 2, cex = 0.8)
    text(1.5, k + 0.95, "Changed, but\nnot to the truth", adj = 0, font = 2, cex = 0.8)
    for (i in seq_len(k)) {
      y <- ys[i]; p <- rv$flagged_or_corrected_pct[i]
      rect(-1.0, y - 0.32, 0, y + 0.32, col = sc_col("grey_light"), border = NA)
      rect(-1.0, y - 0.32, -1.0 + p / 100, y + 0.32,
           col = if (p >= 99) sc_col("blue") else sc_col("vermillion"), border = NA)
      segments(-1.0 + rv$ci_low[i] / 100, y, -1.0 + rv$ci_high[i] / 100, y, lwd = 1.5)
      text(-1.02, y, sprintf("%s (n = %d)", rv_lab[[rv$form[i]]], rv$n_injected[i]), adj = 1, cex = 0.78)
      text(0.08, y, sprintf("%.1f%%  (%.1f to %.1f)", p, rv$ci_low[i], rv$ci_high[i]), adj = 0, cex = 0.78)
      w <- rv$wrong_repairs[i]
      text(1.5, y, if (w > 0) sprintf("%d of %d", w, rv$n_injected[i]) else "0", adj = 0, cex = 0.78,
           col = if (w > 0) sc_col("vermillion") else sc_col("grey_dark"), font = if (w > 0) 2 else 1)
    }
    title(main = "Figure F20: Out-of-order nights in a synthetic test, by form", cex.main = 1.1, line = 4.6)
    mtext("WHAT THIS ANSWERS: for each kind of reversed night, how often do the rules put the time back to the true value, and how often do they change it to something else?",
          side = 3, line = 3.1, cex = 0.66)
    mtext(sprintf("Each form injected into clean synthetic diaries in the proportions seen in one real study (%s injected rows). Clean rows altered: %d of %s. Wilson 95%% CI.",
                  format(sum(rv$n_injected), big.mark = ","), rv$n_clean_altered[1],
                  format(rv$n_clean[1], big.mark = ",")), side = 3, line = 1.9, cex = 0.66)
    mtext(sprintf("Overall %.1f%% put back; %d rows changed to a wrong value. Forms are sorted from best to worst handled.",
                  100 * sum(rv$n_injected * rv$flagged_or_corrected_pct / 100) / sum(rv$n_injected),
                  sum(rv$wrong_repairs)), side = 3, line = 0.8, cex = 0.66)
    dev.off()
    cat("✓ Figure F20 completed\n\n")
  } else {
    cat(sprintf("⚠ Cannot generate Figure F20: reversal_injection_outcomes.csv not found (looked in %s)\n\n",
                paste(rv_candidates, collapse = ", ")))
    .mark_skip("pipeline_cleaning/F20.png",
               sprintf("reversal_injection_outcomes.csv not found (looked in %s).", paste(rv_candidates, collapse = ", ")))
  }
} else {
  cat("⊘ Figure F20 skipped (visualization.detection_outcomes.enabled = false)\n\n")
}

# --------------------------------------------------------------------------
# Figure F21: Out-of-order nights in this study, before and after the corrections
#   A  every out-of-order night, by mechanism family, and who put it right
#      (the algorithm, or a person reviewing it)
#   B  the share of nights that were out of order, on each study day
# --------------------------------------------------------------------------
cat("Generating F21 (out-of-order nights: before and after correction)...\n")
.f37_cols <- c("time_bed_corrected", "time_sleep_corrected", "time_awake_corrected", "time_getup_corrected")
if (exists("corrected_ema_data") && nrow(corrected_ema_data) > 0 && all(.f37_cols %in% names(corrected_ema_data))) {
  rev37 <- try(classify_reversals(corrected_ema_data), silent = TRUE)
  if (!inherits(rev37, "try-error") && nrow(rev37) > 0) {
    cd37 <- corrected_ema_data[match(rev37$row_id, corrected_ema_data$row_id), ]
    hrs <- function(a, b) as.numeric(difftime(a, b, units = "hours"))
    sol <- hrs(cd37$time_sleep_corrected, cd37$time_bed_corrected) * 60
    tib <- hrs(cd37$time_getup_corrected, cd37$time_bed_corrected) * 60
    tst <- hrs(cd37$time_awake_corrected, cd37$time_sleep_corrected) * 60
    have <- !is.na(sol) & !is.na(tib) & !is.na(tst) & !is.na(cd37$time_awake_corrected) & !is.na(cd37$time_getup_corrected)
    in_order <- have & sol >= 0 & tst >= 0 & hrs(cd37$time_getup_corrected, cd37$time_awake_corrected) >= 0
    plaus <- in_order & sol <= 300 & tib >= 120 & tib <= 960 & tst >= 30 & tst <= 720
    # Who put the night right: a rule ran on it (correction_type is set), or only a person
    # changed it (manually_corrected). A night both touched counts as the algorithm's.
    has_who <- all(c("correction_type", "manually_corrected") %in% names(cd37))
    by_rule <- if (has_who) !is.na(cd37$correction_type) & nzchar(cd37$correction_type) else rep(FALSE, nrow(cd37))
    after <- ifelse(!have, "No corrected value",
             ifelse(plaus & has_who & by_rule, "Put right by the algorithm",
             ifelse(plaus & has_who, "Put right after human review",
             ifelse(plaus, "In order and plausible",
             ifelse(in_order, "In order but implausible", "Still out of order")))))
    fam <- ifelse(grepl("^swap", rev37$class), "Two times exchanged",
           ifelse(rev37$class == "pm12h", "One time 12 h away",
           ifelse(rev37$class == "pm12h_x2", "Two times moved together",
           ifelse(grepl("^(D|E)", rev37$class), "Visibly wrong or unexplained", "Ambiguous"))))
    lv_after <- c("Put right by the algorithm", "Put right after human review", "In order and plausible",
                  "In order but implausible", "Still out of order", "No corrected value")
    lv_after <- lv_after[lv_after %in% after]
    tab37 <- as.data.frame(table(family = fam, after = factor(after, levels = lv_after)), stringsAsFactors = FALSE)
    tab37 <- tab37[tab37$Freq > 0, , drop = FALSE]
    tot <- tapply(tab37$Freq, tab37$family, sum)
    tab37$family <- factor(tab37$family, levels = names(sort(tot)))
    tab37$after <- factor(tab37$after, levels = rev(lv_after))
    pal37 <- c("Put right by the algorithm" = sc_col("blue"), "Put right after human review" = sc_col("orange"),
               "In order and plausible" = sc_col("sky"), "In order but implausible" = sc_col("yellow"),
               "Still out of order" = sc_col("vermillion"), "No corrected value" = sc_col("grey"))
    n_ok <- sum(grepl("^(Put right|In order and plausible)", after))
    n_alg <- sum(after == "Put right by the algorithm"); n_hum <- sum(after == "Put right after human review")
    pA37 <- ggplot(tab37, aes(x = Freq, y = family, fill = after)) +
      geom_col(width = 0.7) +
      geom_text(data = data.frame(family = factor(names(tot), levels = levels(tab37$family)), n = as.integer(tot)),
                aes(x = n, y = family, label = paste0(" ", n)), inherit.aes = FALSE, hjust = 0, size = 3.3) +
      scale_fill_manual(values = pal37, breaks = lv_after, name = "After the corrections") +
      scale_x_continuous(expand = expansion(mult = c(0, 0.12))) +
      labs(title = "A. Every out-of-order night, and who put it right",
           subtitle = if (has_who)
             sprintf("Before: %d nights with the four times out of order. After: %d put right by the algorithm, %d after human review, %d not.",
                     nrow(rev37), n_alg, n_hum, nrow(rev37) - n_ok)
           else sprintf("Before: %d nights with the four times out of order. After: %d in order and plausible.", nrow(rev37), n_ok),
           x = "Nights", y = NULL) +
      theme_minimal(base_size = 11) +
      theme(legend.position = "bottom", panel.grid.major.y = element_blank(),
            plot.subtitle = element_text(size = 8.5)) +
      guides(fill = guide_legend(nrow = 2, reverse = FALSE))
    # B: nights out of order, by study day. A night is "complete" when it has all four corrected times;
    # "out of order" means classify_reversals() listed it. Counts only; no test is drawn.
    day_all <- corrected_ema_data$day_num[complete.cases(corrected_ema_data[, .f37_cols])]
    day_rev <- corrected_ema_data$day_num[match(rev37$row_id, corrected_ema_data$row_id)]
    dd <- data.frame(day = sort(unique(day_all)))
    dd$complete <- as.integer(table(factor(day_all, levels = dd$day)))
    dd$reversed <- as.integer(table(factor(day_rev, levels = dd$day)))
    dd$pct <- ifelse(dd$complete > 0, 100 * dd$reversed / dd$complete, NA_real_)
    overall <- 100 * nrow(rev37) / length(day_all)
    pB37 <- ggplot(dd, aes(x = factor(day), y = pct)) +
      geom_col(width = 0.7, fill = sc_col("vermillion")) +
      geom_hline(yintercept = overall, linetype = "dashed", colour = "grey40") +
      geom_text(aes(label = reversed), vjust = -0.4, size = 3) +
      scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
      labs(title = "B. Share of nights out of order, by study day",
           subtitle = sprintf("Labels: nights out of order. Dashed line: %.1f%% over all %d complete nights. Days 1-3 hold %.0f%% of them.",
                              overall, length(day_all), 100 * mean(day_all <= 3)),
           x = "Study day", y = "% of complete nights") +
      theme_minimal(base_size = 11) + theme(panel.grid.major.x = element_blank(),
                                            plot.subtitle = element_text(size = 8.5))
    p37 <- (pA37 + pB37 + patchwork::plot_layout(ncol = 2, widths = c(1.15, 1))) +
      patchwork::plot_annotation(title = "Figure F21: Out-of-order nights in this study, before and after the corrections")
    print(p37)
    save_png(p37, "F21", subdir = "pipeline_cleaning")
    cat(sprintf("✓ Figure F21 completed (%d reversed nights; %d in order and plausible after)\n\n", nrow(rev37), n_ok))
  } else if (!inherits(rev37, "try-error")) {
    cat("⚠ no night has out-of-order times — skipping Figure F21\n\n")
    .mark_skip("pipeline_cleaning/F21.png", "No night has its four times out of order (nothing to compare).")
  } else {
    cat("⚠ classify_reversals() failed — skipping Figure F21\n\n")
    .mark_skip("pipeline_cleaning/F21.png", "classify_reversals() failed; its pre-correction time columns may be missing.")
  }
} else {
  cat("⚠ corrected_ema_data or its *_corrected time columns missing — skipping Figure F21\n\n")
  .mark_skip("pipeline_cleaning/F21.png", "corrected_ema_data or its time_*_corrected columns are missing.")
}


# ============================================================================
# COMPLETE FIGURE SUMMARY
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nCOMPLETE FIGURE SUMMARY\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n\n")

cat("PIPELINE CLEANING FIGURES F01-F16 (final corrected data, post-correction):\n")
cat("  F01  Pipeline record flow diagram\n")
cat("  F02  Sleep duration distribution (post-correction)\n")
cat("  F03  Flag composition (stacked histogram)\n")
cat("  F04  Extreme sleep durations with efficiency context\n")
cat("  F05  Flag co-occurrence heatmap\n")
cat("  F06  Error category distribution (auto-detection)\n")
cat("  F07  Adjacent timestamp gap distribution (raw)\n")
cat("  F08  Detection outcomes heatmap (synthetic error injection)\n")
cat("  F09  Thresholds vs Bland-Altman measurement noise\n")
cat("  F10  Sleep duration distribution (pre-correction / auto-detection)\n")
cat("  F11  Timing of flagged temporal patterns over the study period\n")
cat("  F12  Most common error patterns (auto-detection)\n")
cat("  F13  Top 15 participants by flag rate (auto-detection)\n")
cat("  F14  Auto-detected review flags dashboard\n")
cat("  F15  Step flag ledger (per-step flag counts table)\n")
cat("  F16  Participants worth a second look (highest flagged-record rate)\n")
cat("  Detection figures in this group read the auto-detection output (pre-correction):\n")
cat("  F06, F10, F11, F12, F13, F14.\n\n")

if(checkforerrors_exists && nrow(checkforerrors_processed) > 0) {
  cat("AUTO-DETECTION INPUT PRESENT: F06, F10, F11, F12, F13, F14 drawn from the review queue.\n\n")
} else {
  cat("AUTO-DETECTION FIGURES NOT GENERATED: F06, F10, F11, F12, F13, F14 -- the human-review queue is empty.\n")
  .explain_no_review_figures()
  cat("\n")
}

cat("REVERSAL AND CLOCK-TIME FIGURES F17-F21 (pipeline_cleaning/):\n")
cat("  F17  Out-of-order nights, by mechanism\n")
cat("  F18  SOL / WASO entries read as a clock time (clock-time rule)\n")
cat("  F19  SOL entries typed like a clock time, against own times\n")
cat("  F20  Out-of-order nights in a synthetic test, by form\n")
cat("  F21  Out-of-order nights in this study, before and after the corrections\n\n")

cat("RESEARCH FIGURES F22-F37 (research_ready/):\n")
cat("  F22  Impact of corrections on sleep metrics\n")
cat("  F23  Distribution of sleep variables\n")
cat("  F24  Total sleep time distribution\n")
cat("  F25  Sleep duration vs time in bed\n")
cat("  F26  Sleep onset latency vs sleep duration\n")
cat("  F27  Variability of sleep variables\n")
cat("  F28  Bedtime vs get-up time distribution\n")
cat("  F29  SOL perception bias (self-reported vs calculated)\n")
cat("  F30  WASO perception bias (self-reported vs calculated)\n")
cat("  F31  Substance use data availability\n")
cat("  F32  Substance use value distribution\n")
cat("  F33  Caffeine consumption distribution\n")
cat("  F34  Alcohol consumption distribution\n")
cat("  F35  Sleep regularity -- weekday vs weekend\n")
cat("  F36  Sleep composition -- TIB = TST + SOL + WASO\n")
cat("  F37  Sleep metrics correlation matrix\n\n")

cat("FOLDER STRUCTURE:\n")
cat(sprintf("  %s/pipeline_cleaning/  — Data cleaning pipeline progress & quality control\n", output_dir))
cat(sprintf("  %s/research_ready/     — Sleep metrics, substance use & perception for analysis\n\n", output_dir))

cat("NOTE: F01-F05, F17-F21 and F22-F37 show the FINAL corrected data (after manual fixes)\n")
cat("      F06 and F10-F14 show AUTO-DETECTED issues (before manual review)\n")
cat("      These two sets serve different purposes and are not directly comparable.\n")

# ============================================================================
# STATISTICAL SUMMARY
# ============================================================================

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nSTATISTICAL SUMMARY\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")

if("sleep_duration_h" %in% names(clean_df)) {
  cat("\n--- Total Sleep Time (TST) - Based on Final Corrected Data ---\n")
  cat(sprintf("  Mean: %.2f hours\n", mean(clean_df$sleep_duration_h, na.rm = TRUE)))
  cat(sprintf("  Median: %.2f hours\n", median(clean_df$sleep_duration_h, na.rm = TRUE)))
  cat(sprintf("  SD: %.2f hours\n", sd(clean_df$sleep_duration_h, na.rm = TRUE)))
}

if(checkforerrors_exists && nrow(checkforerrors_processed) > 0) {
  cat("\n--- AUTO-DETECTION SUMMARY (From checkforerrors_processing.R) ---\n")
  cat(sprintf("  Total records needing review: %d\n", nrow(checkforerrors_processed)))
  cat(sprintf("  Percentage of all data: %.2f%%\n", nrow(checkforerrors_processed)/nrow(clean_df) * 100))
}

if("flag_severity" %in% names(clean_df)) {
  cat("\n--- Data Quality Summary (From Flag System - Final Data) ---\n")
  cat(sprintf("  Clean records: %d (%.1f%%)\n", 
              sum(clean_df$flag_severity == "Clean", na.rm = TRUE),
              mean(clean_df$flag_severity == "Clean", na.rm = TRUE) * 100))
  cat(sprintf("  Minor issues: %d (%.1f%%)\n", 
              sum(clean_df$flag_severity == "Minor issues (1 flag)", na.rm = TRUE),
              mean(clean_df$flag_severity == "Minor issues (1 flag)", na.rm = TRUE) * 100))
  cat(sprintf("  Major issues: %d (%.1f%%)\n", 
              sum(clean_df$flag_severity == "Major issues (2+ flags)", na.rm = TRUE),
              mean(clean_df$flag_severity == "Major issues (2+ flags)", na.rm = TRUE) * 100))
}

# ── Export summary tables to output folder ──
if (exists("final_classification")) {
  write.csv(final_classification, file.path(output_dir, "classification_summary.csv"), row.names = FALSE)
}
if (exists("checkforerrors_summary") && is.list(checkforerrors_summary) && "review_summary" %in% names(checkforerrors_summary)) {
  write.csv(checkforerrors_summary$review_summary, file.path(output_dir, "flag_distribution.csv"), row.names = FALSE)
}

# ── Provenance record ──
# Figures were written straight into output_dir, so there is no mirror step any
# more. What replaces it is this file: the directory name says WHICH dataset,
# RUN_INFO.txt says exactly WHICH FILES, so anyone opening the folder can tell
# what they are looking at without asking. It also gives the manuscript Methods
# section something citable.
.run_info <- c(
  "sleepcleanr figure output",
  "========================================",
  sprintf("Run time    : %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("Dataset tag : %s (%s)", .data_tag,
          if (identical(.data_tag_info$source, "config")) "data.tag in the config"
          else "answered at the prompt when the run started; not in the config"),
  sprintf("Records in  : %s", if (is.na(.n_records)) "unknown" else format(.n_records, big.mark = ",")),
  sprintf("Input RDS   : %s", if (nzchar(.rds_name)) .rds_name else "unknown"),
  sprintf("Input CSV   : %s",
          tryCatch(basename(cfg_get("data.files.extra", "", cfg = pipeline_config)),
                   error = function(e) "unknown")),
  sprintf("Package     : sleepcleanr %s",
          tryCatch(as.character(utils::packageVersion("sleepcleanr")),
                   error = function(e) "unknown")),
  sprintf("Git commit  : %s",
          tryCatch({
            .head <- suppressWarnings(system("git rev-parse HEAD", intern = TRUE, ignore.stderr = TRUE))
            if (length(.head) == 1 && nzchar(.head)) substr(.head, 1, 7) else "unknown"
          }, error = function(e) "unknown")),
  "",
  "pipeline_cleaning/  cleaning progress and quality control",
  "research_ready/     sleep metrics, substance use, perception",
  "",
  "Verification artifacts (snapshots, Bland-Altman, audit reports) for",
  "this run live in a SEPARATE, stable directory, not inside this one:",
  sprintf("  %s/", verification_dir),
  "It is not wiped when this directory is rebuilt on the next run.",
  "",
  "NOTE: if the tag reads 'real', this folder contains figures derived from",
  "participant data. It is gitignored and must not be committed or shared",
  "outside the study team."
)

if (identical(.data_tag, "unknown")) {
  .run_info <- c(
    .run_info,
    "",
    "*** WARNING: dataset tag could not be determined ('unknown'). ***",
    "  data.files.main was empty or unreadable in the config used for this",
    "  run, so this could be real participant data, synthetic/test data, or",
    "  something else entirely -- the pipeline genuinely does not know.",
    "  Fail-closed handling: this run was routed like 'synth' (outside",
    "  output/), NOT treated as real. Verify the data source before using",
    "  anything in this folder for analysis, and fix data.files.main in the",
    "  config so future runs resolve to a real tag."
  )
}

# ── F06 and F10-F14 audit (explain WHY the auto-detection queue may be empty) ──
# When checkforerrors_df is 0-row, F06 and F10-F14 are absent. That is the
# COMPLETED state (everything reviewed), not a bug. Write the audit trail
# into RUN_INFO.txt so the folder answers the question itself.
.ro <- get0("review_output", ifnotfound = NULL)
if (is.list(.ro) && is.list(.ro$review_audit)) {
  .aud <- .ro$review_audit
  .fig13 <- NULL
  if (.aud$n_flagged == 0) {
    .fig13 <- c(
      "",
      "F06 and F10-F14: NOT GENERATED",
      "  Auto-detection raised no candidate records on this dataset.",
      "  The pipeline found nothing suspicious enough to queue for human review."
    )
  } else if (.aud$n_pending == 0) {
    .fig13 <- c(
      "",
      "F06 and F10-F14: NOT GENERATED - Auto-Detection Review Queue Empty",
      sprintf("  The auto-detection system (Parts A/B/C) raised %d candidate record(s).",
              .aud$n_flagged),
      sprintf("  All %d were reviewed by a human and marked as 'not an error'", .aud$n_accepted),
      "  (decisions archived in manual_metric_review_acceptances.csv).",
      "  Current pending review queue: 0 records.",
      "",
      "  F06 and F10-F14 plot the outstanding review queue. An empty queue is the",
      "  COMPLETED state - the human review is finished, not missing.",
      "",
      "  What to report in Methods:",
      sprintf("  'Automated detection proposed %d candidates; all were manually", .aud$n_flagged),
      "   reviewed and confirmed acceptable. Zero outstanding.'"
    )
  }
  if (!is.null(.fig13)) .run_info <- c(.run_info, .fig13)
}

writeLines(.run_info, file.path(output_dir, "RUN_INFO.txt"))

cat(sprintf("\n✓ %s/ written\n", output_dir))
cat(sprintf("  ├── pipeline_cleaning/  (%d cleaning figures)\n",
            length(list.files(file.path(output_dir, "pipeline_cleaning")))))
cat(sprintf("  ├── research_ready/     (%d research figures)\n",
            length(list.files(file.path(output_dir, "research_ready")))))
cat("  └── RUN_INFO.txt        (data source + version provenance)\n")
cat(sprintf("\n✓ %s/ written (verification artifacts; survives future reruns)\n", verification_dir))

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n✅ ANALYSIS COMPLETE!\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")

# ============================================================================
# APPENDIX: Step Flag Ledger table (complement to Figure F15)
# ============================================================================
generate_appendix_ledger <- function() {
  long <- get_step_ledger_long()
  if (nrow(long) == 0) {
    cat("⚠ Appendix ledger empty — did run_pipeline call init_step_ledger()?\n")
    return(invisible(FALSE))
  }
  # CSV output
  csv_path <- "output/appendix_step_ledger.csv"
  write_step_ledger(csv_path)
  # PNG output (uses filename parameter added in R/figure12_step_flag_table.R)
  #
  # NOTE on output_dir: figure12_step_flag_table() only consults output_dir when
  # no save_png function is supplied. We do supply one, and that shim writes
  # through the run-directory closure, so output_dir has no effect here. It is
  # passed anyway so the call does not claim something untrue.
  figure12_step_flag_table(
    cfg = get0("cfg"),
    output_dir = output_dir,
    save_png = function(plot, filename, w, h, subdir, ...) { save_png(plot, "F15", w = w, h = h, subdir = subdir) },
    filename = "F15"
  )

  # A1 previously needed copying into latest_visualization/ because it was
  # generated after the mirror step. There is no mirror step now -- figures are
  # written straight into output_dir -- so it lands in the right place by
  # construction. Verify rather than copy.
  a1_path <- file.path(output_dir, "pipeline_cleaning", "F15.png")
  cat(sprintf("✓ Appendix Ledger: %s + %s%s\n", csv_path, a1_path,
              if (file.exists(a1_path)) "" else "  (WARNING: PNG not found)"))
  invisible(TRUE)
}

# Run the appendix ledger BEFORE the catalog check below: F15.png
# is written by it, so checking first reported A1 as "not generated" on every
# run (2026-09-30).
generate_appendix_ledger()

# ============================================================================
# Figures not generated this run (2026-09-17)
# ----------------------------------------------------------------------------
# A passive, catalog-based check that runs regardless of whether an individual
# figure block was instrumented with .mark_skip() above. Any expected figure
# whose PNG is missing from output_dir is reported here with its reason where
# one was recorded (from .fig_skip_reason), so a run never silently drops a
# figure without leaving a trace -- console output, a CSV, and (via
# make_figure_index.R) a footer block on the contact sheet itself.
# ============================================================================
.expected_figures <- c(
  "pipeline_cleaning/F01.png",
  "pipeline_cleaning/F02.png",
  "pipeline_cleaning/F03.png",
  "pipeline_cleaning/F04.png",
  "pipeline_cleaning/F05.png",
  "pipeline_cleaning/F06.png",
  "pipeline_cleaning/F07.png",
  "pipeline_cleaning/F08.png",
  "pipeline_cleaning/F09.png",
  "pipeline_cleaning/F10.png",
  "pipeline_cleaning/F11.png",
  "pipeline_cleaning/F12.png",
  "pipeline_cleaning/F13.png",
  "pipeline_cleaning/F14.png",
  "pipeline_cleaning/F15.png",
  "pipeline_cleaning/F16.png",
  "pipeline_cleaning/F17.png",
  "pipeline_cleaning/F18.png",
  "pipeline_cleaning/F19.png",
  "pipeline_cleaning/F20.png",
  "pipeline_cleaning/F21.png",
  "research_ready/F22.png",
  "research_ready/F23.png",
  "research_ready/F24.png",
  "research_ready/F25.png",
  "research_ready/F26.png",
  "research_ready/F27.png",
  "research_ready/F28.png",
  "research_ready/F29.png",
  "research_ready/F30.png",
  "research_ready/F31.png",
  "research_ready/F32.png",
  "research_ready/F33.png",
  "research_ready/F34.png",
  "research_ready/F35.png",
  "research_ready/F36.png",
  "research_ready/F37.png"
)
.missing_figures <- .expected_figures[!file.exists(file.path(output_dir, .expected_figures))]

cat("\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\nFIGURES NOT GENERATED THIS RUN\n")
cat(paste(rep("=", 80), collapse = ""))
cat("\n")
if (length(.missing_figures) == 0) {
  cat("  None -- all expected figures were generated.\n")
} else {
  for (.f in .missing_figures) {
    .reason <- .fig_skip_reason[[.f]]
    cat(sprintf("  ✗ %s\n      %s\n", .f,
                if (!is.null(.reason)) .reason else "Reason not recorded -- check this figure's console output above."))
  }
}
write.csv(
  data.frame(
    file = .missing_figures,
    reason = vapply(.missing_figures, function(.f) {
      .r <- .fig_skip_reason[[.f]]
      if (is.null(.r)) "Reason not recorded -- check console output for this figure's block." else .r
    }, character(1)),
    stringsAsFactors = FALSE
  ),
  file.path(output_dir, "figures_not_generated.csv"), row.names = FALSE
)

# Figure index (the appendix ledger already ran above, before the catalog check)
if (exists("generate_figure_index")) {
  generate_figure_index(output_dir)
} else if (file.exists("make_figure_index.R")) {
  source("make_figure_index.R", local = TRUE)
  generate_figure_index(output_dir)
}

if (isTRUE(.default_device_opened)) {
  grDevices::dev.off()
  cat(sprintf("✓ Review PDF collation closed: %s/all_figures_review.pdf\n", output_dir))
}
