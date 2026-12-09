# Sync Human Review Status

Read manual_metric_review_acceptances.csv and auto-sync
review_resolution / resolved_at / resolved_by based on human review
traces

## Arguments

- csv_path:

  Path to CSV file

- overwrite:

  Whether to overwrite existing fields (default TRUE)

## Value

Updated data.frame (returned invisibly)

## Examples

``` r
f <- tempfile(fileext = ".csv")
write.csv(data.frame(pid = c(1, 2),
                     human_metric_review_note = c("checked against the paper diary", ""),
                     review_resolution = NA_character_,
                     resolved_at = NA_character_,
                     resolved_by = NA_character_), f, row.names = FALSE)
synced <- sync_human_review_status(f)
#> [INFO] Synced 2 rows: 0 corrected, 1 flagged, 1 legacy
synced[, c("pid", "review_resolution")]
#> # A tibble: 2 × 2
#>     pid review_resolution 
#>   <dbl> <chr>             
#> 1     1 flagged_unresolved
#> 2     2 legacy            
```
