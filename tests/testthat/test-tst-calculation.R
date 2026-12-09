# Total sleep time (Carney et al., 2012) and the WASO = 0 rule.
# WASO = 0 when the WASO-duration item was left blank AND the person reported
# 0 night awakenings (the diary skips the duration item after "0 awakenings").
# Every other case keeps its old behaviour.

make_nights <- function(waso_text, waso_min, n_awake) {
  n <- length(waso_text)
  base <- as.POSIXct("2026-01-01 23:00:00", tz = "UTC")
  data.frame(
    time_bed_corrected   = rep(base, n),
    time_sleep_corrected = rep(base + 15 * 60, n),          # 23:15
    time_awake_corrected = rep(base + 7.25 * 3600, n),      # 06:15; onset 23:15 + SOL 10 -> sleep period 410 min
    time_getup_corrected = rep(base + 7.5 * 3600, n),
    duration_totalmin_sol_estimate_am_mincalc  = rep(10, n),
    duration_totalmin_waso_estimate_am         = waso_text,
    duration_totalmin_waso_estimate_am_mincalc = waso_min,
    num_waso_estimate_am                       = n_awake,
    corrected = FALSE,
    stringsAsFactors = FALSE
  )
}

run_metrics <- function(d) {
  suppressMessages(utils::capture.output(out <- calculate_sleep_time_vars_end(d)))
  out
}

test_that("blank WASO with 0 awakenings counts as 0 WASO", {
  out <- run_metrics(make_nights("", NA_real_, "0"))
  expect_equal(out$waso_duration_for_metrics_status, "zero_no_awakenings")
  expect_equal(out$duration_totalmin_waso_estimate_am_mincalc_used, 0)
  expect_equal(out$self_diffcalc_totalsleeptime_minutes, 410)
  expect_equal(out$waso_h, 0)
  expect_false(".waso_none_reported" %in% names(out))
})

test_that("NA text counts as blank", {
  out <- run_metrics(make_nights(NA_character_, NA_real_, 0))
  expect_equal(out$waso_duration_for_metrics_status, "zero_no_awakenings")
  expect_equal(out$self_diffcalc_totalsleeptime_minutes, 410)
})

test_that("blank WASO with awakenings > 0 stays missing", {
  out <- run_metrics(make_nights("", NA_real_, "2"))
  expect_equal(out$waso_duration_for_metrics_status, "missing")
  expect_true(is.na(out$self_diffcalc_totalsleeptime_minutes))
})

test_that("blank WASO with blank awakenings stays missing", {
  out <- run_metrics(make_nights("", NA_real_, ""))
  expect_equal(out$waso_duration_for_metrics_status, "missing")
  expect_true(is.na(out$self_diffcalc_totalsleeptime_minutes))
})

test_that("typed but unreadable WASO with 0 awakenings stays missing", {
  out <- run_metrics(make_nights("07:15", NA_real_, "0"))
  expect_equal(out$waso_duration_for_metrics_status, "missing")
  expect_true(is.na(out$self_diffcalc_totalsleeptime_minutes))
})

test_that("without an awakenings column the old behaviour holds", {
  d <- make_nights("", NA_real_, "0")
  d$num_waso_estimate_am <- NULL
  out <- run_metrics(d)
  expect_equal(out$waso_duration_for_metrics_status, "missing")
  expect_true(is.na(out$self_diffcalc_totalsleeptime_minutes))
})

test_that("a typed 0 is used as before", {
  out <- run_metrics(make_nights("0", 0, "0"))
  expect_equal(out$waso_duration_for_metrics_status, "used")
  expect_equal(out$self_diffcalc_totalsleeptime_minutes, 410)
})

test_that("a typed WASO is subtracted as before", {
  out <- run_metrics(make_nights("30", 30, "2"))
  expect_equal(out$waso_duration_for_metrics_status, "used")
  expect_equal(out$self_diffcalc_totalsleeptime_minutes, 380)
})

# ---- Calculated sleep onset = try-to-sleep time + SOL (Carney et al., 2012) ----
night <- function(sol, getup_h = 7.75) {
  base <- as.POSIXct("2026-01-01 22:45:00", tz = "UTC")           # into bed 22:45
  data.frame(
    time_bed_corrected   = base,
    time_sleep_corrected = base + 15 * 60,                        # tried to sleep 23:00
    time_awake_corrected = base + 7.75 * 3600,                    # final awakening 06:30
    time_getup_corrected = if (is.na(getup_h)) as.POSIXct(NA, tz = "UTC") else base + 8 * 3600,  # 06:45
    duration_totalmin_sol_estimate_am_mincalc  = sol,
    duration_totalmin_waso_estimate_am         = "30",
    duration_totalmin_waso_estimate_am_mincalc = 30,
    num_waso_estimate_am                       = "2",
    corrected = FALSE, stringsAsFactors = FALSE
  )
}

test_that("worked example: TST = (getup - try) - SOL - WASO - (getup - awake) = 400", {
  out <- run_metrics(night(20))
  expect_equal(format(out$self_diffcalc_sleeponset, "%H:%M", tz = "UTC"), "23:20")
  expect_equal(out$self_diffcalc_sleepperiod_minutes, 430)
  expect_equal(out$self_diffcalc_totalsleeptime_minutes, 465 - 20 - 30 - 15)
})

test_that("SOL = 0 leaves sleep onset at the try-to-sleep time", {
  out <- run_metrics(night(0))
  expect_equal(format(out$self_diffcalc_sleeponset, "%H:%M", tz = "UTC"), "23:00")
  expect_equal(out$self_diffcalc_totalsleeptime_minutes, 420)
})

test_that("missing SOL gives no sleep onset and no TST", {
  out <- run_metrics(night(NA_real_))
  expect_true(is.na(out$self_diffcalc_sleeponset))
  expect_true(is.na(out$self_diffcalc_totalsleeptime_minutes))
})

test_that("SOL longer than the try-to-sleep window is untrusted: no TST", {
  out <- run_metrics(night(500))
  expect_equal(out$sol_duration_for_review_status, "untrusted_exceeds_sleep_to_awake_window")
  expect_true(is.na(out$self_diffcalc_totalsleeptime_minutes))
})

test_that("missing get-up time gives no TST", {
  out <- run_metrics(night(20, getup_h = NA))
  expect_true(is.na(out$self_diffcalc_totalsleeptime_minutes))
})
