WITH grouped AS (
    SELECT genre, SUM(jp_sales) AS jp, SUM(eu_sales) AS eu
    FROM games JOIN sales USING (game_id)
    WHERE genre IS NOT NULL GROUP BY genre
)
SELECT genre AS "Жанр", ROUND(jp, 2) AS "Япония, млн",
       ROUND(100.0 * jp / SUM(jp) OVER (), 2) AS "Япония, %",
       ROUND(eu, 2) AS "Европа, млн",
       ROUND(100.0 * eu / SUM(eu) OVER (), 2) AS "Европа, %"
FROM grouped ORDER BY jp DESC;
