# Generate a contact sheet (figure_index.png) from a run's diagnostic figures
# 
# Usage: generate_figure_index("path/to/viz_output")
#        or run_figure_index("path/to/viz_output") from the R console

generate_figure_index <- function(viz_dir) {
  if (!dir.exists(viz_dir)) {
    stop("Visualization directory not found: ", viz_dir)
  }
  if (!requireNamespace("magick", quietly = TRUE)) {
    stop("Package 'magick' is required to build the figure index. ",
         "Install with: install.packages('magick')", call. = FALSE)
  }
  
  out_path <- file.path(viz_dir, "figure_index.png")
  # Release the thumbnails and the sheet when done; magick keeps them until
  # the next garbage collection, which a second call in one session may not get.
  on.exit(gc(FALSE), add = TRUE)
  
  # Registry: (path, tier, caption)
  reg <- rbind(
    c("pipeline_cleaning/F01.png",       1, "Pipeline flow"),
    c("pipeline_cleaning/F02.png", 1, "Sleep duration (post-correction)"),
    c("pipeline_cleaning/F03.png",      1, "Flag composition"),
    c("pipeline_cleaning/F04.png",        1, "Extreme sleep duration"),
    c("pipeline_cleaning/F05.png",     1, "Which quality issues co-occur"),
    c("pipeline_cleaning/F15.png",              1, "Per-step flag ledger"),
    c("pipeline_cleaning/F06.png",   1, "Error category distribution"),
    c("pipeline_cleaning/F07.png",      2, "Adjacent timestamp gap distribution (raw)"),
    c("pipeline_cleaning/F08.png",   2, "Detection outcomes heatmap"),
    c("pipeline_cleaning/F16.png",     2, "Participants worth a second look"),
    c("pipeline_cleaning/F10.png", 1, "Pre-correction duration (for before/after comparison)"),
    c("pipeline_cleaning/F11.png",                1, "Timing of flagged temporal patterns (not a defect count -- most were kept unchanged)"),
    c("pipeline_cleaning/F12.png",         1, "Most frequent specific error patterns"),
    c("pipeline_cleaning/F13.png",        1, "Top participants by flag rate"),
    c("pipeline_cleaning/F14.png",       1, "Auto-detected issues dashboard"),
    c("pipeline_cleaning/F17.png",       1, "Out-of-order nights by mechanism"),
    c("pipeline_cleaning/F18.png",       1, "SOL/WASO clock-time rule outcomes"),
    c("pipeline_cleaning/F19.png",       1, "SOL clock-like entries vs own times"),
    c("pipeline_cleaning/F20.png",       1, "Reversal forms in a synthetic test: share put back to the true value"),
    c("pipeline_cleaning/F21.png",       1, "Out-of-order nights in this study, before and after corrections"),
    c("research_ready/F22.png",                3, "Correction impact (delta lollipops + scatter)"),
    c("research_ready/F23.png",    3, "Key sleep-variable distributions"),
    c("research_ready/F24.png",      3, "TST distribution"),
    c("research_ready/F25.png",    3, "TST vs Time in Bed"),
    c("research_ready/F26.png",           3, "SOL vs TST"),
    c("research_ready/F27.png",      3, "Variability of sleep variables"),
    c("research_ready/F28.png",    3, "Circadian timing"),
    c("research_ready/F35.png",3, "Weekday vs weekend regularity"),
    c("research_ready/F36.png", 3, "Time in bed in five parts"),
    c("research_ready/F37.png",3, "Sleep metrics correlation matrix"),
    c("research_ready/F29.png",              3, "Correction direction vs SOL"),
    c("research_ready/F30.png",            3, "WASO by number of awakenings"),
    c("research_ready/F31.png",       3, "Substance-use data coverage"),
    c("research_ready/F32.png",       3, "Substance-use distributions"),
    c("research_ready/F33.png",             3, "Caffeine consumption"),
    c("research_ready/F34.png",              3, "Alcohol consumption")
  )
  
  reg <- data.frame(file = reg[, 1], tier = as.integer(reg[, 2]),
                    caption = reg[, 3], stringsAsFactors = FALSE)
  
  tier_titles <- c("TIER 1 — 60-Second Quality Check",
                   "TIER 2 — Diagnose What / Where / Who",
                   "TIER 3 — Research Outputs")
  
  # RESOLUTION FIX (2026-09-29): 1000px thumbnails halved each source figure
  # (2100px wide) and made the contact sheet unreadable ("糊"). Full width
  # keeps nearly all source resolution; the sheet simply grows.
  thumb_w   <- getOption("sleepcleanr.figure_index_thumb_w", 1900L)
  cols      <- 2L
  pad       <- 18L
  cap_h     <- 90L
  hdr_h     <- 100L
  bg        <- "white"
  
  make_thumb <- function(path, caption) {
    full <- file.path(viz_dir, path)
    if (!file.exists(full)) return(NULL)
    tryCatch({
      img <- magick::image_read(full)
      img <- magick::image_resize(img, paste0(thumb_w, "x"))
      img <- magick::image_border(img, "gray80", "1x1")
      label <- paste0(sub("\\.png$", "", basename(path)), "  — ", caption)
      th <- magick::image_blank(magick::image_info(img)$width, cap_h, "gray95")
      th <- magick::image_annotate(th, label, gravity = "west", location = "+8+0",
                           size = 40, color = "gray20", weight = 400)
      magick::image_append(c(img, th), stack = TRUE)
    }, error = function(e) {
      cat("[WARNING] Failed to process", path, ":", conditionMessage(e), "\n")
      NULL
    })
  }
  
  row_strip <- function(imgs) {
    if (length(imgs) == 0) return(NULL)
    tryCatch({
      h <- max(vapply(imgs, function(i) magick::image_info(i)$height, integer(1)))
      # Centre shorter tiles on a light matte so a short figure (e.g. A1) next
      # to a tall one does not look like a blank half-figure.
      imgs <- lapply(imgs, function(i) magick::image_extent(i, paste0(magick::image_info(i)$width, "x", h),
                                                    gravity = "center", color = "gray97"))
      magick::image_append(do.call(c, imgs), stack = FALSE)
    }, error = function(e) {
      cat("[WARNING] row_strip failed:", conditionMessage(e), "\n")
      NULL
    })
  }
  
  header_bar <- function(text, width) {
    h <- magick::image_blank(width, hdr_h, "gray20")
    h <- magick::image_annotate(h, text, gravity = "west", location = "+14+0",
                    size = 52, color = "white", weight = 700)
  }
  
  blocks <- list()
  for (t in 1:3) {
    sub <- reg[reg$tier == t, ]
    if (nrow(sub) == 0) next
    thumbs <- Filter(Negate(is.null), Map(make_thumb, sub$file, sub$caption))
    if (length(thumbs) == 0) next
    rows <- list()
    for (start in seq(1, length(thumbs), by = cols)) {
      chunk <- thumbs[start:min(start + cols - 1, length(thumbs))]
      # An odd number of figures leaves the last row's second cell empty, which
      # reads as a figure that failed to draw; say so in the cell instead.
      if (length(chunk) < cols) {
        w <- magick::image_info(chunk[[1]])$width
        filler <- magick::image_blank(w, 300L, "gray97")
        filler <- magick::image_annotate(filler, "(no more figures in this tier)",
                                         gravity = "center", size = 44, color = "gray55")
        chunk <- c(chunk, list(filler))
      }
      row <- row_strip(chunk)
      if (!is.null(row)) rows[[length(rows) + 1]] <- row
    }
    if (length(rows) == 0) next
    full_w <- max(vapply(rows, function(r) magick::image_info(r)$width, integer(1)))
    rows <- lapply(rows, function(r) magick::image_extent(r, paste0(full_w, "x", magick::image_info(r)$height),
                                                  gravity = "northwest", color = bg))
    body <- magick::image_append(do.call(c, rows), stack = TRUE)
    hdr  <- header_bar(tier_titles[t], full_w)
    blocks[[length(blocks) + 1]] <- magick::image_append(c(hdr, body), stack = TRUE)
  }
  
  if (length(blocks) == 0) {
    cat("[ERROR] No valid figures found in", viz_dir, "\n")
    return(invisible(FALSE))
  }

  # Figures not generated this run (2026-09-17): if sleep_visualization.R
  # wrote a figures_not_generated.csv (its end-of-script catalog check),
  # render it as a red-header/orange-strip footer block on the contact sheet
  # itself, so a missing figure's reason is visible right in the summary
  # index, not just in console output.
  missing_csv <- file.path(viz_dir, "figures_not_generated.csv")
  if (file.exists(missing_csv)) {
    missing_df <- tryCatch(utils::read.csv(missing_csv, stringsAsFactors = FALSE),
                            error = function(e) NULL)
    if (!is.null(missing_df) && nrow(missing_df) > 0) {
      full_w_guess <- thumb_w * cols
      hdr_missing <- magick::image_blank(full_w_guess, hdr_h, "#D32F2F")
      hdr_missing <- magick::image_annotate(
        hdr_missing, sprintf("%d FIGURE(S) NOT GENERATED THIS RUN", nrow(missing_df)),
        gravity = "west", location = "+14+0", size = 52, color = "white", weight = 700)
      strip_rows <- lapply(seq_len(nrow(missing_df)), function(i) {
        label <- sprintf("%s  —  %s", basename(missing_df$file[i]), missing_df$reason[i])
        s <- magick::image_blank(full_w_guess, cap_h, "#FFF3E0")
        magick::image_annotate(s, label, gravity = "west", location = "+8+0",
                                size = 34, color = "#5D4037", weight = 400)
      })
      missing_body <- magick::image_append(do.call(c, strip_rows), stack = TRUE)
      # Put this block FIRST: at the bottom of a 20,000+ px sheet nobody saw it.
      blocks <- c(list(magick::image_append(c(hdr_missing, missing_body), stack = TRUE)), blocks)
      cat(sprintf("  (%d figure(s) not generated this run -- listed on the contact sheet)\n", nrow(missing_df)))
    }
  }

  full_w <- max(vapply(blocks, function(b) magick::image_info(b)$width, integer(1)))
  blocks <- lapply(blocks, function(b) magick::image_extent(b, paste0(full_w, "x", magick::image_info(b)$height),
                                                    gravity = "northwest", color = bg))
  sheet <- magick::image_append(do.call(c, blocks), stack = TRUE)
  sheet <- magick::image_border(sheet, bg, paste0(pad, "x", pad))
  
  magick::image_write(sheet, out_path, format = "png")
  cat(sprintf("✓ Figure index written to: %s  (%d figures)\n", out_path, nrow(reg)))
  invisible(TRUE)
}

if (interactive()) {
  cat("make_figure_index.R sourced: call generate_figure_index(<viz_dir>) to build the contact sheet\n")
}
