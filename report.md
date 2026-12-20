# Report checks and interpretation

The input is a snapshot of game listings. Sales are reported in millions of units. Each of the three report pages supports the same filters. The PDF shows the initial state. Scroll in the interactive tables for the remaining categories.

| Check | Expected result |
|---|---|
| All | 64,016 catalogue rows, 18,922 reported, 1,352 recorded zeroes |
| Action | 2,839 sales records, 1,125.89M units, 733 records paired with scores |
| Sports and PS2 | 405 sales records and 266.38M units |
| Year 2024 | 22 listings with no sales figures. Volume stays blank. |
| Regions | 6,601.41M regional units, 4.50M difference from reported total |
| Critic scores | 4,126 pairs, Pearson r of 0.281 and 0.300M median |
| Matched SQL comparison | 34 of 53 eligible platform-year groups favour Shooter on mean sales |

The overview, regional totals and score measures were inspected in Power BI Desktop. Applying Action on the score page and navigating to Overview verified filter synchronization. The Python script checks 16 results against the reference snapshot. Other conditions above are SQL reference cases.

## What the filters mean

Selecting one genre makes its mix 100% of each populated region because each measure uses ALLSELECTED on genre. Clear genre to compare against the full set. Colour and row labels distinguish groups. The Power BI scatter uses row_id for each point. Rounded values can overlap and the chart can sample marks. Pearson uses every valid pair in the filter context.

## Matched comparison

The SQL groups by platform, release year and genre, then joins the two genres on platform and year. Each eligible pair of groups gets one vote. The sample minimum is a sensitivity parameter. No causal inference is implied.

| Minimum reported per genre | Comparable groups | Shooter higher | Sports higher |
|---:|---:|---:|---:|
| 5 | 79 | 48 | 31 |
| 10 | 53 | 34 | 19 |
| 15 | 27 | 17 | 10 |
| 20 | 15 | 10 | 5 |
