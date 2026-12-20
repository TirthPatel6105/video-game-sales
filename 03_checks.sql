-- Additional interview and sensitivity checks
SELECT COUNT(*) AS rows, COUNT(sales_m) AS n, ROUND(SUM(sales_m),2) AS units_m
FROM games WHERE genre='Sports' AND platform='PS2';

SELECT title, platform, sales_m, critic_score FROM games
WHERE title='Grand Theft Auto V' ORDER BY sales_m DESC;

SELECT COUNT(*) AS n, AVG(critic_score) AS mean_score
FROM reported WHERE sales_m>0 AND critic_score IS NOT NULL;

SELECT ROUND(MAX(ABS(sales_m-COALESCE(na_m,0)-COALESCE(jp_m,0)
                           -COALESCE(pal_m,0)-COALESCE(other_m,0))),2) AS max_gap
FROM reported;

WITH ordered AS (
 SELECT genre,sales_m,ROW_NUMBER() OVER (PARTITION BY genre ORDER BY sales_m DESC,row_id) AS rn
 FROM reported
)
SELECT genre,ROUND(100.0*SUM(CASE WHEN rn<=10 THEN sales_m ELSE 0 END)/SUM(sales_m),2) AS top10_pct
FROM ordered WHERE genre IN ('Sports','Shooter') GROUP BY genre;

-- Compare like with like. A minimum sample threshold is illustrative.
WITH grouped AS (
 SELECT platform,release_year,genre,COUNT(*) AS n,AVG(sales_m) AS mean_m
 FROM reported WHERE genre IN ('Sports','Shooter') AND release_year IS NOT NULL
 GROUP BY platform,release_year,genre HAVING COUNT(*)>=10
)
SELECT a.platform,a.release_year,a.n AS sports_n,b.n AS shooter_n,
       ROUND(a.mean_m,3) AS sports_mean_m,ROUND(b.mean_m,3) AS shooter_mean_m
FROM grouped a JOIN grouped b ON a.platform=b.platform AND a.release_year=b.release_year
WHERE a.genre='Sports' AND b.genre='Shooter' ORDER BY a.platform,a.release_year;
