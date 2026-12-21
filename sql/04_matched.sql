-- Vary the minimum number of records required in BOTH genres.
WITH grouped AS (
 SELECT platform,release_year,genre,COUNT(*) AS n,AVG(sales_m) AS mean_m
 FROM reported WHERE genre IN ('Sports','Shooter') AND release_year IS NOT NULL
 GROUP BY platform,release_year,genre
), matched AS (
 SELECT a.platform,a.release_year,a.n AS sports_n,b.n AS shooter_n,
        a.mean_m AS sports_mean,b.mean_m AS shooter_mean
 FROM grouped a JOIN grouped b ON a.platform=b.platform AND a.release_year=b.release_year
 WHERE a.genre='Sports' AND b.genre='Shooter'
), limits(min_n) AS (VALUES (5),(10),(15),(20))
SELECT min_n,COUNT(*) AS matched_groups,
       SUM(shooter_mean>sports_mean) AS shooter_leads,
       SUM(sports_mean>shooter_mean) AS sports_leads,
       ROUND(AVG(sports_mean),3) AS sports_avg_m,
       ROUND(AVG(shooter_mean),3) AS shooter_avg_m
FROM matched CROSS JOIN limits WHERE sports_n>=min_n AND shooter_n>=min_n
GROUP BY min_n ORDER BY min_n;
