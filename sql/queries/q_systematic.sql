SELECT global_sales AS "Продажи, млн копий"
FROM sales
WHERE game_id % 10 = 0;
