# Verificación automática de cada cifra publicada contra el texto de su fuente -------------
source("R/00_setup.R")
pv <- read.csv("data/extracted/published_values.csv", encoding = "UTF-8", stringsAsFactors = FALSE)
norm <- function(x) { x <- gsub("_", "", x); x <- gsub("[[:space:] ]+", " ", x); tolower(trimws(x)) }
cache <- new.env()
get_text <- function(kind, id) {
  key <- paste(kind, id); if (!is.null(cache[[key]])) return(cache[[key]])
  cf <- file.path("data/raw/source_text", paste0(gsub("[^A-Za-z0-9]", "_", key), ".txt"))
  txt <- NULL
  if (!OFFLINE) {
    if (kind == "pubmed") {
      x <- safe_get(sprintf("https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pubmed&id=%s&retmode=xml&tool=ia-universidades-mx", id))
      if (!is.null(x)) { doc <- read_xml(x)
        txt <- paste(xml_text(xml_find_all(doc, ".//ArticleTitle")), xml_text(xml_find_all(doc, ".//AbstractText")), collapse = " ") }
    } else if (kind == "pmc") {
      x <- safe_get(sprintf("https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pmc&id=%s&retmode=xml&tool=ia-universidades-mx", sub("PMC", "", id)))
      if (!is.null(x)) { doc <- read_xml(x)
        # celdas de tabla separadas por espacio para que las filas sean comparables
        for (n in xml_find_all(doc, ".//td|.//th")) xml_text(n) <- paste0(" ", xml_text(n), " ")
        txt <- xml_text(doc) }
    } else if (kind == "web") {
      x <- safe_get(id); if (!is.null(x)) txt <- gsub("<[^>]+>", " ", x)
    }
    Sys.sleep(0.4)
  }
  if (!is.null(txt)) { dir.create(dirname(cf), FALSE, TRUE); writeLines(txt, cf) }
  else if (file.exists(cf)) txt <- paste(readLines(cf, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  cache[[key]] <- txt; txt
}
res <- lapply(seq_len(nrow(pv)), function(i) {
  r <- pv[i, ]; tgt <- r$check_target
  if (startsWith(tgt, "manual")) {
    return(data.frame(id = r$id, method = "manual", status = "MANUAL",
                      detail = paste("Verificado por lectura de", sub("^manual:", "", tgt), "el 2026-12-08; no automatizable aquí")))
  }
  kind <- if (tgt == "pubmed_abstract") "pubmed" else if (tgt == "pmc_fulltext") "pmc" else "web"
  id <- switch(kind, pubmed = r$pmid, pmc = r$pmcid, web = sub("^web_page:", "", tgt))
  txt <- get_text(kind, id)
  if (is.null(txt)) return(data.frame(id = r$id, method = kind, status = "NO_EJECUTADO", detail = "fuente no accesible en esta ejecución"))
  ok <- grepl(norm(r$verbatim_quote), norm(txt), fixed = TRUE)
  data.frame(id = r$id, method = kind, status = if (ok) "VERIFICADO" else "NO_ENCONTRADO",
             detail = sprintf("cita buscada: \"%s\" en %s %s", r$verbatim_quote, kind, id))
})
res <- do.call(rbind, res); res$checked_at <- RUN_TIME
out <- merge(pv[, c("id", "value", "source_short", "doi", "pmid", "pmcid", "used_in")], res, by = "id", sort = FALSE)
write.csv(out, "outputs/tables/verification_published_values.csv", row.names = FALSE)
print(table(out$status))
bad <- out$status %in% c("NO_ENCONTRADO", "NO_EJECUTADO")
if (any(bad)) {
  message("ATENCIÓN: cifras no verificadas automáticamente:"); print(out[bad, c("id", "status", "detail")])
  if (identical(Sys.getenv("STRICT"), "1")) quit(status = 1)
}
