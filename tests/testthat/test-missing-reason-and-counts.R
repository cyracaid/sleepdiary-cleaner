# handle_missing() reason codes and the Figure 1 counts (.extract_counts).

test_that("derived_na is for rows with all timestamps present but a missing metric", {
  p <- function(x) as.POSIXct(x, tz = "UTC")
  df <- data.frame(pid = 1, day_num = 1:3,
                   time_bed_am_hhmm_ampm = p(c("2020-01-01 23:00", "2020-01-02 23:00", NA)),
                   time_sleep_am_hhmm_ampm = p(c("2020-01-01 23:30", NA, NA)),
                   time_awake_am_hhmm_ampm = p(c("2020-01-02 07:00", "2020-01-03 07:00", NA)),
                   time_getup_am_hhmm_ampm = p(c("2020-01-02 07:30", "2020-01-03 07:30", NA)),
                   self_diffcalc_totalsleeptime_minutes = c(NA, NA, NA))
  out <- handle_missing(df, max_gap = 0)
  expect_equal(out$missing_reason, c("derived_na", "partial_timestamps_na", "all_timestamps_na"))
})

test_that("Figure 1 counts partition the rows; clean is not reduced twice", {
  df <- data.frame(data_category = c(rep("clean", 6), "error", "error", "unusual", "unusual",
                                     "equal_time_ok", "skipped_na", "clean", "error"),
                   correction_type = c(rep(NA, 12), "sleep_awake_swap", NA),
                   manually_corrected = c(rep(FALSE, 13), TRUE))
  cc <- sleepcleanr:::.extract_counts(df)
  expect_equal(cc$n_clean, 6)
  expect_equal(cc$n_flagged, 4)
  expect_equal(cc$n_error, 3)
  expect_equal(cc$n_auto + cc$n_manual + cc$n_flagged + cc$n_skipped + cc$n_equal + cc$n_clean, cc$total)
})
