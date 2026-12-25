SELECT release_year AS "Год", COUNT(*) AS "Записей"
FROM games
WHERE release_year BETWEEN 1980 AND 2016
GROUP BY release_year
ORDER BY release_year;
