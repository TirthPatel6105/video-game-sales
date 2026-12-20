# Video game sales | Sports vs Shooter

**Power BI · DAX · Python · SQLite**  
[View all three pages](GameSales-Portfolio.pdf) · [Power BI template](GameSales.pbit) · [Source project](GameSales-Source.zip) · [Data notes](method.md)

Which genre deserves a closer look if a publisher cares about both the typical release and the observed share reaching one million units?

**Sports leads on reported volume. Shooter has a higher mean and a larger share of million-unit records. Sports still wins on the median.** The dataset covers a different proportion of each genre, so these are leads for further research.

![Power BI overview of game sales and coverage](page-1.png)

The report compares 64,016 catalogue records. Only 18,922 have reported sales. Each page shows the relevant sample or coverage so that differences in reporting stay visible. The figures above and below come from the exported Power BI report.

## What changes when the metric changes?

| Metric | Sports | Shooter |
|---|---:|---:|
| Catalogue records | 5,586 | 5,410 |
| Records with sales | 2,597 | 1,485 |
| Coverage | 46.49% | 27.45% |
| Reported units (M) | 1,187.51 | 995.50 |
| Mean per reported row (M) | 0.457 | 0.670 |
| Median per reported row (M) | 0.200 | 0.180 |
| Records reaching 1M | 292 | 248 |
| Share reaching 1M | 11.24% | 16.70% |

The ten largest Shooter records contribute 13.65% of reported Shooter volume. The equivalent share in Sports is 6.57%. A few large records have a stronger influence on Shooter's average.

### Does platform mix explain the difference?

I [matched platform and release year](04_matched.sql), requiring at least 10 reported records for each genre in each group. Shooter has a higher average in **34 of 53 groups**. The remaining 19 favour Sports. Changing the minimum to 5 or 20 gives 48 of 79 or 10 of 15 respectively. This check reduces the influence of different platform and year mixes. It leaves missing coverage, budgets and franchises unresolved.

For a publisher seeking large releases, Shooter deserves a closer look. For a typical sales benchmark, Sports has the higher observed median. A budget decision still needs current demand, prices and production costs.

## Regional mix

Role-Playing accounts for 18.98% of reported units in Japan and 5.13% in North America. The denominator is the total for each region. The dataset has 6,726 Japan values and 12,637 North America values. Coverage may contribute to this difference.

![Regional mix and reconciliation](page-2.png)

## Critic scores

Among 4,126 records with sales and scores, Pearson r is 0.281. Median reported sales rise from 0.160M for scores below 6 to 0.945M for scores of 9 or more. Only 21.81% of records with sales have scores. Review coverage, franchise popularity and marketing could all affect the comparison.

![Scores and sales](page-3.png)

## Reproduce the results

1. Obtain the original 14-column `vgchartz-2024.csv` and place it in a local `data` folder. A [possible dataset listing](https://www.kaggle.com/datasets/asaniczka/video-game-sales-2024) is provided for discovery. Check the fingerprint in [the data notes](method.md) for the exact snapshot.
2. From this directory run `py -3.12 build.py` on Windows or `python3 build.py` with Python 3.10 or newer. No third-party packages are required. The build refreshes the local outputs `data/games.sqlite` and `data/games.csv` after validation.
3. Explore [the SQL](02_analysis.sql) in the generated database. The build runs eight queries and checks 16 reference results. See [additional tests](03_checks.sql).
4. Open [GameSales.pbit](GameSales.pbit) in Power BI Desktop. Enter the full path to the **generated** games.csv for GamesPath and load. The template contains 38 measures and three interactive pages. Use the four synchronized dropdowns to explore release years, genres, platforms and publishers. In Desktop use Ctrl+click for the page navigator or click the tabs.
5. Check that the unfiltered overview reads 6,605.91M units, 18,922 reported records, 29.56% coverage and a 0.120M median. [Review the validation notes](report.md).

For source edits, extract GameSales-Source.zip and open the PBIP in the source folder. Change the placeholder GamesPath in Edit parameters, then refresh. The source project deliberately excludes cached data. [DAX definitions](Measures.dax) and [the Power Query transformation](Games.pq) are included for inspection.

## Limits and checks

- One row is one source observation. There are 64,016 rows, of which 18,922 have sales. The reported sum is 6,605.91 million units. It is a sum of source values, subject to possible overlap and incomplete coverage.
- 1,352 numeric zeroes remain in the analysis. Blank sales stay unknown. Excluding all zeroes would raise the observed median from 0.12M to 0.14M.
- There are 61 repeated title/platform keys among reported records. Keeping only the maximum per key would reduce the sum to 6,596.28M. The baseline preserves source records for review.
- Release year groups titles by launch date. No dated transactions are available. All 720 records dated 2021–2024 lack reported sales. No industry trend or current market size is inferred.
- Regional values sum to 6,601.41M. Global totals remain the primary measure. Only 2,222 records have all four regional values.

[Data definitions and assumptions](method.md) · [SQL model](01_model.sql) · [Report checks](report.md)
