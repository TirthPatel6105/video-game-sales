-- Run each query independently in the generated SQLite database.
-- 1. How much does our evidence cover?
SELECT COUNT(*) AS catalogue, COUNT(sales_m) AS reported, COUNT(critic_score) AS scored,
       COUNT(CASE WHEN sales_m IS NOT NULL THEN critic_score END) AS paired,
       ROUND(100.0 * COUNT(sales_m)/COUNT(*),2) AS coverage_pct
FROM games;

-- 2. Mean, median and large releases. COUNT(column) excludes NULL, includes zero.
WITH ordered AS (
  SELECT genre, sales_m, ROW_NUMBER() OVER (PARTITION BY genre ORDER BY sales_m,row_id) AS pos,
         COUNT(*) OVER (PARTITION BY genre) AS n
  FROM reported
)
SELECT genre, COUNT(*) AS records, ROUND(SUM(sales_m),2) AS sales_m,
       ROUND(AVG(sales_m),3) AS mean_m,
       ROUND(AVG(CASE WHEN pos IN ((n+1)/2,(n+2)/2) THEN sales_m END),3) AS median_m,
       ROUND(100.0*AVG(sales_m>=1),2) AS million_pct
FROM ordered GROUP BY genre ORDER BY sales_m DESC;

-- 3. Keep ties at the third rank. Platform versions with identical title labels are combined.
WITH titles AS (
  SELECT genre, title, ROUND(SUM(sales_m),2) AS units_m
  FROM reported GROUP BY genre,title
), ranked AS (
  SELECT *, DENSE_RANK() OVER (PARTITION BY genre ORDER BY units_m DESC) AS place
  FROM titles
)
SELECT * FROM ranked WHERE place<=3 ORDER BY genre,place,title;

-- 4. A separate denominator for each region. Keep PAL as supplied.
SELECT genre, COUNT(na_m) AS na_n, ROUND(SUM(na_m),2) AS na_units,
       ROUND(100*SUM(na_m)/SUM(SUM(na_m)) OVER (),2) AS na_share_pct,
       COUNT(jp_m) AS jp_n, ROUND(SUM(jp_m),2) AS jp_units,
       ROUND(100*SUM(jp_m)/SUM(SUM(jp_m)) OVER (),2) AS jp_share_pct
FROM reported GROUP BY genre ORDER BY jp_units DESC;

-- 5. Count releases with usable data by year. These are release cohorts.
SELECT release_year, COUNT(*) AS catalogue, COUNT(sales_m) AS reported,
       ROUND(SUM(sales_m),2) AS units_m,
       ROUND(100.0*COUNT(sales_m)/COUNT(*),2) AS coverage_pct
FROM games GROUP BY release_year ORDER BY release_year;

-- 6. Is the reported volume sensitive to ambiguous keys?
WITH keys AS (
  SELECT title,platform,COUNT(*) AS n,SUM(sales_m) AS all_m,MAX(sales_m) AS largest_m
  FROM reported GROUP BY title,platform
)
SELECT SUM(n-1) AS extra_rows,SUM(CASE WHEN n>1 THEN n ELSE 0 END) AS flagged,
       ROUND(SUM(all_m),2) AS baseline_m,ROUND(SUM(largest_m),2) AS keep_max_m,
       ROUND(SUM(CASE WHEN n=1 THEN all_m END),2) AS exclude_flagged_m FROM keys;

-- 7. Correlation using centered differences. One matched sample for all terms.
WITH t AS (
  SELECT critic_score-AVG(critic_score) OVER () AS x,
         sales_m-AVG(sales_m) OVER () AS y FROM paired
)
SELECT COUNT(*) AS n,SUM(x*y) AS numerator,SUM(x*x) AS xx,SUM(y*y) AS yy
FROM t;
-- r = numerator / sqrt(xx * yy). Computed in Python for SQLite builds without sqrt.

-- 8. Review suspect rows without deleting them.
SELECT title,platform,release_date,publisher,sales_m,row_id
FROM reported WHERE sales_key_count>1 ORDER BY title,platform,row_id;
