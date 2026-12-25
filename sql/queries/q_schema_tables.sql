SELECT m.name AS "Название таблицы",
       (SELECT COUNT(*) FROM pragma_table_info(m.name)) AS "Кол-во столбцов",
       (SELECT COUNT(*) FROM pragma_foreign_key_list(m.name)) AS "Внешних ключей"
FROM sqlite_schema AS m
WHERE m.type = 'table' AND m.name NOT LIKE 'sqlite_%'
ORDER BY m.name;
