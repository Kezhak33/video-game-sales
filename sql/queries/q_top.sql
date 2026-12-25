SELECT g.title AS "Название", COUNT(DISTINCT g.platform) AS "Платформ",
       ROUND(SUM(s.global_sales), 2) AS "Млн копий"
FROM games g JOIN sales s USING (game_id)
WHERE g.title IS NOT NULL
GROUP BY g.title
ORDER BY SUM(s.global_sales) DESC, g.title
LIMIT 10;
