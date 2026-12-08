# Compara los valores descargados del Banco Mundial con la transcripción provisional usada en el borrador v3/v4
source("R/00_setup.R")
if (!file.exists("data/raw/wdi_tidy.csv")) { cat("Sin descarga WDI; comparación omitida\n"); quit(status = 0) }
w <- read.csv("data/raw/wdi_tidy.csv", stringsAsFactors = FALSE)[, c("indicator", "wb_code", "year", "value")]
p <- read.csv("data/provisional/uis_owid_transcribed_2026-12-08.csv", stringsAsFactors = FALSE)[, c("indicator", "wb_code", "year", "value")]
m <- merge(p, w, by = c("indicator", "wb_code", "year"), all.x = TRUE, suffixes = c("_provisional", "_wdi"))
m$abs_diff <- abs(m$value_provisional - m$value_wdi)
m$status <- ifelse(is.na(m$value_wdi), "NO_EN_WDI", ifelse(m$abs_diff <= 0.5 * 10^-5 * pmax(1, abs(m$value_wdi)) | m$abs_diff < 0.0005, "COINCIDE", "DIFIERE"))
write.csv(m, "outputs/tables/wdi_vs_provisional.csv", row.names = FALSE)
print(table(m$status)); if (any(m$status != "COINCIDE")) print(m[m$status != "COINCIDE", ])
