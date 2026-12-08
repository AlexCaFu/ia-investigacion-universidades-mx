# Graphical abstract: todas las cifras salen de outputs/results.json o de data/extracted/published_values.csv
source("R/00_setup.R")
S <- fromJSON("outputs/results.json")
PV <- read.csv("data/extracted/published_values.csv", stringsAsFactors = FALSE, encoding = "UTF-8")
v <- function(id) { x <- PV$value[PV$id == id]; if (length(x) != 1) stop("Falta valor: ", id); sum(as.numeric(strsplit(x, ";")[[1]])) }
rd <- S$rd_latest; rs <- S$rs_latest
g <- function(df, code) df[df$wb_code == code, ]
navy <- "#1F3550"
panel <- function(x, title, col, lines) {
  pushViewport(viewport(x = x, y = 0.43, width = 0.18, height = 0.76, just = c("left", "center")))
  grid.roundrect(gp = gpar(fill = "#F4F6F9", col = col, lwd = 2.5), r = unit(0.03, "snpc"))
  grid.roundrect(y = 0.95, height = 0.1, gp = gpar(fill = adjustcolor(col, 0.3), col = col), r = unit(0.03, "snpc"))
  grid.text(title, y = 0.95, gp = gpar(col = "black", fontface = "bold", fontsize = 13))
  y <- 0.85
  for (l in lines) { grid.text(l$t, x = 0.06, y = y, just = c("left", "top"), gp = gpar(fontsize = l$s %||% 12, fontface = l$f %||% "plain", col = "black")); y <- y - (l$h %||% 0.07) }
  popViewport()
}
`%||%` <- function(a, b) if (is.null(a)) b else a
L <- function(t, s = 12, f = "plain", c = "black", h = 0.07) list(t = t, s = s, f = f, c = c, h = h)
draw <- function() {
  grid.newpage(); pushViewport(viewport(gp = gpar(fontfamily = FONT)))
  grid.text("Adopción de inteligencia artificial en la investigación: evidencia y estrategias institucionales\npara universidades públicas mexicanas",
            x = 0.025, y = 0.93, just = "left", gp = gpar(fontsize = 18, fontface = "bold", col = "black"))
  grid.text(sprintf("Valles Baca HG, Cabrera-Fuentes HA · Graphical abstract · cifras generadas por el código del repositorio (%s)", S$run_time),
            x = 0.025, y = 0.85, just = "left", gp = gpar(fontsize = 12, col = "black"))
  xs <- c(0.02, 0.217, 0.414, 0.611, 0.808)
  panel(xs[1], "1. Evidencia global", navy, list(
    L("Con IA frente a sin IA", f = "bold", h = 0.09),
    L(sprintf("%.2f× artículos", v("hao_papers")), 15, "bold", COL["green"], 0.08),
    L(sprintf("%.2f× citas", v("hao_citations")), 15, "bold", COL["green"], 0.08),
    L(sprintf("%.2f años antes al liderazgo", v("hao_leader_years")), 13, "bold", COL["green"], 0.11),
    L("Ciencia en conjunto", f = "bold", h = 0.09),
    L(sprintf("%.2f %% temas estudiados", v("hao_topics")), 14, "bold", COL["mx"], 0.08),
    L(sprintf("%.0f %% interacción", v("hao_engagement")), 14, "bold", COL["mx"], 0.12),
    L("Estudio correlacional\n(Hao et al., 2026, Nature)", 12)))
  panel(xs[2], "2. Condiciones de México", COL["mx"], list(
    L("Gasto en I+D (% del PIB)", f = "bold", h = 0.08),
    L(sprintf("México %d: %.3f", g(rd, "MEX")$year, g(rd, "MEX")$value), 12, "bold", COL["mx"], 0.07),
    L(sprintf("Am. Latina %d: %.3f", g(rd, "LCN")$year, g(rd, "LCN")$value), 12, "bold", COL["lat"], 0.07),
    L(sprintf("Ingreso alto %d: %.3f", g(rd, "HIC")$year, g(rd, "HIC")$value), 12, "bold", COL["ref"], 0.11),
    L(sprintf("Tendencia 2018-2024:\n%+.4f p.p./año (p = %.3f)", S$mx_rd_slope, S$mx_rd_p), c = COL["mx"], h = 0.13),
    L(sprintf("Investigadores por millón:\n%.0f (%d), +%.2f %%/año", g(rs, "MEX")$value, g(rs, "MEX")$year, S$mx_rs_CAGR_pct), c = COL["ref"], h = 0.13),
    L(sprintf("Corea del Sur: %s (2023)\n≈ %.1f veces México", comma(g(rs, "KOR")$value, 1), S$ratio_rs_KOR_MX_2023), h = 0.12),
    L(paste("UNESCO-UIS / Banco Mundial.", if (grepl("PROVISIONAL", S$data_source)) "\nDatos provisionales." else ""), 12)))
  panel(xs[3], "3. Cinco estrategias", COL["ref"], list(
    L("1  Datos propios FAIR\n    (LGMHCTI art. 60)", 12, h = 0.14), L("2  Reproducibilidad:\n    REFORMS, 32 preguntas", 12, h = 0.14),
    L("3  Cómputo compartido\n    (arts. 52 y 59 fr. I)", 12, h = 0.14), L("4  Formación en IA\n    dentro de cada disciplina", 12, h = 0.14),
    L("5  Gobernanza de la\n    IA generativa", 12, h = 0.14)))
  panel(xs[4], "4. Caso aplicado", COL["lat"], list(
    L("Arbovirosis (dengue, zika,\nchikungunya)", f = "bold", h = 0.13),
    L(sprintf("Problema: definición clínica\ncorrecta en %.0f %% (IC 95 %%\n%.1f-%.1f; n = %d; Tijuana)", v("arellano_correct"), 100*S$arellano_wilson[1], 100*S$arellano_wilson[2], as.integer(v("arellano_n"))), c = COL["mx"], h = 0.17),
    L(sprintf("Datos: %s registros\nsintéticos de %d estudios", comma(v("cruz_data_total")), as.integer(v("cruz_studies"))), c = COL["ref"], h = 0.14),
    L(sprintf("Modelo: exactitud %.3f\n(IC 95 %% %.3f-%.3f)", v("cruz_nn_acc"), S$cruz_acc_wilson[1], S$cruz_acc_wilson[2]), c = COL["green"], h = 0.17),
    L("Prueba de concepto in silico;\nsin validación clínica", f = "bold")))
  panel(xs[5], "5. Cómo evaluarlo", COL["green"], list(
    L("El argumento sería refutado si:", f = "bold", h = 0.12),
    L("• los datos FAIR no aumentan\n   su reutilización por terceros", h = 0.15),
    L("• el cómputo compartido no\n   llega a instituciones fuera\n   de los polos actuales", h = 0.19),
    L("• REFORMS no reduce errores\n   metodológicos detectados", h = 0.2),
    L("Indicadores medibles desde\nel inicio de cada programa", f = "bold")))
  for (x in xs[-1]) grid.lines(x = c(x - 0.016, x - 0.002), y = c(0.43, 0.43), arrow = arrow(length = unit(0.12, "in"), type = "closed"), gp = gpar(lwd = 2, fill = "#333333"))
}
for (dev in c("png", "pdf")) {
  f <- file.path("outputs/figures", paste0("Graphical_abstract.", dev))
  if (dev == "png") ragg::agg_png(f, width = 16, height = 8.2, units = "in", res = 300, background = "white") else cairo_pdf(f, width = 16, height = 8.2, family = FONT)
  draw(); dev.off()
}
ragg::agg_jpeg("outputs/figures/Graphical_abstract.jpg", width = 16, height = 8.2, units = "in", res = 300, quality = 95, background = "white"); draw(); invisible(dev.off())
cat("Graphical abstract generado\n")
