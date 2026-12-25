CREATE TABLE games (
    game_id INTEGER PRIMARY KEY,
    title TEXT CHECK (length(trim(title)) > 0),
    platform TEXT NOT NULL REFERENCES platforms(value),
    release_year INTEGER CHECK (release_year BETWEEN 1970 AND 2100),
    genre TEXT REFERENCES genres(value),
    publisher TEXT REFERENCES publishers(value),
    developer TEXT REFERENCES developers(value)
) STRICT;
