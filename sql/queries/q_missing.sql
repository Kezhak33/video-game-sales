SELECT COUNT(*) AS "Всего", SUM(g.release_year IS NULL) AS "Нет года",
       SUM(r.critic_score IS NULL) AS "Нет оценки критиков",
       SUM(r.user_score IS NULL) AS "Нет оценки игроков",
       SUM(r.age_rating IS NULL) AS "Нет категории"
FROM games g LEFT JOIN ratings r USING (game_id);
