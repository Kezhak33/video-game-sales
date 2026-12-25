CREATE TABLE ratings (
    game_id INTEGER PRIMARY KEY REFERENCES games(game_id),
    critic_score INTEGER CHECK (critic_score BETWEEN 0 AND 100),
    critic_count INTEGER CHECK (critic_count >= 0),
    user_score REAL CHECK (user_score BETWEEN 0 AND 10),
    user_count INTEGER CHECK (user_count >= 0),
    age_rating TEXT REFERENCES age_ratings(value),
    CHECK (critic_score IS NOT NULL OR user_score IS NOT NULL OR age_rating IS NOT NULL)
) STRICT;
