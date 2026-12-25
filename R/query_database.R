# Часть 4. Все запросы выполняются с доступом только для чтения.
library(DBI)
library(RSQLite)
source("R/plot_gg.r", encoding = "UTF-8")

db_file <- "data/database.sqlite"
plots_dir <- "plots"
dir.create(plots_dir, recursive = TRUE, showWarnings = FALSE)

run_sql <- function(con, filename) {
  folder <- if (startsWith(filename, "own_")) "own" else "queries"
  path <- file.path("sql", folder, paste0(filename, ".sql"))
  sql <- paste(readLines(path, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  dbGetQuery(con, sql)
}

print_result <- function(title, df) {
  cat("\n--- ", title, " (строк: ", nrow(df), ") ---\n", sep = "")
  if (nrow(df) <= 50 || isTRUE(getOption("games.print_all"))) {
    print(df, row.names = FALSE, max = length(df) * nrow(df) + 1L)
  } else {
    cat("Первые 10 строк\n")
    print(head(df, 10), row.names = FALSE)
    cat("Сводка по всей выборке\n")
    print(summary(df))
  }
}

analyse <- function() {
  con <- dbConnect(SQLite(), db_file, flags = RSQLite::SQLITE_RO)
  on.exit(dbDisconnect(con))
  dbExecute(con, "PRAGMA query_only = ON")
  stopifnot(dbGetQuery(con, "PRAGMA query_only")[[1]] == 1)
  probe <- tryCatch(dbExecute(con, "CREATE TABLE _probe (x INTEGER)"),
                    error = function(e) conditionMessage(e))
  stopifnot(is.character(probe), grepl("readonly", probe, fixed = TRUE))
  message("Запись заблокирована SQLite. ", probe)

  # Сначала выполняем каждый запрос один раз. Таблицы и графики используют те же данные.
  titles <- c(
    q_schema_tables = "Таблицы и внешние ключи",
    q_counts = "Число строк в основных таблицах",
    q_sample = "Оценка критиков и продажи в случайной выборке",
    q_top = "Десять самых продаваемых названий",
    q_systematic = "Продажи в каждой десятой записи",
    q_publishers = "Издатели с более чем 100 названиями",
    q_genres = "Доли жанров в каталоге",
    q_missing = "Пропуски в исходных данных",
    q_distribution = "Продажи до двух миллионов копий",
    q_years = "Число записей по годам выхода",
    q_platforms = "Продажи по платформам",
    q_agreement = "Оценки критиков и игроков по шкале от 0 до 100",
    q_regions = "Продажи в Северной Америке и Европе по году выхода",
    q_change = "Изменение числа записей по сравнению с предыдущим годом",
    own_scores = "Продажи и баллы критиков",
    own_markets = "Продажи по жанрам в Японии и Европе",
    own_leaders = "Издатели с наибольшими продажами",
    own_families = "Сравнение семейств игровых платформ",
    own_users = "Пользовательские оценки"
  )
  answers <- list()
  for (id in names(titles)) {
    df <- run_sql(con, id)
    print_result(paste0(id, ".sql — ", titles[[id]]), df)
    answers[[sub("^q_", "", id)]] <- df
  }

  # Графики сохраняются в plots в формате PNG.
  counts <- answers$counts
  sample <- answers$sample
  stopifnot(nrow(sample) == 1000)
  PlotGG(sample, "sample", "Оценка критиков и продажи",
         "1 000 случайных записей с известной оценкой и продажами до 5 млн копий", "scatter")
  systematic <- answers$systematic
  stopifnot(nrow(systematic) == counts[[2]][1] %/% 10)
  PlotGG(systematic, "systematic", "Продажи в систематической выборке",
         "Каждая десятая запись исходного файла • Логарифмическая шкала продаж", "hist")

  genres <- answers$genres
  PlotGG(genres[c(1,3)], "genres", "Частота жанров в каталоге",
         "Доли рассчитаны от всех 16 719 записей, включая версии для разных платформ", "bars")
  PlotGG(answers$distribution, "distribution", "Распределение мировых продаж",
         "Записи с продажами до 2 млн копий включительно", "hist", "#bd512d", 40)
  PlotGG(answers$years, "years", "Количество записей по годам выхода",
         "1980–2016 гг. • Платформенные версии учитываются отдельно", "years", "#316a91")

  PlotGG(answers$regions, "regions", "Продажи игр в двух регионах",
         "Суммарные продажи версий, вышедших в указанном году", "trend")

  scores <- answers$own_scores
  PlotGG(scores[c(1,4)], "own_scores", "Как часто продажи достигают миллиона?",
         "Доля записей с продажами от 1 млн копий в каждой группе оценок критиков", "bars")
  leaders <- answers$own_leaders
  PlotGG(leaders, "own_leaders", "Десять крупнейших издателей по продажам",
         "Мировые продажи в миллионах копий по данным каталога", "bars", "#316a91")
  families <- answers$own_families
  PlotGG(families[c(1,3)], "own_families", "Продажи игр на PlayStation, Xbox и PC",
         "Выбранные семейства платформ за все годы каталога", "bars", "#316a91")
  PlotGG(answers$own_users, "own_users", "Распределение пользовательских оценок",
         "Шкала от 0 до 10 • Записи без числовой оценки исключены", "hist", "#bd512d", 25)
  message("Выполнены 14 учебных и 5 самостоятельных запросов.")
}

analyse()
