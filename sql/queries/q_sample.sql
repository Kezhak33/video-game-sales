SELECT r.critic_score AS "Оценка критиков", s.global_sales AS "Продажи, млн копий"
FROM ratings r JOIN sales s USING (game_id)
WHERE r.critic_score IS NOT NULL AND s.global_sales BETWEEN 0 AND 5
ORDER BY RANDOM()
LIMIT 1000;
