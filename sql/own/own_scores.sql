WITH scored AS (
    SELECT CASE WHEN critic_score < 60 THEN '01 · До 60'
                WHEN critic_score < 70 THEN '02 · 60–69'
                WHEN critic_score < 80 THEN '03 · 70–79'
                WHEN critic_score < 90 THEN '04 · 80–89'
                ELSE '05 · 90–100' END AS band,
           global_sales, million_seller
    FROM ratings JOIN sales USING (game_id)
    WHERE critic_score IS NOT NULL
), ordered AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY band ORDER BY global_sales) AS pos,
           COUNT(*) OVER (PARTITION BY band) AS n
    FROM scored
)
SELECT SUBSTR(band, 6) AS "Баллы", COUNT(*) AS "Записей",
       ROUND(AVG(CASE WHEN pos IN ((n+1)/2, (n+2)/2) THEN global_sales END), 3) AS "Медиана, млн",
       ROUND(100.0 * AVG(million_seller), 2) AS "Доля от 1 млн, %"
FROM ordered GROUP BY band ORDER BY band;
