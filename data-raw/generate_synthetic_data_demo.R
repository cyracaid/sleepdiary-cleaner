# Generate a synthetic sleep EMA diary that the detection rules can act on.
#
# Why a second synthetic file: inst/extdata/synthetic_sleep_data.rds writes the
# awake time and the get-up time as the same value, so almost every night is
# classed `equal_time_ok` and no rule has anything to detect. This file has
# distinct awake and get-up times and a known set of injected mistakes, so the
# detection figures, the review worksheets and the correction steps all have
# something to show. The injected rows are listed in
# synthetic_sleep_data_demo_truth.csv.
#
# Usage (from the package root): Rscript data-raw/generate_synthetic_data_demo.R

out_dir <- if (dir.exists("inst/extdata")) "inst/extdata" else "."

set.seed(20261209)
n_participants <- 20
n_days <- 14

rows <- expand.grid(pid = 1001:(1001 + n_participants - 1), day_num = 1:n_days,
                    stringsAsFactors = FALSE)
rows$row_id <- seq_len(nrow(rows))
n <- nrow(rows)

start_dates <- as.Date("2026-01-01") + sample(0:30, n, replace = TRUE)

# ---- a clean night, built in minutes after 18:00 of the evening before ----
bed_min_abs   <- round(runif(n, 21.5 * 60, 24.5 * 60) / 5) * 5 - 18 * 60  # 21:30-00:30
sol_true      <- round(pmax(0, rnorm(n, 25, 15)))
waso_true     <- round(pmax(0, rnorm(n, 30, 20)))
sleep_min_abs <- bed_min_abs + sol_true
tst_min       <- round(runif(n, 5.5, 8.5) * 60 / 5) * 5
awake_min_abs <- sleep_min_abs + tst_min + waso_true
getup_min_abs <- awake_min_abs + sample(c(5, 10, 15, 20, 25), n, replace = TRUE)

clock <- function(min_abs) {              # minutes after 18:00 -> hour (0-23), minute
  t <- (min_abs + 18 * 60) %% (24 * 60)
  list(h = t %/% 60, m = t %% 60)
}
hhmm <- function(ck) sprintf("%02d:%02d", ifelse(ck$h %% 12 == 0, 12, ck$h %% 12), ck$m)
ampm <- function(ck) ifelse(ck$h >= 12, "PM", "AM")

bed <- clock(bed_min_abs); slp <- clock(sleep_min_abs)
awk <- clock(awake_min_abs); gup <- clock(getup_min_abs)

df <- data.frame(
  pid = rows$pid, day_num = rows$day_num, row_id = rows$row_id, StartDate = start_dates,
  time_bed_am_hhmm = hhmm(bed),   time_bed_am_ampm = ampm(bed),
  time_sleep_am_hhmm = hhmm(slp), time_sleep_am_ampm = ampm(slp),
  time_awake_am_hhmm = hhmm(awk), time_awake_am_ampm = ampm(awk),
  time_getup_am_hhmm = hhmm(gup), time_getup_am_ampm = ampm(gup),
  duration_totalmin_sol_estimate_am  = round(pmax(0, sol_true + rnorm(n, 0, 8))),
  duration_totalmin_waso_estimate_am = round(pmax(0, waso_true + rnorm(n, 0, 12))),
  duration_totalmin_napstoday_PM = NA_real_,
  exercisetoday_PM_totalmin_Light = NA_real_,
  exercisetoday_PM_totalmin_Moderate = NA_real_,
  exercisetoday_PM_totalmin_Vigorous = NA_real_,
  exercisetoday_PM_totalmin_Strength = NA_real_,
  num_waso_estimate_am = sample(0:4, n, replace = TRUE, prob = c(0.1, 0.3, 0.3, 0.2, 0.1)),
  stringsAsFactors = FALSE
)
df$num_waso_am <- df$num_waso_estimate_am
df$duration_totalmin_napstoday_PM[sample(n, round(n * 0.05))] <- 30
df$exercisetoday_PM_totalmin_Light[sample(n, round(n * 0.08))] <- 30
df$caffeinetoday_PM_NumCaffeinatedDrinksSnacks_1 <- sample(c(NA, 0:5), n, TRUE,
  prob = c(0.1, 0.2, 0.3, 0.2, 0.1, 0.05, 0.05))
df$alcoholtoday_PM_NumAlcoholicDrinks_1 <- sample(c(NA, 0:3), n, TRUE,
  prob = c(0.15, 0.5, 0.2, 0.1, 0.05))
df$nicotine_amount_pm_doses <- sample(c(NA, 0:5), n, TRUE,
  prob = c(0.2, 0.4, 0.2, 0.1, 0.05, 0.03, 0.02))
df$cannabis_amount_pm_doses <- sample(c(NA, 0:2), n, TRUE, prob = c(0.3, 0.5, 0.15, 0.05))

# a few nights with no sleep data at all
has_na <- rep(FALSE, n); has_na[sample(n, round(n * 0.04))] <- TRUE
df[has_na, c("time_bed_am_hhmm", "time_sleep_am_hhmm", "time_awake_am_hhmm",
             "time_getup_am_hhmm")] <- NA
df$has_na <- has_na

# ---- inject mistakes, recording each one ----------------------------------
truth <- data.frame(pid = integer(), day_num = integer(), error_type = character())
pool <- which(!has_na & df$time_bed_am_ampm == "PM")        # nights eligible for a bed flip
take <- function(candidates, k) {
  pick <- sample(candidates, k)
  pool_env$used <- c(pool_env$used, pick); pick
}
pool_env <- new.env(); pool_env$used <- integer()
free <- function() setdiff(which(!has_na), pool_env$used)
log_rows <- function(idx, type) {
  truth <<- rbind(truth, data.frame(pid = df$pid[idx], day_num = df$day_num[idx],
                                    error_type = type))
}

i <- take(intersect(free(), which(df$time_bed_am_ampm == "PM")), 8)
df$time_bed_am_ampm[i] <- "AM"; log_rows(i, "bed_ampm_flip")

i <- take(intersect(free(), which(df$time_sleep_am_ampm == "AM")), 5)
df$time_sleep_am_ampm[i] <- "PM"; log_rows(i, "sleep_ampm_flip")

i <- take(free(), 6)
df$time_awake_am_ampm[i] <- "PM"; df$time_getup_am_ampm[i] <- "PM"
log_rows(i, "wake_ampm_flip")

i <- take(free(), 5)                                          # awake and get-up swapped
tmp <- df$time_awake_am_hhmm[i]; df$time_awake_am_hhmm[i] <- df$time_getup_am_hhmm[i]
df$time_getup_am_hhmm[i] <- tmp
log_rows(i, "awake_getup_swapped")

i <- take(free(), 4)                                          # woke 2 h after falling asleep
w <- clock(sleep_min_abs[i] + 120); g <- clock(sleep_min_abs[i] + 130)
df$time_awake_am_hhmm[i] <- hhmm(w); df$time_awake_am_ampm[i] <- ampm(w)
df$time_getup_am_hhmm[i] <- hhmm(g); df$time_getup_am_ampm[i] <- ampm(g)
log_rows(i, "implausibly_short_sleep")

i <- take(free(), 4)                                          # extreme reported SOL
df$duration_totalmin_sol_estimate_am[i] <- sample(130:240, 4)
log_rows(i, "extreme_sol")

truth <- truth[order(truth$pid, truth$day_num), ]

saveRDS(df, file.path(out_dir, "synthetic_sleep_data_demo.rds"))
write.csv(truth, file.path(out_dir, "synthetic_sleep_data_demo_truth.csv"), row.names = FALSE)
cat(sprintf("Wrote %d nights, %d injected mistakes (%s)\n", nrow(df), nrow(truth),
            paste(names(table(truth$error_type)), table(truth$error_type), sep = "=", collapse = ", ")))
