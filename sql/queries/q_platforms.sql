SELECT g.platform AS "Платформа", COUNT(*) AS "Записей",
       ROUND(SUM(s.global_sales), 2) AS "Млн копий",
       SUM(s.million_seller) AS "От 1 млн"
FROM games g JOIN sales s USING (game_id)
GROUP BY g.platform
ORDER BY SUM(s.global_sales) DESC;
