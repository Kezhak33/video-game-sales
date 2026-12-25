SELECT 'games' AS "Таблица", COUNT(*) AS "Строк" FROM games
UNION ALL SELECT 'sales', COUNT(*) FROM sales
UNION ALL SELECT 'ratings', COUNT(*) FROM ratings;
