-- One input row stays one row. The key identifies a record in this file order.
CREATE VIEW games AS
WITH labelled AS (
  SELECT row_id, title, console AS platform, genre, publisher, developer,
         release_date, CAST(substr(release_date,1,4) AS INTEGER) AS release_year,
         total_sales AS sales_m, na_sales AS na_m, jp_sales AS jp_m,
         pal_sales AS pal_m, other_sales AS other_m, critic_score,
         COUNT(total_sales) OVER (PARTITION BY title, console) AS sales_key_count
  FROM raw
)
SELECT *,
  CASE WHEN critic_score IS NULL THEN 'Unrated'
       WHEN critic_score < 6 THEN 'Below 6'
       WHEN critic_score < 7 THEN '6 to <7'
       WHEN critic_score < 8 THEN '7 to <8'
       WHEN critic_score < 9 THEN '8 to <9'
       ELSE '9 to 10' END AS score_band,
  CASE WHEN critic_score IS NULL THEN 6 WHEN critic_score < 6 THEN 1
       WHEN critic_score < 7 THEN 2 WHEN critic_score < 8 THEN 3
       WHEN critic_score < 9 THEN 4 ELSE 5 END AS band_order
FROM labelled;

CREATE VIEW reported AS SELECT * FROM games WHERE sales_m IS NOT NULL;
CREATE VIEW paired AS SELECT * FROM reported WHERE critic_score IS NOT NULL;
