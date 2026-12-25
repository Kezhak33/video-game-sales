library(ggplot2)

# Подписи осей берём из русских псевдонимов SQL.
PlotGG <- function(df, file, title, subtitle, kind, color = "#117b73", bins = 25) {
  numbers <- scales::label_number(big.mark = " ", decimal.mark = ",")
  x <- names(df)[1]
  y <- names(df)[2]
  p <- ggplot(df, aes(x = .data[[x]]))
  if (kind == "scatter") {
    p <- p + geom_point(aes(y = .data[[y]]), size = 1.8, alpha = .45, color = color) +
      scale_y_continuous(labels = numbers) + labs(y = y)
  } else if (kind == "hist") {
    p <- p + geom_histogram(bins = bins, fill = color, colour = "white", linewidth = .35) +
      scale_y_continuous(labels = numbers, expand = expansion(mult = c(0, .06))) +
      labs(y = "Число записей")
    if (file == "systematic") {
      p <- p + scale_x_log10(breaks = c(.01, .03, .1, .3, 1, 3, 10, 30),
                             labels = c("0,01","0,03","0,1","0,3","1","3","10","30"))
    } else p <- p + scale_x_continuous(labels = numbers)
  } else if (kind == "bars") {
    label <- scales::label_number(accuracy = .01, decimal.mark = ",", big.mark = " ")
    p <- ggplot(df, aes(x = .data[[y]], y = reorder(.data[[x]], .data[[y]]))) +
      geom_col(width = .65, fill = color) +
      geom_text(aes(label = label(.data[[y]])), hjust = -.12, size = 4) +
      scale_x_continuous(labels = numbers, expand = expansion(mult = c(0, .25))) +
      labs(x = y, y = NULL)
  } else if (kind == "years") {
    p <- p + geom_col(aes(y = .data[[y]]), fill = color) +
      scale_y_continuous(labels = numbers, expand = expansion(mult = c(0, .06))) +
      labs(y = "Число записей")
  } else if (kind == "trend") {
    long <- data.frame(year = rep(df[[1]], 2), region = rep(names(df)[2:3], each = nrow(df)),
                       copies = c(df[[2]], df[[3]]))
    p <- ggplot(long, aes(year, copies, colour = region, shape = region)) +
      geom_line(linewidth = 1) + geom_point(size = 2.4) +
      scale_color_manual(values = c("#be4b30", "#145a81")) +
      scale_y_continuous(labels = numbers) +
      labs(y = "Продажи, млн копий", colour = NULL, shape = NULL)
  } else stop("Неизвестный тип графика")
  if (kind %in% c("years","trend")) {
    p <- p + scale_x_continuous(breaks = c(1980,1985,1990,1995,2000,2005,2010,2016)) +
      labs(x = "Год выхода")
  }
  p <- p + labs(title = title, subtitle = subtitle) +
    theme_minimal(base_size = 14, base_family = "sans") +
    theme(plot.title.position = "plot",
          plot.title = element_text(size = 21, face = "bold", colour = "#12364b"),
          plot.subtitle = element_text(size = 13, colour = "#455e70", margin = margin(6,0,15,0)),
          plot.margin = margin(18,24,16,18),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = "#dfe8eb"),
          axis.text = element_text(colour = "#334f61"),
          axis.title = element_text(colour = "#19384e", size = 13),
          legend.position = "bottom")
  ggsave(file.path(plots_dir, paste0(file, ".png")), p, device = "png",
         type = "cairo", width = 10, height = if (nrow(df) > 8 && kind == "bars") 6.8 else 5.7, dpi = 180, bg = "white")
  invisible(p)
}
