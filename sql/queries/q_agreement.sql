SELECT g.genre AS "Жанр", COUNT(*) AS "Пар оценок",
       ROUND(AVG(r.critic_score), 2) AS "Критики",
       ROUND(AVG(10 * r.user_score), 2) AS "Игроки",
       ROUND(AVG(ABS(r.critic_score - 10 * r.user_score)), 2) AS "Средний модуль разницы"
FROM games g JOIN ratings r USING (game_id)
WHERE r.critic_score IS NOT NULL AND r.user_score IS NOT NULL
GROUP BY g.genre
ORDER BY "Средний модуль разницы" DESC;
