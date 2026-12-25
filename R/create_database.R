# Часть 3. Одна строка CSV описывает игру на конкретной платформе.
library(DBI)
library(RSQLite)

db_file <- "data/database.sqlite"
temporary_file <- "data/temporary.sqlite"
tables <- c("games", "sales", "ratings")

# Набор rush4ratio / Kaggle. Для обычного запуска достаточно локальной копии CSV.
csv_file <- "data/Video_Games_Sales_as_at_22_Dec_2016.csv"
download_data <- function() {
  dir.create("data", showWarnings = FALSE)
  if (!file.exists(csv_file)) {
    url <- "https://www.kaggle.com/api/v1/datasets/download/rush4ratio/video-game-sales-with-ratings"
    archive <- tempfile(fileext = ".zip")
    on.exit(unlink(archive))
    download.file(url, archive, mode = "wb")
    unzip(archive, files = basename(csv_file), exdir = "data")
  }
  # Проверяем, что это исходная выгрузка от 22 декабря 2016 года.
  if (unname(tools::md5sum(csv_file)) != "b0131e36bdd129a2928b807590f27e0b")
    stop("Версия исходного CSV отличается от использованной в работе.")
}

# Например, read_sql("create", "games") читает sql/create/create_games.sql.
read_sql <- function(action, table) {
  path <- file.path("sql", action, paste0(action, "_", table, ".sql"))
  paste(readLines(path, encoding = "UTF-8", warn = FALSE), collapse = "\n")
}

table_info <- function(con, table) {
  dbGetQuery(con, "SELECT * FROM pragma_table_info(?)", params = list(table))
}

table_counts <- function(con) {
  tables <- dbListTables(con)
  counts <- vapply(tables, function(t) {
    dbGetQuery(con, paste("SELECT COUNT(*) FROM", dbQuoteIdentifier(con, t)))[[1]]
  }, numeric(1))
  data.frame(Таблица = tables, Строк = unname(counts))
}

get_text_values <- function(con, table) {
  info <- table_info(con, table)
  fields <- info$name[info$type == "TEXT"]
  values <- lapply(fields, function(field) {
    sql <- paste("SELECT DISTINCT", dbQuoteIdentifier(con, field), "AS value FROM",
                 dbQuoteIdentifier(con, table), "ORDER BY value")
    dbGetQuery(con, sql)$value
  })
  setNames(values, fields)
}

show_schema <- function(con, table, stage) {
  label <- if (stage == "info") "Исходная таблица" else "Итоговая таблица"
  cat("\n", label, " ", table, "\n", sep = "")
  print(table_info(con, table), row.names = FALSE)
}

prepare_raw <- function(path) {
  # Сохраняем исходные маркеры пропусков. N/A и tbd обрабатываются при INSERT.
  df <- read.csv(csv_file, na.strings = character(), encoding = "UTF-8",
                 stringsAsFactors = FALSE, check.names = FALSE)
  df$game_id <- seq_len(nrow(df))
  df$million_seller <- df$Global_Sales >= 1
  blocks <- list(
    games = c("game_id", "Name", "Platform", "Year_of_Release", "Genre", "Publisher", "Developer"),
    sales = c("game_id", "NA_Sales", "EU_Sales", "JP_Sales", "Other_Sales",
              "Global_Sales", "million_seller"),
    ratings = c("game_id", "Critic_Score", "Critic_Count", "User_Score", "User_Count", "Rating")
  )
  con <- dbConnect(SQLite(), path)
  on.exit(dbDisconnect(con))
  values <- list()
  for (table in tables) {
    dbWriteTable(con, table, df[blocks[[table]]], overwrite = TRUE)
    show_schema(con, table, "info")
    values[[table]] <- get_text_values(con, table)
  }
  print(dbListTables(con))
  values
}

create_dictionaries <- function(con, values) {
  # Имена таблиц и столбцов задаются в коде. Сами значения берём из временной БД.
  fields <- c(genres = "Genre", platforms = "Platform", publishers = "Publisher",
              developers = "Developer", age_ratings = "Rating")
  for (dict in names(fields)) {
    col <- fields[[dict]]
    table <- if (dict == "age_ratings") "ratings" else "games"
    dbExecute(con, sprintf(
      "CREATE TABLE %s (value TEXT PRIMARY KEY NOT NULL CHECK (length(trim(value)) > 0)) STRICT", dict))
    dbExecute(con, sprintf(
      "INSERT INTO %s (value)
       SELECT DISTINCT trim(%s) FROM temporary.%s
       WHERE trim(%s) NOT IN ('', 'Unknown', 'N/A')", dict, col, table, col))
    raw <- trimws(values[[table]][[col]])
    stopifnot(setequal(dbReadTable(con, dict)$value, raw[!raw %in% c("", "Unknown", "N/A")]))
  }
}

create_main <- function(path, raw_path, values) {
  con <- dbConnect(SQLite(), path)
  on.exit(dbDisconnect(con))
  stopifnot(dbIsValid(con))
  dbExecute(con, "PRAGMA foreign_keys = ON")
  stopifnot(dbGetQuery(con, "PRAGMA foreign_keys")[[1]] == 1)
  dbExecute(con, "ATTACH DATABASE ? AS temporary",
            params = list(normalizePath(raw_path, winslash = "/")))
  create_dictionaries(con, values)
  for (name in tables) dbExecute(con, read_sql("create", name))

  # Если нарушено хотя бы одно ограничение, отменяем всю загрузку.
  dbBegin(con)
  tryCatch({
    for (table in tables) {
      message("Заполнение ", table)
      dbExecute(con, read_sql("insert", table))
      rows <- dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM main.%s", table))$n
      # Таблица ratings хранит только строки с данными об оценках или возрастной категории.
      expected <- if (table == "ratings") {
        dbGetQuery(con, "SELECT COUNT(*) AS n FROM temporary.ratings
          WHERE Critic_Score IS NOT NULL OR User_Score NOT IN ('','tbd') OR Rating <> ''")$n
      } else dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM temporary.%s", table))$n
      stopifnot(rows == expected, rows > 0)
    }
    dbCommit(con)
  }, error = function(e) {
    dbRollback(con)
    stop(e)
  })
  dbExecute(con, "DETACH DATABASE temporary")
  cat("\nЧисло записей во всех таблицах\n")
  print(table_counts(con), row.names = FALSE)
  stopifnot(dbGetQuery(con, "PRAGMA integrity_check")[[1]] == "ok",
            nrow(dbGetQuery(con, "PRAGMA foreign_key_check")) == 0)
  for (table in tables) show_schema(con, table, "final")
}

build_database <- function() {
  download_data()
  # Перезаписываем результаты только после успешной сборки и проверок.
  raw <- tempfile(tmpdir = "data", fileext = ".sqlite")
  main <- tempfile(tmpdir = "data", fileext = ".sqlite")
  on.exit(unlink(c(raw, main)))
  values <- prepare_raw(raw)
  create_main(main, raw, values)
  stopifnot(file.copy(main, db_file, overwrite = TRUE))
  # Рабочая база raw удаляется через on.exit. Убираем копию от предыдущих запусков.
  if (file.exists(temporary_file) && !file.remove(temporary_file)) {
    warning("Не удалось удалить ", temporary_file, ". Закройте файл и повторите запуск.")
  }
  message("База готова. Проверки целостности и внешних ключей пройдены.")
}

build_database()
