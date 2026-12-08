# Análisis estadístico --------------------------------------------------------
source("R/00_setup.R")
if (file.exists("data/raw/wdi_tidy.csv")) {
  dat <- read.csv("data/raw/wdi_tidy.csv", stringsAsFactors = FALSE); DATA_SOURCE <- "World Bank API (descarga directa)"
} else {
  dat <- read.csv("data/provisional/uis_owid_transcribed_2026-12-08.csv", stringsAsFactors = FALSE)
  DATA_SOURCE <- "PROVISIONAL: transcripción de Our World in Data (UNESCO-UIS vía Banco Mundial), 2026-12-08"
}
rd <- subset(dat, indicator == "GB.XPD.RSDV.GD.ZS"); rs <- subset(dat, indicator == "SP.POP.SCIE.RD.P6")
latest <- function(d, code, max_year = 2024) { x <- d[d$wb_code == code & d$year <= max_year, ]; x[which.max(x$year), c("wb_code", "year", "value")] }
S <- list(data_source = DATA_SOURCE, run_time = RUN_TIME)
# México, serie 2018-2024
mx_rd <- rd[rd$wb_code == "MEX" & rd$year %in% 2018:2024, ]; mx_rd <- mx_rd[order(mx_rd$year), ]
mx_rs <- rs[rs$wb_code == "MEX" & rs$year %in% 2018:2024, ]; mx_rs <- mx_rs[order(mx_rs$year), ]
fit_rd <- lm(value ~ year, data = mx_rd); fit_rs <- lm(value ~ year, data = mx_rs)
S$mx_rd_series <- data.frame(year = mx_rd$year, value = mx_rd$value); S$mx_rs_series <- data.frame(year = mx_rs$year, value = mx_rs$value)
S$mx_rd_slope <- unname(coef(fit_rd)[2]); S$mx_rd_slope_CI95 <- unname(confint(fit_rd)[2, ])
S$mx_rd_p <- summary(fit_rd)$coefficients[2, 4]; S$mx_rd_R2 <- summary(fit_rd)$r.squared
S$mx_rd_change_pct <- (tail(mx_rd$value, 1) / mx_rd$value[1] - 1) * 100
S$mx_rs_slope <- unname(coef(fit_rs)[2]); S$mx_rs_slope_CI95 <- unname(confint(fit_rs)[2, ])
S$mx_rs_p <- summary(fit_rs)$coefficients[2, 4]; S$mx_rs_R2 <- summary(fit_rs)$r.squared
S$mx_rs_CAGR_pct <- ((tail(mx_rs$value, 1) / mx_rs$value[1])^(1 / (nrow(mx_rs) - 1)) - 1) * 100
m <- merge(mx_rd, mx_rs, by = "year"); ct <- cor.test(m$value.x, m$value.y, method = "spearman", exact = TRUE)
S$spearman_rho <- unname(ct$estimate); S$spearman_p <- ct$p.value; S$spearman_n <- nrow(m)
# Brechas
L <- function(d, c, y = 2024) latest(d, c, y)
S$rd_latest <- do.call(rbind, lapply(c("MEX","COL","CHL","ARG","LCN","BRA","EUU","HIC"), function(c) L(rd, c)))
S$rs_latest <- do.call(rbind, lapply(c("MEX","CHL","ARG","CHN","ESP","HIC","EUU","KOR"), function(c) L(rs, c)))
g <- function(d, c, y) d$value[d$wb_code == c & d$year == y]
S$ratio_rd_HIC_MX <- L(rd, "HIC")$value / L(rd, "MEX")$value
S$ratio_rd_LCN_MX <- L(rd, "LCN")$value / L(rd, "MEX")$value
S$ratio_rs_KOR_MX_2023 <- g(rs, "KOR", 2023) / g(rs, "MEX", 2023)
S$ratio_rs_EUU_MX_2023 <- g(rs, "EUU", 2023) / g(rs, "MEX", 2023)
# Mohanty et al. 2016
n_in <- round(0.2 * 54306); k_in <- round(0.9935 * n_in); k1 <- 38; n1 <- 121
S$mohanty_ds1_acc <- k1 / n1; S$mohanty_ds1_wilson <- unname(wilson(k1, n1))
S$mohanty_ds1_clopper <- unname(binom.test(k1, n1)$conf.int)
pt <- prop.test(c(k_in, k1), c(n_in, n1), correct = FALSE)
S$mohanty_diff_pp <- (0.9935 - k1 / n1) * 100; S$mohanty_z <- sqrt(unname(pt$statistic)); S$mohanty_p <- pt$p.value
S$mohanty_ds2_integer_check <- sapply(36:39, function(k) round(100 * k / 119, 2))
# Arellano-Estrada et al. 2018 (56 % de 145; numerador aproximado)
k_ar <- round(0.56 * 145); S$arellano_k_approx <- k_ar; S$arellano_wilson <- unname(wilson(k_ar, 145))
S$arellano_clopper <- unname(binom.test(k_ar, 145)$conf.int)
# Cruz-Parada et al. 2026
recs <- c(Dengue = 22379, Zika = 7135, Chikungunya = 7959, Influenza = 10741); studies <- c(52, 32, 30, 11)
stopifnot(sum(recs) == 48214, sum(studies) == 125)
S$cruz_records_per_study <- round(recs / studies, 1)
S$cruz_acc_wilson <- unname(wilson(round(0.923 * 5600), 5600))
writeLines(toJSON(S, auto_unbox = TRUE, digits = 8, pretty = TRUE), "outputs/results.json")
cat(toJSON(S[c("data_source","mx_rd_slope","mx_rd_slope_CI95","mx_rd_p","mx_rd_R2","mx_rd_change_pct","mx_rs_slope","mx_rs_slope_CI95","mx_rs_CAGR_pct","spearman_rho","spearman_p","ratio_rd_HIC_MX","ratio_rd_LCN_MX","ratio_rs_KOR_MX_2023","ratio_rs_EUU_MX_2023","mohanty_ds1_wilson","mohanty_diff_pp","mohanty_z","arellano_wilson","cruz_acc_wilson","mohanty_ds2_integer_check")], auto_unbox = TRUE, digits = 5, pretty = TRUE), "\n")
