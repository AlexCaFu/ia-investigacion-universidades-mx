# Figuras para publicación: Arial 12 pt en negro, 12 cm de ancho, ejes en L, sin títulos internos.
# Las fuentes, tamaños de muestra y métodos van en la leyenda del artículo (texto justificado).
source("R/00_setup.R")
S <- fromJSON("outputs/results.json")
log <- list()
lab_es <- c(MEX = "México", COL = "Colombia", CHL = "Chile", ARG = "Argentina", LCN = "ALC",
            BRA = "Brasil", EUU = "UE", HIC = "Ingreso alto", CHN = "China", ESP = "España", KOR = "Corea del Sur")
grp <- function(c) ifelse(c == "MEX", "mx", ifelse(c %in% c("COL", "CHL", "ARG", "LCN", "BRA"), "lat", "ref"))
bar <- function(...) geom_col(colour = "black", linewidth = 0.5, ...)
txt <- function(...) geom_text(size = GT, colour = "black", family = FONT, ...)
noexp <- expansion(mult = c(0, 0.05))

# Figura 1. Hao et al. (2026)
d1 <- data.frame(x = factor(c("Artículos", "Citas"), c("Artículos", "Citas")), v = c(3.02, 4.84))
d2 <- data.frame(x = factor(c("Temas", "Interacción"), c("Temas", "Interacción")), v = c(-4.63, -22))
p1a <- ggplot(d1, aes(x, v)) + bar(fill = PAL["green"], width = 0.6) +
  geom_hline(yintercept = 1, linetype = 2, linewidth = 0.5) + txt(aes(label = sprintf("%.2f×", v)), vjust = -0.4) +
  scale_y_continuous(limits = c(0, 6), breaks = 0:6, expand = noexp) +
  labs(x = NULL, y = "Razón con IA / sin IA", tag = "A") + theme_journal()
d2$lab <- c("−4.63 %", "−22 %")
p1b <- ggplot(d2, aes(x, v)) + bar(fill = PAL["mx"], width = 0.6) + geom_hline(yintercept = 0, linewidth = 0.6) +
  txt(aes(label = lab), vjust = 1.5) +
  scale_y_continuous(limits = c(-27, 0), breaks = seq(-25, 0, 5), labels = function(b) sub("-", "−", b), expand = expansion(mult = c(0, 0.02))) +
  labs(x = NULL, y = "Cambio (%)", tag = "B") + theme_journal()
log[[1]] <- save_fig(p1a + p1b + plot_layout(widths = c(1, 1.15)), "Figura1_Hao2026_paradoja", 7.5)

# Figura 2. Gasto en I+D (% del PIB)
r <- S$rd_latest; r$lab <- sprintf("%s (%d)", lab_es[r$wb_code], r$year); r$lab <- factor(r$lab, rev(r$lab)); r$g <- grp(r$wb_code)
p2 <- ggplot(r, aes(value, lab, fill = g)) + bar(width = 0.7) + txt(aes(label = sprintf("%.3f", value)), hjust = -0.15) +
  scale_fill_manual(values = PAL, guide = "none") +
  scale_x_continuous(limits = c(0, 3.5), breaks = 0:3, expand = noexp) +
  labs(x = "Gasto en I+D (% del PIB)", y = NULL) + theme_journal()
log[[2]] <- save_fig(p2, "Figura2_gasto_ID_PIB", 9)

# Figura 3. México 2018-2024
mk <- function(d, ylab, fill, fmt, tag, ann) {
  ggplot(d, aes(year, value)) +
    geom_smooth(method = "lm", formula = y ~ x, se = TRUE, colour = "black", linetype = 2, linewidth = 0.5, fill = "#D9D9D9") +
    geom_line(linewidth = 0.7) + geom_point(shape = 21, size = 2.8, fill = fill, colour = "black", stroke = 0.6) +
    txt(aes(label = sprintf(fmt, value), vjust = ifelse(value >= fitted(lm(value ~ year, d)), -1.0, 2.0))) +
    annotate("text", x = 2018, y = Inf, label = ann, hjust = 0, vjust = 1.2, size = GT, family = FONT, colour = "black") +
    scale_x_continuous(breaks = 2018:2024, limits = c(2017.6, 2024.4)) + scale_y_continuous(expand = expansion(mult = c(0.2, 0.35))) +
    labs(x = NULL, y = ylab, tag = tag) + theme_journal()
}
p3a <- mk(S$mx_rd_series, "% del PIB", PAL["mx"], "%.3f", "A",
          sprintf("β = %s p.p./año; p = %.3f", sub("-", "−", sprintf("%.4f", S$mx_rd_slope)), S$mx_rd_p))
p3b <- mk(S$mx_rs_series, "Investigadores/millón", PAL["lat"], "%.0f", "B",
          sprintf("β = +%.1f/año; R² = %.3f", S$mx_rs_slope, S$mx_rs_R2))
log[[3]] <- save_fig(p3a / p3b, "Figura3_Mexico_tendencias_2018-2024", 15)

# Figura 4. Investigadores por millón
r <- S$rs_latest; r$lab <- sprintf("%s (%d)", lab_es[r$wb_code], r$year); r$lab <- factor(r$lab, rev(r$lab)); r$g <- grp(r$wb_code)
p4 <- ggplot(r, aes(value, lab, fill = g)) + bar(width = 0.7) + txt(aes(label = comma(value, accuracy = 1)), hjust = -0.15) +
  scale_fill_manual(values = PAL, guide = "none") +
  scale_x_continuous(limits = c(0, 12500), breaks = seq(0, 10000, 5000), labels = comma, expand = noexp) +
  labs(x = "Investigadores en I+D por millón", y = NULL) + theme_journal()
log[[4]] <- save_fig(p4, "Figura4_investigadores_por_millon", 9)

# Figura 5. Mohanty et al. (2016)
lv <- c("PlantVillage", "Externo 1", "Externo 2", "Azar")
d5 <- data.frame(x = factor(lv, lv), v = c(99.35, 31.40, 31.69, 2.63), g = c("green", "mx", "mx", "lat"))
w <- 100 * S$mohanty_ds1_wilson
p5 <- ggplot(d5, aes(x, v, fill = g)) + bar(width = 0.6) + scale_fill_manual(values = PAL, guide = "none") +
  annotate("errorbar", x = 2, ymin = w[1], ymax = w[2], width = 0.2, linewidth = 0.6) +
  txt(aes(label = sprintf("%.2f", v), y = ifelse(x == "Externo 1", w[2], ifelse(x == "PlantVillage", v - 9, v))), vjust = ifelse(d5$x == "PlantVillage", 0.5, -0.5)) +
  annotate("segment", x = c(1, 1, 2), xend = c(2, 1, 2), y = c(112, 112, 112), yend = c(112, 103, w[2] + 11), linewidth = 0.6) +
  annotate("text", x = 1.5, y = 113, label = "p < 0.001", vjust = 0, size = GT, family = FONT, colour = "black") +
  scale_y_continuous(limits = c(0, 125), breaks = seq(0, 100, 25), expand = noexp) +
  labs(x = NULL, y = "Exactitud (%)") + theme_journal()
log[[5]] <- save_fig(p5, "Figura5_Mohanty2016_generalizacion", 8.5)

# Figura 6. Uso estimado de modelos de lenguaje
lv6 <- c("Dictámenes\nconferencias IA", "Resúmenes\nPubMed 2024")
d6 <- data.frame(y = factor(lv6, lv6), lo = c(6.5, 13.5), hi = c(16.9, 13.5))
p6 <- ggplot(d6) +
  geom_rect(aes(xmin = 0, xmax = 13.5, ymin = 1.7, ymax = 2.3), data = d6[2, ], fill = PAL["lat"], colour = "black", linewidth = 0.5) +
  geom_rect(aes(xmin = 6.5, xmax = 16.9, ymin = 0.7, ymax = 1.3), data = d6[1, ], fill = PAL["mx"], colour = "black", linewidth = 0.5) +
  annotate("segment", x = 13.5, xend = 40, y = 2, yend = 2, linetype = 3, linewidth = 0.7) +
  annotate("point", x = 40, y = 2, shape = 21, size = 3, fill = "black") +
  annotate("text", x = c(13.5, 40, 16.9), y = c(2.45, 2.45, 1), label = c("≥ 13.5", "hasta 40", "6.5–16.9"),
           hjust = c(0.5, 0.5, -0.1), vjust = c(0, 0, 0.5), size = GT, family = FONT, colour = "black") +
  scale_y_continuous(breaks = 1:2, labels = lv6, limits = c(0.6, 2.75), expand = c(0, 0)) +
  scale_x_continuous(limits = c(0, 45), breaks = seq(0, 40, 10), expand = noexp) +
  labs(x = "Porcentaje estimado (%)", y = NULL) + theme_journal()
log[[6]] <- save_fig(p6, "Figura6_LLM_escritura_revision", 6.5)

# Figura 7. Arellano-Estrada et al. (2018)
lv7 <- c("Clasificación\ncorrecta", "VPP\npromedio", "Falsos\npositivos")
d7 <- data.frame(x = factor(lv7, lv7), v = c(56, 26, 41), g = c("lat", "mx", "ref"))
w7 <- 100 * S$arellano_wilson
p7 <- ggplot(d7, aes(x, v, fill = g)) + bar(width = 0.6) + scale_fill_manual(values = PAL, guide = "none") +
  annotate("errorbar", x = 1, ymin = w7[1], ymax = w7[2], width = 0.2, linewidth = 0.6) +
  txt(aes(label = v, y = ifelse(as.integer(x) == 1, w7[2], v)), vjust = -0.5) +
  scale_y_continuous(limits = c(0, 80), breaks = seq(0, 80, 20), expand = noexp) +
  labs(x = NULL, y = "Porcentaje (%)") + theme_journal()
log[[7]] <- save_fig(p7, "Figura7_Arellano2018_arbovirosis", 8)

# Figura 8. Cruz-Parada et al. (2026a, 2026b)
dis <- c("Dengue", "Zika", "Chikungunya", "Influenza")
d8a <- data.frame(d = factor(dis, dis), recs = c(22379, 7135, 7959, 10741), st = c(52, 32, 30, 11))
stopifnot(sum(d8a$recs) == 48214, sum(d8a$st) == 125)
p8a <- ggplot(d8a, aes(d, recs)) + bar(fill = c(PAL[["mx"]], PAL[["lat"]], PAL[["ref"]], PAL[["dark"]]), width = 0.6) +
  txt(aes(label = comma(recs)), vjust = -0.4) +
  scale_x_discrete(labels = c("Dengue", "Zika", "Chikun-\ngunya", "Influenza")) +
  scale_y_continuous(limits = c(0, 26000), breaks = seq(0, 25000, 5000), labels = comma, expand = noexp) +
  labs(x = NULL, y = "Registros", tag = "A") + theme_journal()
d8b <- data.frame(d = factor(rep(dis, 3), dis), m = factor(rep(c("Precisión", "Sensibilidad", "AUC-ROC"), each = 4), rev(c("Precisión", "Sensibilidad", "AUC-ROC"))),
                  v = c(0.94, 0.89, 0.88, 0.98, 0.99, 0.86, 0.86, 0.98, 1.00, 0.98, 0.98, 0.99))
p8b <- ggplot(d8b, aes(d, m, fill = v)) + geom_tile(colour = "black", linewidth = 0.5) + txt(aes(label = sprintf("%.2f", v))) +
  scale_fill_gradient(low = "#FFFFFF", high = "#9E9E9E", limits = c(0.85, 1), guide = "none") +
  scale_x_discrete(labels = c("Dengue", "Zika", "Chikun-\ngunya", "Influenza"), expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(x = NULL, y = NULL, tag = "B") + theme_journal() + theme(axis.line = element_blank(), axis.ticks = element_blank())
log[[8]] <- save_fig(p8a / p8b + plot_layout(heights = c(1.6, 1)), "Figura8_CruzParada2026_datos_modelo", 13)

chk <- do.call(rbind, log)
write.csv(chk, "outputs/tables/verificacion_legibilidad_figuras.csv", row.names = FALSE)
print(chk); cat("Figuras generadas\n")
