# Tabla de procedencia: una fila por cifra, con fuente, cita textual y estado de verificación
source("R/00_setup.R")
PV <- read.csv("data/extracted/published_values.csv", stringsAsFactors = FALSE, encoding = "UTF-8")
ver_f <- "outputs/tables/verification_published_values.csv"
st <- if (file.exists(ver_f)) read.csv(ver_f, stringsAsFactors = FALSE)[, c("id", "status")] else data.frame(id = PV$id, status = "NO_EJECUTADO")
PV <- merge(PV, st, by = "id", all.x = TRUE, sort = FALSE)
src <- function(r) paste(c(if (nzchar(r$doi)) paste0("doi:", r$doi), if (!is.na(r$pmid) && nzchar(r$pmid)) paste0("PMID ", r$pmid), if (nzchar(r$pmcid)) r$pmcid), collapse = "; ")
esc <- function(x) gsub("\\|", "\\\\|", x)
out <- c("# Procedencia de cada cifra", "", sprintf("Generado por `R/06_provenance.R` el %s.", RUN_TIME), "",
         "## A. Cifras tomadas de publicaciones", "",
         "Estado: VERIFICADO = la cita textual se encontró en el texto descargado de la fuente; NO_ENCONTRADO = no se encontró; MANUAL = requiere revisión humana (fuente sin API abierta); NO_EJECUTADO = la verificación automática no corrió en esta ejecución.", "",
         "| id | valor | descripción | fuente | identificadores | cita textual buscada | dónde se usa | estado |", "|---|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(PV))) { r <- PV[i, ]
  out <- c(out, sprintf("| %s | %s %s | %s | %s | %s | \"%s\" | %s | %s |", r$id, r$value, r$unit, esc(r$description_es), esc(r$source_short), src(r), esc(r$verbatim_quote), r$used_in, r$status)) }
S <- fromJSON("outputs/results.json")
out <- c(out, "", "## B. Datos nacionales (UNESCO-UIS vía Banco Mundial, WDI)", "",
         sprintf("Origen de los datos en esta ejecución: %s.", S$data_source), "",
         "Indicadores: GB.XPD.RSDV.GD.ZS (gasto en I+D, % del PIB) y SP.POP.SCIE.RD.P6 (investigadores en I+D por millón de habitantes).", "",
         "| indicador | código | año | valor |", "|---|---|---|---|")
for (i in seq_len(nrow(S$rd_latest))) out <- c(out, sprintf("| Gasto I+D (%% PIB) | %s | %d | %s |", S$rd_latest$wb_code[i], S$rd_latest$year[i], format(S$rd_latest$value[i], digits = 6)))
for (i in seq_len(nrow(S$rs_latest))) out <- c(out, sprintf("| Investigadores/millón | %s | %d | %s |", S$rs_latest$wb_code[i], S$rs_latest$year[i], format(S$rs_latest$value[i], digits = 7)))
out <- c(out, "", "## C. Cifras calculadas (outputs/results.json)", "", "Todas se calculan en `R/03_statistics.R` a partir de A y B. Ningún valor calculado se escribe a mano.")
writeLines(out, "outputs/PROCEDENCIA.md", useBytes = TRUE)
cat("Tabla de procedencia escrita\n")
