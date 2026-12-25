WITH cleaned AS (
    SELECT game_id, Critic_Score, Critic_Count,
           NULLIF(NULLIF(trim(User_Score), 'tbd'), '') AS score,
           User_Count, NULLIF(trim(Rating), '') AS age
    FROM temporary.ratings
)
INSERT INTO ratings (game_id, critic_score, critic_count, user_score, user_count, age_rating)
SELECT game_id, Critic_Score, Critic_Count, score, User_Count, age
FROM cleaned
WHERE Critic_Score IS NOT NULL OR score IS NOT NULL OR age IS NOT NULL;
