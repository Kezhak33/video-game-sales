SELECT publisher AS "Издатель", ROUND(SUM(global_sales), 2) AS "Млн копий"
FROM games JOIN sales USING (game_id)
WHERE publisher IS NOT NULL
GROUP BY publisher ORDER BY SUM(global_sales) DESC
LIMIT 10;
