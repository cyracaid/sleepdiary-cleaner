# Check quoted in the "Existing software" section: three ordering rules declared in
# validate, applied to the bundled demo diary after the obvious parsing (all four
# times on the date of the diary entry). Needs: sleepcleanr, validate.
library(sleepcleanr); library(validate)
raw <- readRDS(system.file("extdata", "synthetic_sleep_data_demo.rds", package = "sleepcleanr"))
truth <- read.csv(system.file("extdata", "synthetic_sleep_data_demo_truth.csv", package = "sleepcleanr"))
tm <- function(h, a) as.POSIXct(paste(as.character(raw$StartDate), h, a),
                                format = "%Y-%m-%d %I:%M %p", tz = "UTC")
raw$bed   <- tm(raw$time_bed_am_hhmm,   raw$time_bed_am_ampm)
raw$sleep <- tm(raw$time_sleep_am_hhmm, raw$time_sleep_am_ampm)
raw$awake <- tm(raw$time_awake_am_hhmm, raw$time_awake_am_ampm)
raw$getup <- tm(raw$time_getup_am_hhmm, raw$time_getup_am_ampm)
cf <- confront(raw, validator(bed <= sleep, sleep <= awake, awake <= getup))
viol <- rowSums(!as.data.frame(values(cf)), na.rm = TRUE) > 0
key <- paste(raw$pid, raw$day_num); tk <- paste(truth$pid, truth$day_num)
cat("nights", nrow(raw), "| failing any rule", sum(viol),
    "| injected among them", sum(key[viol] %in% tk),
    "| correct nights among them", sum(!key[viol] %in% tk),
    "| injected not failing", sum(!tk %in% key[viol]), "\n")
