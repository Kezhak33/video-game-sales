WITH by_year AS (
    SELECT release_year, SUM(na_sales) AS na, SUM(eu_sales) AS eu
    FROM games JOIN sales USING (game_id)
    WHERE release_year BETWEEN 1980 AND 2016
    GROUP BY release_year
)
SELECT release_year AS "Год", ROUND(na, 2) AS "Северная Америка",
       ROUND(eu, 2) AS "Европа", ROUND(na - eu, 2) AS "Разница"
FROM by_year ORDER BY release_year;
