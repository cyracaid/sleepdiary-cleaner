# manual_error_correction_updated.csv marks (pid, day_num) pairs that were
# applied, not every corrected pid on every corrected day.

test_that("only applied (pid, day_num) pairs are marked manually_corrected", {
  withr::local_dir(withr::local_tempdir())
  p <- function(x) as.POSIXct(x, tz = "UTC")
  ema <- data.frame(
    pid = c(1, 1, 2, 2), day_num = c(2, 5, 2, 5), row_id = 1:4,
    time_bed_am_hhmm_ampm = p("2020-01-01 23:00"), time_sleep_am_hhmm_ampm = p("2020-01-01 23:30"),
    time_awake_am_hhmm_ampm = p("2020-01-02 07:00"), time_getup_am_hhmm_ampm = p("2020-01-02 07:30"),
    time_bed_corrected = p("2020-01-01 23:00"), time_sleep_corrected = p("2020-01-01 23:30"),
    time_awake_corrected = p("2020-01-02 07:00"), time_getup_corrected = p("2020-01-02 07:30"),
    stringsAsFactors = FALSE)
  # Applied: (1, 2) and (2, 5). Not applied: (1, 5) unreadable, (2, 2) blank.
  # A pid x day match would also mark (1, 5) and (2, 2).
  corr <- data.frame(pid = c(1, 1, 2, 2), day_num = c(2, 5, 2, 5), row_id = 1:4,
                     column_to_correct = "time_awake_corrected",
                     correct_value = c("Same day 06:30", "tomorrow 7", "", "Same day 06:30"),
                     column_to_correct_2 = NA, correct_value_2 = NA,
                     solution_humanidentified = NA, stringsAsFactors = FALSE)
  invisible(capture.output(apply_manual_corrections_and_recalculate(ema, corr)))
  up <- utils::read.csv("manual_error_correction_updated.csv", stringsAsFactors = FALSE)
  expect_equal(up$manually_corrected[up$pid == 2 & up$day_num == 5], TRUE)
  expect_equal(up$manually_corrected[up$pid == 1 & up$day_num == 2], TRUE)
  expect_false(isTRUE(up$manually_corrected[up$pid == 1 & up$day_num == 5]))
  expect_false(isTRUE(up$manually_corrected[up$pid == 2 & up$day_num == 2]))
})
