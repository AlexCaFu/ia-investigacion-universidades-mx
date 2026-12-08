# Descarga de datos primarios: Banco Mundial (WDI; fuente original UNESCO-UIS) --------------
source("R/00_setup.R")
codes <- c("MEX","ARG","BRA","CHL","COL","CHN","ESP","KOR","LCN","EUU","HIC")
inds <- c("GB.XPD.RSDV.GD.ZS", "SP.POP.SCIE.RD.P6")
out <- list(); log <- data.frame()
for (ind in inds) {
  u <- sprintf("https://api.worldbank.org/v2/country/%s/indicator/%s?format=json&date=2015:2025&per_page=2000",
               paste(codes, collapse = ";"), ind)
  txt <- if (OFFLINE) NULL else safe_get(u)
  if (is.null(txt)) { log <- rbind(log, data.frame(indicator = ind, url = u, status = "no_descargado")); next }
  writeLines(txt, sprintf("data/raw/wdi_%s.json", ind))
  j <- fromJSON(txt)
  d <- j[[2]]
  out[[ind]] <- data.frame(indicator = ind, entity = d$country$value, wb_code = d$countryiso3code,
                           year = as.integer(d$date), value = d$value,
                           source_note = sprintf("World Bank API v2, descargado %s", RUN_TIME))
  log <- rbind(log, data.frame(indicator = ind, url = u, status = "descargado"))
}
write.csv(log, "outputs/tables/download_log.csv", row.names = FALSE)
if (length(out)) {
  wdi <- do.call(rbind, out); wdi <- wdi[!is.na(wdi$value), ]
  # Los agregados regionales tienen countryiso3code vacío en algunas respuestas: completar
  wdi$wb_code[wdi$wb_code == "" & wdi$entity == "Latin America & Caribbean"] <- "LCN"
  wdi$wb_code[wdi$wb_code == "" & wdi$entity == "European Union"] <- "EUU"
  wdi$wb_code[wdi$wb_code == "" & wdi$entity == "High income"] <- "HIC"
  write.csv(wdi, "data/raw/wdi_tidy.csv", row.names = FALSE)
  cat("WDI descargado:", nrow(wdi), "filas\n")
} else { cat("WDI no descargado (sin red). Se usará el archivo provisional y se marcará en el informe.\n"); if (identical(Sys.getenv("STRICT"), "1")) quit(status = 1) }
