SELECT COALESCE(genre, 'Нет данных') AS "Жанр", COUNT(*) AS "Записей",
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS "Доля, %"
FROM games
GROUP BY genre
ORDER BY COUNT(*) DESC;
