# A SOL or WASO typed exactly as one of that night's clock times is a field
# misentry and goes to review (checkforerrors_processing.R, C4). Only identical
# text counts: SOL is never compared with the bedtime-to-sleep-time interval.

run_cfe <- function(df) {
  td <- tempfile("cfe"); dir.create(td); owd <- setwd(td)
  on.exit({ setwd(owd); unlink(td, recursive = TRUE) }, add = TRUE)
  env <- new.env(parent = asNamespace("sleepcleanr"))
  env$pipeline_config <- list()
  env$corrected_ema_data <- df
  capture.output(sys.source(system.file("scripts", "checkforerrors_processing.R",
                                        package = "sleepcleanr"), envir = env))
  env$data
}

mk <- function() data.frame(
  pid = c(1, 1, 2, 3), day_num = c(1, 2, 1, 1), row_id = 1:4,
  duration_totalmin_sol_estimate_am  = c("01:23", "01:23", "15", "10"),
  duration_totalmin_waso_estimate_am = c("0", "06:40", "10", "06:30"),
  time_bed_am_hhmm   = c("12:40", "12:40", "11:00", "11:00"),
  time_sleep_am_hhmm = c("01:23", "01:30", "11:15", "11:15"),
  time_awake_am_hhmm = c("06:40", "06:30", "07:00", "06:30"),
  time_getup_am_hhmm = c("07:00", "07:00", "07:15", "07:00"),
  self_diffcalc_sol_minutes = c(43, 50, 15, 10),
  self_diffcalc_sleepefficiency_percent = 0.9,
  self_diffcalc_totalsleeptime_minutes = c(300, 300, 450, 420),
  self_diffcalc_timeinbed_minutes = c(380, 380, 495, 480),
  needs_review_flag = FALSE, manually_corrected = FALSE, stringsAsFactors = FALSE)

test_that("SOL equal to the sleep time is flagged; a different clock-like SOL is not", {
  d <- run_cfe(mk())
  expect_true(d$needs_review_flag[d$row_id == 1])
  expect_match(d$metric_duration_input_category[d$row_id == 1], "SOL_estimate:equals_clock_time")
  expect_false(grepl("equals_clock_time", d$metric_duration_input_category[d$row_id == 2]))
  expect_false(d$needs_review_flag[d$row_id == 3])
})

test_that("WASO equal to the final awakening is flagged", {
  d <- run_cfe(mk())
  expect_true(d$needs_review_flag[d$row_id == 4])
  expect_match(d$metric_duration_input_category[d$row_id == 4], "WASO_estimate:equals_clock_time")
})

test_that("a manually corrected record is not flagged by this rule", {
  df <- mk(); df$manually_corrected[1] <- TRUE
  d <- run_cfe(df)
  expect_false(d$needs_review_flag[d$row_id == 1])
})
