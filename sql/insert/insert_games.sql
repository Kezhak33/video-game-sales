INSERT INTO games (game_id, title, platform, release_year, genre, publisher, developer)
SELECT game_id, NULLIF(trim(Name), ''), trim(Platform),
       NULLIF(NULLIF(Year_of_Release, 'N/A'), ''), NULLIF(trim(Genre), ''),
       CASE WHEN trim(Publisher) NOT IN ('', 'Unknown', 'N/A') THEN trim(Publisher) END,
       NULLIF(trim(Developer), '')
FROM temporary.games;
