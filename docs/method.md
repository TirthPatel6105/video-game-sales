# Source and measurement notes

Input file `vgchartz-2024.csv` • 8,191,622 bytes • UTF-8 • 64,016 records • 14 fields

SHA-256 `57b8691bd1e6053c175b2481d4300ff88a4dff7f8b047a650c912d70fa9eadab`

The local extract is attributed to VGChartz by its filename and fields. Its original download URL and redistribution terms were not supplied. The unit convention of millions follows the original report. The private PBIX contains imported records and a local refresh path. The standalone CSV files and SQLite database are excluded. Check redistribution rights and remove personal paths before sharing the report publicly.

| Field | Meaning and treatment |
|---|---|
| row_id | File-order index starting at 1. Stable only for this ordering. |
| title | Source title label. Multiple platforms can share one name. |
| console → platform | Source platform label. Includes 1,138 records labelled All, none with total sales. |
| genre, developer, publisher | Source labels. Separate imprints stay separate. No historical corporate consolidation. |
| release_date, release_year | ISO date and derived year. Missing dates remain null. |
| total_sales → sales_m | Reported units in millions, used for volume, mean and median. |
| na_sales, jp_sales, pal_sales, other_sales | Regional units in millions, named na_m, jp_m, pal_m and other_m. Preserve the original PAL category. |
| critic_score | Source score on a ten-point scale. No imputation. |
| score_band, band_order | Lower bound inclusive, upper bound exclusive, with 10 included in the last rated band. |
| sales_key_count | Number of sales-bearing rows sharing an exact title and platform across the snapshot. |
| img, last_update | Available only in the raw SQL table. Neither enters the analysis. |

## Populations

The catalogue includes all rows. Reported rows require a numeric total including recorded 0.00. Paired rows require both a numeric total and a numeric score. Missing values stay NULL. Rounded zeroes may conceal small sales. There are 6,678 scored records in the full file, including 2,552 without sales.

## Sensitivity

No exact full-row duplicates were found. The 123 flagged sales records span 61 repeated title/platform keys. Excluding all 123 yields 6,576.61M. Retaining the maximum per key yields 6,596.28M. Neither scenario establishes the true figure. For example, two Hot Shots Golf records on PS share a date but have different sales. A reliable product ID or publisher confirmation would resolve these cases.

The four regional fields often have missing values. The sum of available regional values differs from total sales by at most 0.02M per sales record. Rounding is plausible, but the file cannot distinguish rounding from omitted regional values. A coalesced sum is used only for this diagnostic.

## Statistical interpretation

Pearson r is the sum of paired centered products divided by the square root of the product of the two centered sums of squares. It is undefined with constant inputs. It measures linear association and is sensitive to outliers. A score is available for a selected subset, so avoid causal language. A title may appear on multiple platforms and those observations may be related.
