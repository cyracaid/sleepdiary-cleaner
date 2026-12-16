# test-synthetic-demo-data.R -- the second bundled synthetic diary.
#
# inst/extdata/synthetic_sleep_data.rds writes the awake time and the get-up
# time as the same value, so almost every night is `equal_time_ok` and the
# detection rules have nothing to act on. synthetic_sleep_data_demo.rds has
# distinct times and 32 injected mistakes, listed in
# synthetic_sleep_data_demo_truth.csv. These tests pin what the rules do with
# it, so the file cannot drift without a test failing.
#
# Synthetic data only: nothing here is real data.

.demo_fixture <- function() {
  ext <- system.file("extdata", package = "sleepcleanr")
  if (!nzchar(ext)) ext <- file.path(getwd(), "inst", "extdata")
  f <- file.path(ext, c("synthetic_config.yaml", "synthetic_sleep_data_demo.rds",
                        "synthetic_sleep_data_demo_truth.csv"))
  if (!all(file.exists(f))) return(NULL)
  list(cfg = load_config(f[1]), raw = readRDS(f[2]), truth = utils::read.csv(f[3]))
}

test_that("the demo diary is 20 participants x 14 nights with 32 injected mistakes", {
  fx <- .demo_fixture()
  skip_if(is.null(fx), "fixture not found")
  expect_equal(dim(fx$raw)[1], 280)
  expect_equal(nrow(fx$truth), 32)
  expect_equal(sort(unique(fx$truth$error_type)),
               c("awake_getup_swapped", "bed_ampm_flip", "extreme_sol",
                 "implausibly_short_sleep", "sleep_ampm_flip", "wake_ampm_flip"))
  # every listed mistake is a real night in the data, listed once
  key <- function(d) paste(d$pid, d$day_num)
  expect_true(all(key(fx$truth) %in% key(fx$raw)))
  expect_false(anyDuplicated(key(fx$truth)) > 0)
})

test_that("the rules classify the demo diary: errors, unusual nights and many clean ones", {
  fx <- .demo_fixture()
  skip_if(is.null(fx), "fixture not found")
  withr::local_dir(withr::local_tempdir())
  utils::capture.output(
    x <- suppressWarnings(run_cleaning_chain(fx$raw, cfg = fx$cfg, verbose = FALSE)))
  d <- as.data.frame(x)
  cat_n <- table(d$data_category)

  # unlike the other bundled diary, most nights are plainly clean
  expect_gt(cat_n[["clean"]], 200)
  expect_equal(cat_n[["error"]], 8)
  expect_equal(cat_n[["unusual"]], 10)

  key <- paste(d$pid, d$day_num)
  tk  <- paste(fx$truth$pid, fx$truth$day_num)
  hit <- d$data_category[match(tk, key)]
  # every bed-time AM/PM flip is an error; every wake-time flip and every
  # implausibly short night is unusual
  expect_true(all(hit[fx$truth$error_type == "bed_ampm_flip"] == "error"))
  expect_true(all(hit[fx$truth$error_type == "wake_ampm_flip"] == "unusual"))
  expect_true(all(hit[fx$truth$error_type == "implausibly_short_sleep"] == "unusual"))
  # swapped awake / get-up times are put right by the automatic step
  swapped <- match(tk[fx$truth$error_type == "awake_getup_swapped"], key)
  expect_true(all(d$correction_type[swapped] == "awake_getup_swap_3h"))
})
