SELECT publisher AS "Издатель", COUNT(*) AS "Записей",
       COUNT(DISTINCT title) AS "Названий"
FROM games
WHERE publisher IS NOT NULL
GROUP BY publisher
HAVING COUNT(DISTINCT title) > 100
ORDER BY "Названий" DESC, publisher;
