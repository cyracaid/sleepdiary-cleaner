# A manual instruction aimed at a missing time: a full date-time fills it,
# anything else is reported (manual_corrections_not_applied / needs_review).

.mk_missing <- function() {
  p <- function(x) as.POSIXct(x, tz = "UTC")
  data.frame(
    pid = c(1, 2), day_num = c(5, 5), row_id = c(1, 2),
    time_bed_am_hhmm_ampm = p(c("2024-01-04 23:00", "2024-01-04 23:00")),
    time_sleep_am_hhmm_ampm = p(c("2024-01-04 23:30", "2024-01-04 23:30")),
    time_awake_am_hhmm_ampm = p(c(NA, NA)),
    time_getup_am_hhmm_ampm = p(c("2024-01-05 07:00", "2024-01-05 07:00")),
    time_bed_corrected = p(c("2024-01-04 23:00", "2024-01-04 23:00")),
    time_sleep_corrected = p(c("2024-01-04 23:30", "2024-01-04 23:30")),
    time_awake_corrected = p(c(NA, NA)),
    time_getup_corrected = p(c("2024-01-05 07:00", "2024-01-05 07:00")),
    stringsAsFactors = FALSE)
}

test_that("a full date-time fills a missing time; HH:MM is reported, not skipped in silence", {
  withr::local_dir(withr::local_tempdir())
  old <- sleepcleanr:::.sc_get("manual_corrections_not_applied_error")
  withr::defer(sleepcleanr:::.sc_set("manual_corrections_not_applied_error", old))
  sleepcleanr:::.sc_set("manual_corrections_not_applied_error", NULL)
  corr <- data.frame(pid = c(1, 2), day_num = c(5, 5), row_id = c(1, 2),
                     column_to_correct = "time_awake_corrected",
                     correct_value = c("2024-01-05 06:45", "06:45"),
                     column_to_correct_2 = NA, correct_value_2 = NA,
                     solution_humanidentified = NA, stringsAsFactors = FALSE)
  invisible(capture.output(out <- apply_manual_corrections_and_recalculate(.mk_missing(), corr)))
  d <- out$corrected_ema_data
  expect_equal(d$time_awake_manual[d$pid == 1], as.POSIXct("2024-01-05 06:45", tz = "UTC"))
  expect_true(d$manually_corrected[d$pid == 1])
  expect_true(is.na(d$time_awake_manual[d$pid == 2]))
  nu <- sleepcleanr:::.sc_get("manual_not_understood")
  expect_equal(nu$pid, "2")
  expect_match(nu$problem, "time_awake_corrected is missing")
  na <- sleepcleanr:::.sc_get("manual_corrections_not_applied_error")
  expect_equal(nrow(na), 1)
})

test_that("apply_time_instruction_case3 on a missing time", {
  na_t <- as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  expect_equal(sleepcleanr:::apply_time_instruction_case3(na_t, "2024-01-05 06:45:00"),
               as.POSIXct("2024-01-05 06:45:00", tz = "UTC"))
  for (v in c("06:45", "Same day 06:45", "Plus 12 hours"))
    expect_true(is.na(sleepcleanr:::apply_time_instruction_case3(na_t, v)), info = v)
})
