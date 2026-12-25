WITH annual AS (
    SELECT release_year, COUNT(*) AS n FROM games
    WHERE release_year BETWEEN 1999 AND 2016
    GROUP BY release_year
), changes AS (
    SELECT release_year, n, n - LAG(n) OVER (ORDER BY release_year) AS delta
    FROM annual
)
SELECT release_year AS "Год", n AS "Записей", delta AS "Изменение"
FROM changes WHERE release_year >= 2000 ORDER BY release_year;
