CREATE TABLE sales (
    game_id INTEGER PRIMARY KEY REFERENCES games(game_id),
    na_sales REAL NOT NULL CHECK (na_sales >= 0),
    eu_sales REAL NOT NULL CHECK (eu_sales >= 0),
    jp_sales REAL NOT NULL CHECK (jp_sales >= 0),
    other_sales REAL NOT NULL CHECK (other_sales >= 0),
    global_sales REAL NOT NULL CHECK (global_sales >= 0),
    million_seller INTEGER NOT NULL CHECK (million_seller IN (0, 1)
        AND million_seller = (global_sales >= 1))
) STRICT;
