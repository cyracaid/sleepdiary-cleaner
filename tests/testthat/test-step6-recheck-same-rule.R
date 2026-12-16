# The Step 6 recheck (recalculate_and_mark_errors) uses the Step 5 rule:
# same categories as eval_data_category(), which mirrors the Step 5 worksheet
# classifier. A record keeps its Step 5 category unless its times changed.

.night <- function(bed, sleep, awake, getup) {
  p <- function(x) as.POSIXct(x, tz = "UTC")
  data.frame(time_bed_corrected = p(bed), time_sleep_corrected = p(sleep),
             time_awake_corrected = p(awake), time_getup_corrected = p(getup))
}
.recheck <- function(df) {
  invisible(capture.output(out <- sleepcleanr:::recalculate_and_mark_errors(
    df, "time_bed_corrected", "time_sleep_corrected", "time_awake_corrected", "time_getup_corrected")))
  out
}

test_that("sleep == awake is an error in both steps", {
  df <- .night("2020-01-01 23:00", "2020-01-01 23:30", "2020-01-01 23:30", "2020-01-02 07:00")
  out <- .recheck(df)
  expect_equal(out$data_category, "error")
  expect_equal(out$error_type, "sleep_awake_equal_error")
  expect_equal(eval_data_category(df), "error")
})

test_that("equal times in an ordered night take precedence over the gap checks, as in Step 5", {
  # awake == getup, bed -> sleep 8 h
  a <- .night("2020-01-01 15:00", "2020-01-01 23:00", "2020-01-02 07:00", "2020-01-02 07:00")
  # bed == sleep, sleep -> awake 26 h
  b <- .night("2020-01-01 22:00", "2020-01-01 22:00", "2020-01-03 00:00", "2020-01-03 00:30")
  for (df in list(a, b)) {
    expect_equal(.recheck(df)$data_category, eval_data_category(df))
    expect_equal(.recheck(df)$data_category, "equal_time_ok")
  }
})

test_that("Step 6 and eval_data_category agree on a grid of nights", {
  base <- as.POSIXct("2020-01-01 22:00", tz = "UTC")
  h <- function(x) base + x * 3600
  grid <- expand.grid(bs = c(-1, 0, 0.005, 0.5, 2.5, 8), sa = c(0, 2, 7, 16, 25),
                      ag = c(-1, 0, 0.5, 1.5, 8))
  df <- data.frame(time_bed_corrected = h(0), time_sleep_corrected = h(grid$bs),
                   time_awake_corrected = h(grid$bs + grid$sa),
                   time_getup_corrected = h(grid$bs + grid$sa + grid$ag))
  df[3, "time_awake_corrected"] <- NA
  out <- .recheck(df)
  expect_equal(out$data_category, eval_data_category(df))
  expect_true(all(is.na(out$error_type) == (out$data_category != "error")))
  expect_true(all(is.na(out$unusual_type) == (out$data_category != "unusual")))
})
