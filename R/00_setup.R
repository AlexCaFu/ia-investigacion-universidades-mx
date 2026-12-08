# Configuración común -------------------------------------------------------
invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({
  library(jsonlite); library(xml2); library(ggplot2); library(scales); library(grid)
})
ROOT <- normalizePath(".")
dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)
dir.create("outputs/figures", showWarnings = FALSE, recursive = TRUE)
dir.create("outputs/tables", showWarnings = FALSE, recursive = TRUE)
RUN_TIME <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")
OFFLINE <- identical(Sys.getenv("OFFLINE"), "1")
COL <- c(mx = "#B4232A", lat = "#E8A33D", ref = "#4C6A92", grey = "#9AA3AD", green = "#2E8B57")
safe_get <- function(url, tries = 3) {
  for (i in seq_len(tries)) {
    res <- tryCatch(readLines(url(url, headers = c("User-Agent" = "ia-universidades-mx-reproducibility/1.0")),
                              warn = FALSE, encoding = "UTF-8"), error = function(e) NULL)
    if (!is.null(res)) return(paste(res, collapse = "\n"))
    Sys.sleep(2 * i)
  }
  NULL
}
wilson <- function(k, n, z = qnorm(0.975)) {
  p <- k / n; d <- 1 + z^2 / n; c <- (p + z^2 / (2 * n)) / d
  h <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / d
  c(lower = c - h, upper = c + h)
}
theme_pub <- function() theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 11),
        plot.caption = element_text(size = 7, colour = "#555555", hjust = 0), plot.title.position = "plot",
        plot.caption.position = "plot")

# ---- Estilo de figuras para publicación (Arial 12, negro, ejes en L) -------------------
suppressPackageStartupMessages({ library(patchwork); library(ragg); library(systemfonts) })
FONT <- "Arial"; FS <- 12                      # tamaño único de letra, en puntos
FIG_W_CM <- 12; FIG_MAX_H_CM <- 18             # límite de Ciencia Latina: 12 x 18 cm
FONT_PATH <- systemfonts::match_font(FONT)$path
FONT_IS_ARIAL <- grepl("arial", basename(FONT_PATH), ignore.case = TRUE)
if (!FONT_IS_ARIAL) {
  msg <- sprintf("Arial no está instalada; se usa %s (métricas idénticas).", basename(FONT_PATH))
  if (identical(Sys.getenv("REQUIRE_ARIAL"), "1")) stop(msg) else message(msg)
}
PAL <- c(mx = "#D7191C", lat = "#BDBDBD", ref = "#FFFFFF", dark = "#525252", green = "#4DAF4A")
GT <- FS / ggplot2::.pt                         # tamaño de geom_text equivalente a 12 pt
theme_journal <- function() {
  theme_classic(base_size = FS, base_family = FONT) +
    theme(text = element_text(colour = "black", size = FS, family = FONT),
          axis.text = element_text(colour = "black", size = FS),
          axis.title = element_text(colour = "black", size = FS, face = "bold"),
          axis.line = element_line(colour = "black", linewidth = 0.6),
          axis.ticks = element_line(colour = "black", linewidth = 0.6),
          axis.ticks.length = unit(1.5, "mm"),
          legend.text = element_text(colour = "black", size = FS),
          legend.title = element_text(colour = "black", size = FS, face = "bold"),
          strip.text = element_text(colour = "black", size = FS, face = "bold"),
          strip.background = element_blank(),
          plot.tag = element_text(colour = "black", size = FS, face = "bold"),
          plot.title = element_blank(), plot.subtitle = element_blank(), plot.caption = element_blank(),
          plot.margin = margin(4, 6, 4, 4))
}
# Verificación de legibilidad: todo texto del gráfico debe ser Arial, negro y de 12 pt
check_text <- function(p, name) {
  plots <- if (inherits(p, "patchwork")) c(p$patches$plots, list(p)) else list(p)
  bad <- character()
  for (q in plots) {
    if (!inherits(q, "ggplot")) next
    th <- ggplot2:::plot_theme(q)
    for (el in c("axis.text.x", "axis.text.y", "axis.title.x", "axis.title.y", "legend.text", "plot.tag")) {
      e <- calc_element(el, th)
      if (!is.null(e) && inherits(e, "element_text")) {
        if (abs(e$size - FS) > 1e-6) bad <- c(bad, sprintf("%s tamaño %.1f", el, e$size))
        if (!toupper(e$colour) %in% c("BLACK", "#000000")) bad <- c(bad, sprintf("%s color %s", el, e$colour))
        if (!identical(e$family, FONT)) bad <- c(bad, sprintf("%s fuente %s", el, e$family))
      }
    }
    b <- ggplot_build(q)
    for (i in seq_along(b$data)) {
      d <- b$data[[i]]
      if (all(c("label", "size") %in% names(d))) {
        if (any(abs(d$size * .pt - FS) > 0.05)) bad <- c(bad, sprintf("capa %d texto %.1f pt", i, max(d$size) * .pt))
        if ("colour" %in% names(d) && any(!toupper(d$colour) %in% c("BLACK", "#000000"))) bad <- c(bad, sprintf("capa %d color no negro", i))
      }
    }
  }
  if (length(bad)) stop("Legibilidad fallida en ", name, ": ", paste(unique(bad), collapse = "; "))
  invisible(TRUE)
}
save_fig <- function(p, name, h_cm, w_cm = FIG_W_CM) {
  stopifnot(w_cm <= FIG_W_CM + 1e-9, h_cm <= FIG_MAX_H_CM + 1e-9)
  check_text(p, name)
  f <- file.path("outputs/figures", name)
  ragg::agg_png(paste0(f, ".png"), width = w_cm, height = h_cm, units = "cm", res = 600, background = "white")
  print(p); invisible(dev.off())
  ragg::agg_jpeg(paste0(f, ".jpg"), width = w_cm, height = h_cm, units = "cm", res = 600, quality = 95, background = "white")
  print(p); invisible(dev.off())
  data.frame(figura = name, ancho_cm = w_cm, alto_cm = h_cm, fuente = basename(FONT_PATH), tamano_pt = FS, verificacion = "OK")
}
