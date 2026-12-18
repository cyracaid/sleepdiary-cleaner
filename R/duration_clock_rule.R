# Clock-time rule for SOL / WASO text the interval parser had to reinterpret.
#
# The study asked for a duration ("How long ... ? Format: HH:MM"). Some participants typed a clock time instead
# (for example the time they fell asleep, or the time they woke in the night). The parser reads such text under
# the MM:SS rule or the dd:00 rule and returns a small, plausible number, which is wrong when the text was a
# clock time. This step looks only at rows the parser already reinterpreted.
#
# SOL is the time from TRYING to sleep (the diary's "What time did you try to go to sleep?") to falling asleep,
# so a typed clock time is read against the try-to-sleep time, not the bedtime (rule agreed 2026-12-18):
#   - minutes typed in the hours slot (the text ends in :00, e.g. "5:00"): keep the parser's minutes;
#   - SOL, typed time minus try-to-sleep time (12-hour dial, because no AM/PM was typed) is above 0 and within
#     the person's own range of SOL (min to max over their other nights, see below): the person did the
#     arithmetic for us, so SOL = typed time - try-to-sleep time;
#   - SOL, typed time identical to the try-to-sleep time: SOL = 0;
#   - SOL, anything else: value left as parsed and flagged for a person (*_checkforerrors = TRUE); the log notes
#     when the typed time is identical to another of that night's clock times (bedtime, awakening, get-up);
#   - WASO, text not ending in :00: set to missing (a clock time cannot be turned back into a duration).
# The person's own range comes only from nights whose SOL the parser read as plain minutes: no reinterpreted or
# clock-like entry, and no missing value. With fewer than `min_own_nights` such nights the row is flagged for a
# person. Rows a person has already corrected (`manually_corrected`) are never touched. Every row seen gets a line
# in output/duration_clock_rule_log.csv, and every changed value gets a note in the *_correctionsmade column.
#' @noRd
apply_duration_clock_rule <- function(data, cfg = NULL) {
  cat("\n=== Clock-time rule for reinterpreted SOL / WASO text ===\n")
  if (!isTRUE(cfg_get("duration_clock_rule.enabled", TRUE, cfg = cfg))) {
    cat("  disabled in the config - skipping\n")
    return(data)
  }
  near     <- as.numeric(cfg_get("duration_clock_rule.near_min",       15, cfg = cfg))
  min_own  <- as.numeric(cfg_get("duration_clock_rule.min_own_nights",  3, cfg = cfg))

  tod <- function(t) as.numeric(format(t, "%H")) * 60 + as.numeric(format(t, "%M"))
  d12 <- function(a, b) { d <- abs((a - b) %% 720); pmin(d, 720 - d) }
  have_times <- all(c("time_bed_corrected", "time_sleep_corrected") %in% names(data))
  bed <- if (have_times) tod(data$time_bed_corrected)   else rep(NA_real_, nrow(data))
  slp <- if (have_times) tod(data$time_sleep_corrected) else rep(NA_real_, nrow(data))
  manual <- if ("manually_corrected" %in% names(data)) data$manually_corrected %in% TRUE else rep(FALSE, nrow(data))
  other_times <- c(bedtime = "time_bed_corrected", awakening = "time_awake_corrected", `get-up` = "time_getup_corrected")
  other_times <- other_times[other_times %in% names(data)]
  reinterpreted <- function(var) {
    nt <- data[[paste0(var, "_correctionsmade")]]; ab <- paste0(var, "_ambig")
    (if (ab %in% names(data)) data[[ab]] %in% TRUE else rep(FALSE, nrow(data))) |
      (!is.na(nt) & grepl("MM:SS|dd:00", nt))
  }

  log_rows <- list()
  for (field in c("sol", "waso")) {
    var <- paste0("duration_totalmin_", field, "_estimate_am")
    mc <- paste0(var, "_mincalc"); nt <- paste0(var, "_correctionsmade")
    io <- paste0(var, "_input_orig"); ro <- paste0(var, "_raw_orig"); ab <- paste0(var, "_ambig")
    if (!all(c(mc, nt) %in% names(data))) next
    txt <- if (io %in% names(data)) data[[io]] else if (ro %in% names(data)) data[[ro]] else next
    note <- data[[nt]]
    touched <- reinterpreted(var)
    ce <- paste0(var, "_checkforerrors")
    if (field == "sol") {
      # each person's own SOL range, from nights read as plain minutes only
      plain <- !touched & is.finite(data[[mc]])
      own_n   <- tapply(plain, data$pid, sum)
      own_min <- suppressWarnings(tapply(ifelse(plain, data[[mc]], NA_real_), data$pid, min, na.rm = TRUE))
      own_max <- suppressWarnings(tapply(ifelse(plain, data[[mc]], NA_real_), data$pid, max, na.rm = TRUE))
    }
    for (i in which(touched & !manual)) {
      m <- regmatches(trimws(txt[i]), regexec("^([0-9]{1,3}):([0-9]{2})$", trimws(txt[i])))[[1]]
      if (length(m) != 3) next
      h <- as.numeric(m[2]); mi <- as.numeric(m[3]); typed <- h * 60 + mi
      before <- data[[mc]][i]; after <- before; action <- "kept"; cls <- NULL
      if (mi == 0 && !(field == "sol" && !is.na(slp[i]) && min(d12(typed, slp[i]), d12(typed, bed[i]), na.rm = TRUE) <= near)) {
        cls <- "minutes typed in the hours slot"
      } else if (field == "waso") {
        cls <- "WASO probable clock time"; after <- NA_real_; action <- "set to missing"
      } else if (is.na(slp[i])) {
        cls <- "SOL clock-like, own times unavailable"; action <- "left for review"
      } else {
        gap <- (typed - slp[i]) %% 720
        pid_i <- as.character(data$pid[i])
        n_i <- own_n[pid_i]; lo <- own_min[pid_i]; hi <- own_max[pid_i]
        if (gap > 0 && !is.na(n_i) && n_i >= min_own && gap >= lo && gap <= hi) {
          cls <- "SOL typed fell-asleep time"; after <- gap; action <- "recomputed"
        } else if (gap == 0) {
          cls <- "SOL typed try-to-sleep time"; after <- 0; action <- "recomputed"
        } else {
          same <- names(other_times)[vapply(other_times, function(col) {
            t <- data[[col]][i]; !is.na(t) && d12(typed, tod(t)) == 0 }, logical(1))]
          cls <- if (length(same)) paste0("SOL clock-like, identical to ", paste(same, collapse = " / "), ", left for review")
                 else if (is.na(n_i) || n_i < min_own) "SOL clock-like, too few own nights, left for review"
                 else "SOL clock-like, outside own SOL range, left for review"
          action <- "left for review"
        }
      }
      if (action == "left for review") {
        if (ce %in% names(data)) data[[ce]][i] <- TRUE
        add <- sprintf("clock-time rule: %s; typed %s", cls, trimws(txt[i]))
        data[[nt]][i] <- if (is.na(note[i]) || note[i] == "") add else paste(note[i], add, sep = "; ")
      } else if (action != "kept") {
        data[[mc]][i] <- after
        add <- sprintf("clock-time rule: %s; typed %s; %s (%s -> %s min)", cls, trimws(txt[i]), action,
                       format(round(before, 2)), format(round(after, 2)))
        data[[nt]][i] <- if (is.na(note[i]) || note[i] == "") add else paste(note[i], add, sep = "; ")
      }
      log_rows[[length(log_rows) + 1L]] <- data.frame(
        pid = data$pid[i], day_num = data$day_num[i], row_id = data$row_id[i], field = toupper(field),
        raw_text = trimws(txt[i]), class = cls, action = action,
        minutes_before = before, minutes_after = after, stringsAsFactors = FALSE)
    }
  }
  lg <- if (length(log_rows)) do.call(rbind, log_rows) else
    data.frame(pid = character(0), day_num = character(0), row_id = character(0), field = character(0),
               raw_text = character(0), class = character(0), action = character(0),
               minutes_before = numeric(0), minutes_after = numeric(0))
  out_dir <- cfg_get("output.report.dir", "output", cfg = cfg)
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
  utils::write.csv(lg, file.path(out_dir, "duration_clock_rule_log.csv"), row.names = FALSE)
  cat(sprintf("  Reinterpreted entries seen: %d; recomputed: %d; set to missing: %d; left for review: %d; kept: %d\n",
              nrow(lg), sum(lg$action == "recomputed"), sum(lg$action == "set to missing"),
              sum(lg$action == "left for review"), sum(lg$action == "kept")))
  cat(sprintf("  Each entry and what was done: %s\n", file.path(out_dir, "duration_clock_rule_log.csv")))
  data
}
