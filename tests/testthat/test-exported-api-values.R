# test-exported-api-values.R -- value checks for exported functions that no
# other test file called by name.
#
# Why this file exists: an audit of the 58 exported functions found 18 that
# appear in no test: cfg_get, figure_run_dir, validate_columns,
# validate_column_types, validate_no_r_code_in_paths, evaluate_all_standards,
# get_step_ledger_wide, figure12_step_flag_table, the six step_* functions,
# run_setup, run_synthetic_demo, run_report, run_visualization and
# run_figure_index. Several were only reached indirectly through the chain or
# the pipeline, so a change to one could not be traced to a failing test.
#
# These tests check what each function returns, not only that it runs.
# Synthetic data only: nothing here is real data. Anything that writes files
# runs in a temporary directory.

.api_fixture <- function() {
  ext <- system.file("extdata", package = "sleepcleanr")
  if (!nzchar(ext)) ext <- file.path(getwd(), "inst", "extdata")
  if (!file.exists(file.path(ext, "synthetic_config.yaml"))) return(NULL)
  cfg <- load_config(file.path(ext, "synthetic_config.yaml"))
  raw <- readRDS(file.path(ext, "synthetic_sleep_data.rds"))
  list(cfg = cfg, dat = adapt_columns(raw, cfg))
}

.api_quiet <- function(expr) {
  utils::capture.output(out <- suppressWarnings(force(expr)))
  out
}

# ---- configuration helpers --------------------------------------------------

test_that("cfg_get() reads a dotted key from an explicit config", {
  cfg <- list(a = list(b = 5, c = "x"))
  expect_equal(cfg_get("a.b", cfg = cfg), 5)
  expect_identical(cfg_get("a.c", cfg = cfg), "x")
  expect_identical(cfg_get("a.missing", default = "dflt", cfg = cfg), "dflt")
  expect_null(cfg_get("nope.at.all", cfg = cfg))
})

test_that("cfg_get() reads the bundled threshold for SOL", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  expect_equal(
    cfg_get("classification.metric_validation.sol.excessive_minutes", cfg = fx$cfg),
    120)
})

test_that("cfg_get() without a config and without a run falls back to the default", {
  .sc_clear()
  expect_equal(cfg_get("a.b", default = 7), 7)
})

test_that("figure_run_dir() keeps only confirmed real data under the output root", {
  cfg <- list(output = list(figure = list(root_dir = "out", synth_root_dir = "scratch")))
  expect_identical(figure_run_dir(cfg, "real", 10),
                   file.path("out", "latest_visualization_real_n10"))
  expect_identical(figure_run_dir(cfg, "synth", 10),
                   file.path("scratch", "latest_visualization_synth_n10"))
  # unresolved data is treated like synthetic data, never like real data
  expect_identical(figure_run_dir(cfg, "unknown", 10),
                   file.path("scratch", "latest_visualization_unknown_n10"))
  # no record count: no _n suffix
  expect_identical(figure_run_dir(cfg, "real"),
                   file.path("out", "latest_visualization_real"))
})

test_that("figure_run_dir() uses the bundled roots when the config names none", {
  expect_identical(figure_run_dir(list(), "real", 3),
                   file.path("output", "latest_visualization_real_n3"))
  expect_identical(figure_run_dir(list(), "synth", 3), "latest_visualization_synth_n3")
})

test_that("validate_columns() passes silently and names every missing column", {
  d <- data.frame(pid = 1, day_num = 1)
  expect_invisible(validate_columns(d, c("pid", "day_num")))
  expect_true(validate_columns(d, "pid"))
  expect_error(validate_columns(d, c("pid", "a", "b"), label = "the diary"),
               "Missing required columns in the diary: a, b")
})

test_that("validate_column_types() accepts the documented types and rejects the rest", {
  d <- data.frame(n = 1:2, x = c(1.5, 2), s = c("a", "b"), l = c(TRUE, FALSE),
                  stringsAsFactors = FALSE)
  d$day <- as.Date(c("2026-01-01", "2026-01-02"))
  d$t <- as.POSIXct(c("2026-01-01 10:00", "2026-01-01 11:00"), tz = "UTC")

  expect_true(validate_column_types(
    d, list(n = "numeric", x = "numeric", s = "character", l = "logical",
            day = "Date", t = "POSIXct", n = "integer")))
  expect_true(validate_column_types(d, list(s = "any", t = "any")))
  # a column that is not in the data is skipped, not an error
  expect_true(validate_column_types(d, list(not_there = "numeric")))

  expect_error(validate_column_types(d, list(s = "numeric"), label = "diary"),
               "Column 's' in diary: expected numeric, got character")
  expect_error(validate_column_types(d, list(x = "integer", n = "Date")),
               "Column 'n'")
})

test_that("validate_no_r_code_in_paths() rejects R expressions in either data path", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  expect_true(validate_no_r_code_in_paths(fx$cfg))

  main_bad <- list(data = list(files = list(main = "paste0('a', 'b')", extra = "x.csv")))
  extra_bad <- list(data = list(files = list(main = "x.rds", extra = "file.path('a', 'b')")))
  expect_error(validate_no_r_code_in_paths(main_bad), "paste0")
  expect_error(validate_no_r_code_in_paths(extra_bad), "file.path")
  expect_error(validate_no_r_code_in_paths(
    list(data = list(files = list(main = "getwd()")))), "getwd")
})

# ---- standards evaluators ---------------------------------------------------

test_that("evaluate_all_standards() returns one column per standard, equal to each evaluator", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  withr::local_dir(withr::local_tempdir())
  df <- as.data.frame(.api_quiet(run_cleaning_chain(fx$dat, cfg = fx$cfg, verbose = FALSE)))

  lab <- evaluate_all_standards(df, fx$cfg)
  expect_equal(nrow(lab), nrow(df))
  expect_identical(names(lab), c("data_category", "flag_severity", "duration_extreme",
                                 "checkforerrors", "field_misentry"))
  expect_identical(lab$data_category,   eval_data_category(df, fx$cfg))
  expect_identical(lab$flag_severity,   eval_flag_severity(df, fx$cfg))
  expect_identical(lab$duration_extreme, eval_duration_extreme(df, fx$cfg))
  expect_identical(lab$checkforerrors,  eval_checkforerrors(df, fx$cfg))
  expect_identical(lab$field_misentry,  eval_field_misentry(df, fx$cfg))

  # the bundled diary: 266 equal-time nights and 14 with too few times to judge
  expect_equal(as.integer(table(lab$data_category)[c("equal_time_ok", "skipped_na")]),
               c(266L, 14L))
})

test_that("eval_flag_severity() counts how many of SE, SOL and WASO are out of range", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  d <- data.frame(sleep_efficiency_pct = c(90, 60, 60),
                  sol_h  = c(0.2, 0.2, 3),
                  waso_h = c(0.1, 0.1, 3))
  expect_identical(eval_flag_severity(d, fx$cfg),
                   c("Clean", "Minor issues (1 flag)", "Major issues (2+ flags)"))
})

test_that("eval_duration_extreme() flags sleep shorter than 3 h or longer than 12 h", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  out <- eval_duration_extreme(data.frame(sleep_duration_h = c(7, 1, 20, NA)), fx$cfg)
  expect_identical(out, c("OK", "Too short (<3h)", "Too long (>12h)", NA))
})

# ---- the step ledger --------------------------------------------------------

test_that("get_step_ledger_wide() has one row per logged step and counts that add up", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  withr::local_dir(withr::local_tempdir())
  df <- as.data.frame(.api_quiet(run_cleaning_chain(fx$dat, cfg = fx$cfg, verbose = FALSE)))

  init_step_ledger()
  expect_equal(nrow(get_step_ledger_wide("data_category")), 0)

  log_step(df,        "7", "all rows",   cfg = fx$cfg, verbose = FALSE)
  log_step(df[1:10, ], "8", "first ten", cfg = fx$cfg, verbose = FALSE)
  w <- get_step_ledger_wide("data_category")

  expect_equal(w$step_id, c("7", "8"))
  expect_equal(w$label, c("all rows", "first ten"))
  cats <- c("clean", "unusual", "reasonable_unusual", "equal_time_ok", "error", "skipped_na")
  expect_true(all(cats %in% names(w)))
  # every row is in exactly one category
  expect_equal(unname(rowSums(w[, cats], na.rm = TRUE)), c(nrow(df), 10))
  expect_equal(w$equal_time_ok[1], 266)

  # another standard pivots with its own categories
  sev <- get_step_ledger_wide("flag_severity")
  expect_true("Clean" %in% names(sev))
  init_step_ledger()
})

test_that("figure12_step_flag_table() does nothing on an empty ledger and writes F15 otherwise", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  withr::local_dir(withr::local_tempdir())
  out <- withr::local_tempdir()

  init_step_ledger()
  res <- .api_quiet(figure12_step_flag_table(cfg = fx$cfg, output_dir = out))
  expect_false(res)
  expect_length(list.files(out), 0)

  df <- as.data.frame(.api_quiet(run_cleaning_chain(fx$dat, cfg = fx$cfg, verbose = FALSE)))
  init_step_ledger()
  log_step(df, "7", "Compute metrics", cfg = fx$cfg, verbose = FALSE)
  res <- .api_quiet(figure12_step_flag_table(cfg = fx$cfg, output_dir = out))
  expect_true(res)
  expect_true(file.exists(file.path(out, "F15.png")))

  # a caller-supplied save function is used instead of writing the file itself
  out2 <- withr::local_tempdir()
  called <- 0
  .api_quiet(figure12_step_flag_table(cfg = fx$cfg, output_dir = out2,
                                      save_png = function(...) called <<- called + 1))
  expect_equal(called, 1)
  init_step_ledger()
})

# ---- the step functions -----------------------------------------------------

test_that("the six step functions, applied in order, equal run_cleaning_chain()", {
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")

  withr::local_dir(withr::local_tempdir())
  chain <- .api_quiet(run_cleaning_chain(fx$dat, cfg = fx$cfg, verbose = FALSE))

  withr::local_dir(withr::local_tempdir())
  x <- new_sleep_diary(fx$dat, step_id = "1", step_label = "Load data", cfg = fx$cfg)
  x <- .api_quiet(step_process_timestamps(x))
  expect_s3_class(x, "sleep_diary")
  expect_equal(x$step$id, "2")
  expect_gt(ncol(x$data), ncol(fx$dat))
  expect_equal(nrow(x$data), nrow(fx$dat))
  n_after_ts <- ncol(x$data)

  x <- .api_quiet(step_process_intervals(x))
  expect_equal(x$step$id, "3")
  expect_gt(ncol(x$data), n_after_ts)

  x <- .api_quiet(step_normalize_sequence(x))
  expect_equal(x$step$id, "4")

  x <- .api_quiet(step_apply_corrections(x, data.frame(), data.frame()))
  expect_equal(x$step$id, "6")
  expect_true("data_category" %in% names(x$data))

  x <- .api_quiet(step_apply_duration_corrections(x))
  expect_equal(x$step$id, "6.5")

  x <- .api_quiet(step_compute_metrics(x))
  expect_equal(x$step$id, "7")
  expect_true(all(c("sol_h", "waso_h", "sleep_duration_h", "sleep_efficiency_pct") %in%
                    names(x$data)))

  # same history and same data as the chain, step for step
  expect_equal(vapply(x$history, function(h) h$id, character(1)),
               c("1", "2", "3", "4", "6", "6.5"))
  expect_equal(as.data.frame(x), as.data.frame(chain))
})

test_that("every step function refuses anything that is not a sleep_diary", {
  d <- data.frame(pid = 1)
  expect_error(step_process_timestamps(d), "sleep_diary")
  expect_error(step_process_intervals(d), "sleep_diary")
  expect_error(step_normalize_sequence(d), "sleep_diary")
  expect_error(step_apply_corrections(d, data.frame(), data.frame()), "sleep_diary")
  expect_error(step_apply_duration_corrections(d), "sleep_diary")
  expect_error(step_compute_metrics(d), "sleep_diary")
})

# ---- the sub-pipelines (slow: run once, on the bundled synthetic data) ------

test_that("run_setup() checks the inputs and returns TRUE without loading anything", {
  skip_on_cran()
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  proj <- withr::local_tempdir()
  res <- .api_quiet(run_setup(config = fx$cfg, project_dir = proj))
  expect_true(res)
  expect_length(list.files(proj, recursive = TRUE), 0)
})

test_that("run_synthetic_demo() and the stages after it work on the bundled data", {
  skip_on_cran()
  fx <- .api_fixture()
  skip_if(is.null(fx), "fixture not found")
  proj <- withr::local_tempdir()
  # The full-size contact sheet (37 figures at 1900 px) can exceed ImageMagick's
  # default memory/disk limits on CI runners; the test only needs the file.
  withr::local_options(sleepcleanr.figure_index_thumb_w = 600L)

  expect_true(.api_quiet(run_synthetic_demo(project_dir = proj, verbose = FALSE)))

  out <- file.path(proj, "output")
  expect_true(file.exists(file.path(out, "cleaned_data_final.csv")))
  final <- utils::read.csv(file.path(out, "cleaned_data_final.csv"))
  expect_equal(nrow(final), nrow(fx$dat))

  res <- pipeline_results()
  expect_equal(nrow(res$corrected_ema_data), nrow(fx$dat))
  expect_s3_class(res$review_verdict, "review_verdict")

  viz <- list.files(proj, "^latest_visualization_synth", full.names = TRUE)
  expect_length(viz, 1)
  expect_true(file.exists(file.path(viz, "figure_index.png")))

  # run_report(): reads the finished run and returns TRUE
  expect_true(.api_quiet(run_report(config = res$pipeline_config, project_dir = proj)))

  # run_figure_index(): rebuilds the contact sheet
  unlink(file.path(viz, "figure_index.png"))
  expect_true(.api_quiet(run_figure_index(viz)))
  expect_true(file.exists(file.path(viz, "figure_index.png")))

  # run_visualization(): regenerates the figures from the cleaned data
  expect_true(.api_quiet(run_visualization(config = res$pipeline_config, project_dir = proj)))
  viz2 <- list.files(proj, "^latest_visualization_synth", full.names = TRUE)
  expect_length(viz2, 1)
  expect_gt(length(list.files(viz2, pattern = "\\.png$", recursive = TRUE)), 10)
})
