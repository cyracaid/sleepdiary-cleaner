# A manual correction file that leaves out instruction columns (no second
# pair, or an older template) used to stop the run with
# "missing value where TRUE/FALSE needed" (is.na(NULL) in the handlers).
# apply_manual_corrections_and_recalculate() now adds the missing columns empty.

.mk_ema_mc <- function() {
  t <- function(x) as.POSIXct(x, tz = "UTC")
  data.frame(
    pid = c(1, 2), day_num = c(1, 1), row_id = c(10, 12),
    time_bed_am_hhmm_ampm   = t(c("2020-01-01 23:00:00", "2020-01-01 23:30:00")),
    time_sleep_am_hhmm_ampm = t(c("2020-01-01 23:30:00", "2020-01-02 00:00:00")),
    time_awake_am_hhmm_ampm = t(c("2020-01-02 07:00:00", "2020-01-02 08:00:00")),
    time_getup_am_hhmm_ampm = t(c("2020-01-02 07:30:00", "2020-01-02 08:30:00")),
    time_bed_corrected   = t(c("2020-01-01 23:00:00", "2020-01-01 23:30:00")),
    time_sleep_corrected = t(c("2020-01-01 23:30:00", "2020-01-02 00:00:00")),
    time_awake_corrected = t(c("2020-01-02 07:00:00", "2020-01-02 08:00:00")),
    time_getup_corrected = t(c("2020-01-02 07:30:00", "2020-01-02 08:30:00")),
    duration_totalmin_sol_estimate_am_mincalc = c(30, 60),
    stringsAsFactors = FALSE)
}

test_that("error file without the _2 columns applies its first pair", {
  corr <- data.frame(pid = 1, day_num = 1, solution_humanidentified = NA,
                     column_to_correct = "time_sleep_corrected",
                     correct_value = "Minus 12 hours", stringsAsFactors = FALSE)
  capture.output(out <- apply_manual_corrections_and_recalculate(.mk_ema_mc(), corr))
  d <- out$corrected_ema_data
  expect_equal(format(d$time_sleep_manual[d$row_id == 10], "%H:%M"), "11:30")
  expect_true(d$manually_corrected[d$row_id == 10])
})

test_that("unusual file without the _2 columns applies its first pair", {
  mu <- data.frame(pid = 2, day_num = 1, row_id = 12,
                   problem_humanidentified = "Manual unusual",
                   solution_humanidentified = NA,
                   column_to_adjust = "time_awake_corrected",
                   correction_value = "Same Day 06:00:00 AM", stringsAsFactors = FALSE)
  corr <- data.frame(pid = numeric(0), day_num = numeric(0))
  capture.output(out <- apply_manual_corrections_and_recalculate(.mk_ema_mc(), corr, mu))
  d <- out$corrected_ema_data
  expect_equal(format(d$time_awake_manual[d$row_id == 12], "%H:%M"), "06:00")
})

test_that("error file with none of the instruction columns runs and changes nothing", {
  # headers of the 1.10.0 template, which the engine never read
  corr <- data.frame(pid = 1, day_num = 1, variable = "time_sleep",
                     old_value_hhmm = "23:30", new_value_hhmm = "11:30",
                     stringsAsFactors = FALSE)
  capture.output(out <- apply_manual_corrections_and_recalculate(.mk_ema_mc(), corr))
  d <- out$corrected_ema_data
  expect_false(any(d$manually_corrected))
})
