# Clock-time rule for SOL / WASO text the parser reinterpreted (R/duration_clock_rule.R).
# Bedtime 23:00 (1380 min), try-to-sleep 23:20 (1400 min) unless a case says otherwise. A clock-like SOL is
# read against the try-to-sleep time and the person's own SOL range from their other nights.

.dcr_row <- function(txt, bed = 1380, slp = 1400, field = "sol", manual = FALSE, mincalc = 11,
                     note = "sleep metric duration MM:SS threshold conversion") {
  t0 <- as.POSIXct("2020-01-01 00:00:00", tz = "UTC")
  is_sol <- field == "sol"
  data.frame(
    pid = "p", day_num = 1, row_id = 1,
    time_bed_corrected = t0 + bed * 60, time_sleep_corrected = t0 + slp * 60,
    manually_corrected = manual,
    duration_totalmin_sol_estimate_am_mincalc = if (is_sol) mincalc else NA_real_,
    duration_totalmin_sol_estimate_am_checkforerrors = FALSE,
    duration_totalmin_sol_estimate_am_correctionsmade = if (is_sol) note else NA_character_,
    duration_totalmin_sol_estimate_am_input_orig = if (is_sol) txt else NA_character_,
    duration_totalmin_sol_estimate_am_ambig = is_sol,
    duration_totalmin_waso_estimate_am_mincalc = if (!is_sol) mincalc else NA_real_,
    duration_totalmin_waso_estimate_am_correctionsmade = if (!is_sol) note else NA_character_,
    duration_totalmin_waso_estimate_am_input_orig = if (!is_sol) txt else NA_character_,
    duration_totalmin_waso_estimate_am_ambig = !is_sol,
    stringsAsFactors = FALSE)
}

# The same person's other nights, SOL typed as plain minutes (own range 10 to 20 unless given).
.dcr_own <- function(d, sols = c(10, 15, 20)) {
  o <- d[rep(1, length(sols)), ]
  o$day_num <- 1 + seq_along(sols); o$row_id <- 1 + seq_along(sols)
  o$duration_totalmin_sol_estimate_am_mincalc <- sols
  o$duration_totalmin_sol_estimate_am_correctionsmade <- NA_character_
  o$duration_totalmin_sol_estimate_am_input_orig <- sprintf("00:%02d", sols)
  o$duration_totalmin_sol_estimate_am_ambig <- FALSE
  rbind(d, o)
}

.dcr_run <- function(d) {
  wd <- tempfile("dcr"); dir.create(wd)
  owd <- setwd(wd); on.exit(setwd(owd))
  invisible(utils::capture.output(res <- apply_duration_clock_rule(d, cfg = list())))
  list(data = res, log = utils::read.csv("output/duration_clock_rule_log.csv", stringsAsFactors = FALSE))
}
.dcr_sol <- function(res) res$data$duration_totalmin_sol_estimate_am_mincalc[1]
.dcr_waso <- function(res) res$data$duration_totalmin_waso_estimate_am_mincalc[1]
.dcr_flag <- function(res) res$data$duration_totalmin_sol_estimate_am_checkforerrors[1]

test_that("SOL typed as the fell-asleep time, within the person's own range, is typed time - try-to-sleep time", {
  res <- .dcr_run(.dcr_own(.dcr_row("11:35")))     # 15 minutes after the try-to-sleep time 23:20, own range 10-20
  expect_equal(.dcr_sol(res), 15)
  expect_match(res$data$duration_totalmin_sol_estimate_am_correctionsmade[1], "clock-time rule: SOL typed fell-asleep time", fixed = TRUE)
  expect_identical(res$log$action, "recomputed")
  expect_false(.dcr_flag(res))
  # pid 2835 day 5 in the study: bed and try-to-sleep 21:30, typed 09:45, usual SOL 15
  expect_equal(.dcr_sol(.dcr_run(.dcr_own(.dcr_row("09:45", bed = 1290, slp = 1290), c(10, 15, 15, 16)))), 15)
})

test_that("SOL typed as exactly the try-to-sleep time is 0", {
  res <- .dcr_run(.dcr_own(.dcr_row("11:20")))
  expect_equal(.dcr_sol(res), 0)
  expect_match(res$data$duration_totalmin_sol_estimate_am_correctionsmade[1], "SOL typed try-to-sleep time", fixed = TRUE)
  expect_false(.dcr_flag(res))
})

test_that("SOL clock-like entries outside the person's own range are left as parsed and flagged", {
  res <- .dcr_run(.dcr_own(.dcr_row("11:50")))     # 30 minutes after try-to-sleep, own range 10-20
  expect_equal(.dcr_sol(res), 11)
  expect_true(.dcr_flag(res))
  expect_identical(res$log$action, "left for review")
  expect_match(res$log$class, "outside own SOL range", fixed = TRUE)
})

test_that("a SOL typed as the bedtime is flagged and named in the log", {
  res <- .dcr_run(.dcr_own(.dcr_row("11:00")))
  expect_equal(.dcr_sol(res), 11)
  expect_true(.dcr_flag(res))
  expect_match(res$log$class, "identical to bedtime", fixed = TRUE)
})

test_that("with too few own nights a clock-like SOL is flagged, not recomputed", {
  res <- .dcr_run(.dcr_own(.dcr_row("11:35"), c(10, 20)))   # 2 plain nights, default minimum 3
  expect_equal(.dcr_sol(res), 11)
  expect_true(.dcr_flag(res))
  expect_match(res$log$class, "too few own nights", fixed = TRUE)
})

test_that("reinterpreted nights do not count toward the person's own range", {
  d <- .dcr_own(.dcr_row("11:35"), c(10, 20, 585))       # 585 would widen the range to 9 h 45 min
  d$duration_totalmin_sol_estimate_am_correctionsmade[4] <- "sleep metric duration MM:SS threshold conversion"
  res <- .dcr_run(d)
  expect_true(.dcr_flag(res))                             # only 2 plain nights left
})

# A SOL typed as a whole hour ("1:00") that the parser read as hours: no reinterpretation note.
.dcr_hour <- function(txt = "1:00", bed, slp, mincalc = 60, own_sols, own_slp = slp, touched = FALSE) {
  d <- .dcr_row(txt, bed = bed, slp = slp, mincalc = mincalc,
                note = if (touched) "dd:00 \u2192 00:dd" else NA_character_)
  d$duration_totalmin_sol_estimate_am_ambig <- FALSE
  d <- .dcr_own(d, own_sols)
  t0 <- as.POSIXct("2020-01-01 00:00:00", tz = "UTC")
  d$time_sleep_corrected[-1] <- t0 + own_slp * 60
  d
}

test_that("a whole hour is read as the fell-asleep time only when that alone fits the person's habits", {
  # try-to-sleep 00:30, usual SOL 20-40 (fell asleep 00:50-01:10): "1:00" = 30 min after trying, not 60 min
  res <- .dcr_run(.dcr_hour(bed = 20, slp = 30, own_sols = c(20, 30, 40)))
  expect_equal(.dcr_sol(res), 30)
  expect_identical(res$log$class[1], "SOL whole hour read as fell-asleep time")
  expect_false(.dcr_flag(res))
})

test_that("a whole hour that fits as either a duration or a clock time is left for review", {
  res <- .dcr_run(.dcr_hour(bed = 20, slp = 30, own_sols = c(30, 60, 90)))   # 30 and 60 both fit
  expect_equal(.dcr_sol(res), 60)
  expect_true(.dcr_flag(res))
  expect_match(res$log$class[1], "duration or clock time unclear", fixed = TRUE)
})

test_that("a whole hour that cannot be a fell-asleep time keeps its written reading and is not logged", {
  # try-to-sleep 22:00, usually asleep 22:10-22:30: 1 o'clock is far outside, so "1:00" is one hour
  res <- .dcr_run(.dcr_hour(bed = 1310, slp = 1320, own_sols = c(10, 20, 30)))
  expect_equal(.dcr_sol(res), 60)
  expect_false(.dcr_flag(res))
  expect_equal(nrow(res$log), 0)
})

test_that("a whole hour typed on a night whose try-to-sleep time is that hour is left for review", {
  # the other nights are at 23:20, so there is no ordinary entry at 1 o'clock to go by
  res <- .dcr_run(.dcr_hour(bed = 50, slp = 60, own_sols = c(10, 20, 30), own_slp = 1400))
  expect_equal(.dcr_sol(res), 60)
  expect_true(.dcr_flag(res))
  expect_match(res$log$class[1], "at own bed or try-to-sleep time", fixed = TRUE)
})

test_that("a whole hour at the own try-to-sleep time is kept as one hour for someone who reports long durations", {
  d <- .dcr_hour(bed = 50, slp = 60, own_sols = c(10, 20, 30), own_slp = 1400)
  # another night: typed 01:00 with try-to-sleep 02:00, so 1 o'clock cannot be when they fell asleep
  x <- d[2, ]; x$day_num <- 9; x$row_id <- 9
  x$time_bed_corrected <- as.POSIXct("2020-01-01 01:50:00", tz = "UTC")
  x$time_sleep_corrected <- as.POSIXct("2020-01-01 02:00:00", tz = "UTC")
  x$duration_totalmin_sol_estimate_am_input_orig <- "01:00"; x$duration_totalmin_sol_estimate_am_mincalc <- 60
  res <- .dcr_run(rbind(d, x))
  expect_equal(.dcr_sol(res), 60)
  expect_false(.dcr_flag(res))
  expect_match(res$log$class[1], "kept (reports long durations)", fixed = TRUE)
  # a long night that could itself be a clock time (try-to-sleep 00:30) is not evidence
  x$time_bed_corrected <- as.POSIXct("2020-01-01 00:20:00", tz = "UTC")
  x$time_sleep_corrected <- as.POSIXct("2020-01-01 00:30:00", tz = "UTC")
  expect_true(.dcr_flag(.dcr_run(rbind(d, x))))
})

test_that("a whole hour at the own try-to-sleep time is kept when the person typed a duration at that hour before", {
  # pid 7288 day 13 in the study: try-to-sleep 01:00, typed 01:00; on other 01:00 nights typed 00:10-00:40
  res <- .dcr_run(.dcr_hour(bed = 30, slp = 60, own_sols = c(10, 20, 40), own_slp = 60))
  expect_equal(.dcr_sol(res), 60)
  expect_false(.dcr_flag(res))
  expect_match(res$log$class[1], "kept (typed a duration at this hour on another night)", fixed = TRUE)
  expect_match(res$data$duration_totalmin_sol_estimate_am_correctionsmade[1],
               "clock-time rule: SOL whole hour at own bed or try-to-sleep time, kept (typed a duration", fixed = TRUE)
})

test_that("12:00 that could be midnight is not assumed to be 12 minutes", {
  # pid 10253 day 4 in the study: try-to-sleep 23:10, usual SOL 10-30, usually asleep by about midnight
  res <- .dcr_run(.dcr_hour("12:00", bed = 1390, slp = 1390, mincalc = 12, own_sols = c(10, 20, 30),
                            own_slp = 1410, touched = TRUE))
  expect_equal(.dcr_sol(res), 12)
  expect_true(.dcr_flag(res))
})

test_that("minutes typed in the hours slot keep the parser's minutes", {
  expect_equal(.dcr_sol(.dcr_run(.dcr_row("10:00"))), 11)   # 10:00 is 80 min from 23:20 and 60 min from 23:00
  expect_equal(.dcr_waso(.dcr_run(.dcr_row("5:00", field = "waso"))), 11)
})

test_that("WASO that looks like a clock time is set to missing", {
  expect_true(is.na(.dcr_waso(.dcr_run(.dcr_row("7:15", field = "waso")))))
})

test_that("rows a person has corrected are never touched", {
  res <- .dcr_run(.dcr_row("11:20", manual = TRUE))
  expect_equal(.dcr_sol(res), 11)
  expect_equal(nrow(res$log), 0)
})

test_that("rows the parser did not reinterpret are not looked at", {
  d <- .dcr_row("00:25", mincalc = 25, note = NA_character_)
  d$duration_totalmin_sol_estimate_am_ambig <- FALSE
  expect_equal(.dcr_sol(.dcr_run(d)), 25)
})

test_that("the input text column is attached by the interval parser", {
  # a SOL value typed as 11:20 must keep that exact text next to the repaired copy
  df <- data.frame(pid = "p", day_num = 1, row_id = 1,
                   duration_totalmin_sol_estimate_am = "11:20", stringsAsFactors = FALSE)
  out <- suppressMessages(utils::capture.output(res <- process_interval(df, "duration_totalmin_sol_estimate_am", "interval_hhmm")))
  expect_true("duration_totalmin_sol_estimate_am_input_orig" %in% names(res))
  expect_identical(res$duration_totalmin_sol_estimate_am_input_orig, "11:20")
})

test_that("the clock-rule keys are listed in the effective rules", {
  r <- effective_rules(load_config(NULL))
  keys <- c("duration_clock_rule.enabled", "duration_clock_rule.near_min", "duration_clock_rule.min_own_nights")
  expect_true(all(keys %in% r$key))
  expect_false(any(c("duration_clock_rule.tolerance_min", "duration_clock_rule.window_min") %in% r$key))
  expect_identical(r$value[r$key == "duration_clock_rule.enabled"], "TRUE")
  expect_identical(r$value[r$key == "duration_clock_rule.near_min"], "15")
  expect_identical(r$value[r$key == "duration_clock_rule.min_own_nights"], "3")
  expect_true(all(r$source[r$key %in% keys] == "default"))
})
