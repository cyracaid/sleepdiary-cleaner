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
