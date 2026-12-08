# Inteligencia artificial y capacidad científica en universidades públicas de México: código y datos de verificación

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24988299.svg)](https://doi.org/10.5281/zenodo.24988299)

Versión 1.0.0 archivada en Zenodo: https://doi.org/10.5281/zenodo.24988299 (DOI de todas las versiones: https://doi.org/10.5281/zenodo.24988298).

Este repositorio reproduce, desde las fuentes primarias, todas las cifras, pruebas estadísticas y figuras del artículo de perspectiva:

> Valles Baca, H. G. y Cabrera-Fuentes, H. A. *Inteligencia artificial y capacidad científica en universidades públicas de México: datos abiertos, reproducibilidad y gobernanza.* Manuscrito en preparación para *Ciencia Latina Revista Científica Multidisciplinar*. No enviado.

## Principio

No se escribe a mano ninguna cifra en las figuras. Cada número publicado está en `data/extracted/published_values.csv` con su DOI/PMID/PMCID y una **cita textual** del artículo fuente. El script `R/02_verify_published_values.R` descarga el texto de la fuente y busca esa cita: si no la encuentra, la ejecución falla (`STRICT=1`). Los datos nacionales se descargan de la API del Banco Mundial (indicadores UNESCO-UIS). Las cifras calculadas (intervalos de confianza, pendientes, razones) salen solo del código.

## Cómo ejecutar

```bash
Rscript run_all.R                # completo: descarga, verifica, calcula, grafica
OFFLINE=1 Rscript run_all.R      # sin internet: usa datos provisionales y textos en caché
STRICT=1 Rscript run_all.R       # falla si alguna cita textual no se encuentra
```

Requiere R ≥ 4.1 y los paquetes `jsonlite`, `xml2`, `ggplot2`, `scales`, `png`, `jpeg`, `patchwork`, `ragg`, `systemfonts`, y la fuente Arial instalada. GitHub Actions ejecuta todo en cada cambio (`.github/workflows/reproduce.yml`) y publica `outputs/` y `data/raw/` en la rama `resultados`.

### Resultados archivados (v1.0.0)

La carpeta `resultados_v1.0.0/` contiene la salida completa de la ejecución oficial en GitHub Actions del 2026-12-08 (con Arial instalada y `STRICT=1`): figuras 1-8 y graphical abstract (PNG, JPG y PDF), tablas de verificación, `results.json`, `PROCEDENCIA.md`, `sessionInfo.txt` y los datos descargados del Banco Mundial (`data_raw/`). No incluye los textos completos de los artículos fuente, que están protegidos por derechos de autor; el código los descarga de nuevo en cada ejecución.

## Estructura

| Archivo | Qué hace |
|---|---|
| `R/00_setup.R` | Paquetes, paleta, intervalo de Wilson, descarga con reintentos |
| `R/01_download_wdi.R` | Descarga GB.XPD.RSDV.GD.ZS y SP.POP.SCIE.RD.P6 (2015-2025) del Banco Mundial |
| `R/02_verify_published_values.R` | Verifica cada cita textual contra PubMed (resumen), PMC (texto completo) o la página del editor |
| `R/03_statistics.R` | Pendientes MCO con IC 95 %, crecimiento anual compuesto, Spearman exacto, razones, IC de Wilson y Clopper-Pearson, prueba z de dos proporciones |
| `R/04_figures.R` | Figuras 1-8 del artículo (PNG y JPG, 600 ppp, 12 cm de ancho, Arial 12 pt en negro). Cada figura pasa una verificación automática de fuente, tamaño y color del texto (`outputs/tables/verificacion_legibilidad_figuras.csv`); con `REQUIRE_ARIAL=1` la ejecución falla si Arial no está instalada |
| `R/05_graphical_abstract.R` | Graphical abstract (PNG, JPG, PDF) |
| `R/06_provenance.R` | `outputs/PROCEDENCIA.md`: una fila por cifra con fuente, cita y estado de verificación |
| `data/extracted/published_values.csv` | 70 cifras y afirmaciones publicadas con identificadores y cita textual |
| `data/provisional/` | Valores UNESCO-UIS leídos de Our World in Data el 2026-12-08; solo se usan si la API del Banco Mundial no responde |

## Fuentes

| Figura | Fuente primaria | Identificador |
|---|---|---|
| 1 | Hao, Xu, Li y Evans (2026), *Nature* 649:1237-1243 | doi:10.1038/s41586-025-09922-y; PMID 41535462 |
| 2, 3, 4 | UNESCO Institute for Statistics vía Banco Mundial (WDI) | GB.XPD.RSDV.GD.ZS; SP.POP.SCIE.RD.P6 |
| 5 | Mohanty, Hughes y Salathé (2016), *Front Plant Sci* 7:1419 | PMC5032846 |
| 6 | Kobak et al. (2025), *Sci Adv* 11:eadt3813; Liang et al. (2024), PMLR 235:29575-29620 | doi:10.1126/sciadv.adt3813 |
| 7 | Arellano-Estrada et al. (2018), *Salud Publica Mex* 60(4):384-385 | doi:10.21149/8780 |
| 8 | Cruz-Parada et al. (2026a), *Data* 11(2):33; Cruz-Parada et al. (2026b), *Healthcare* 14(2):247 | doi:10.3390/data11020033; PMC12840642 |

La lista completa, cifra por cifra, está en `data/extracted/published_values.csv` y, después de ejecutar, en `outputs/PROCEDENCIA.md`.

## Observaciones encontradas al verificar

- **Spearman.** Con n = 7 años, el valor p exacto es 0.0067; la aproximación t da 0.0025. El código usa el exacto.
- **Mohanty et al. (2016).** 31.69 % con n = 119 no corresponde a un número entero de aciertos (37/119 = 31.09 %; 38/119 = 31.93 %). Se reporta como fue publicado.
- **Cruz-Parada et al. (2026b).** El resumen reporta kappa 0.89; la Tabla 4 reporta 0.90. La figura usa la Tabla 4.
- **Arellano-Estrada et al. (2018).** No se publican los denominadores del valor predictivo positivo ni de los falsos positivos, por lo que no se calcula su IC.

## Licencia

Código: MIT. Datos en `data/`: CC BY 4.0. Pendiente de confirmación por los autores.

## Autores

- Herik Germán Valles Baca, Facultad de Economía Internacional, Universidad Autónoma de Chihuahua. ORCID 0000-0002-6424-7171.
- Héctor Alejandro Cabrera-Fuentes (autor de correspondencia). ORCID 0000-0002-8502-7098.
