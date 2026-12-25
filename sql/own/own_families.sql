WITH series AS (
    SELECT CASE WHEN platform IN ('PS','PS2','PS3','PS4','PSP','PSV') THEN 'PlayStation'
                WHEN platform IN ('XB','X360','XOne') THEN 'Xbox'
                WHEN platform = 'PC' THEN 'PC' END AS family,
           global_sales
    FROM games JOIN sales USING (game_id)
)
SELECT family AS "Семейство", COUNT(*) AS "Записей",
       ROUND(SUM(global_sales), 2) AS "Млн копий",
       ROUND(AVG(global_sales), 3) AS "В среднем, млн"
FROM series WHERE family IS NOT NULL
GROUP BY family ORDER BY SUM(global_sales) DESC;
