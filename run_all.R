# Ejecuta todo el análisis en orden. Uso: Rscript run_all.R
# Variables: OFFLINE=1 (no descarga; usa datos provisionales y textos en caché), STRICT=1 (falla si una cita no se encuentra)
steps <- c("R/01_download_wdi.R", "R/02_verify_published_values.R", "R/03_statistics.R",
           "R/04_figures.R", "R/05_graphical_abstract.R", "R/06_provenance.R", "R/07_compare_wdi_provisional.R")
for (s in steps) {
  cat("\n==>", s, "\n")
  st <- system2(file.path(R.home("bin"), "Rscript"), s)
  if (st != 0) stop("Falló ", s, " (código ", st, ")")
}
writeLines(capture.output(sessionInfo()), "outputs/sessionInfo.txt")
cat("\nListo. Resultados en outputs/\n")
