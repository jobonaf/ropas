# ==============================================================================
# extract-function-reference.R
#
# Genera dev/function-reference.md con firma, help Rd e, opzionalmente,
# struttura reale dell'output delle principali funzioni di ropas.
#
# Esecuzione:
#   source("dev/extract-function-reference.R")
# oppure:
#   Rscript dev/extract-function-reference.R
# ==============================================================================

# --- Configurazione -----------------------------------------------------------

RUN_LIVE_CALLS <- TRUE

OPAS_CONFIG_PATH <- paste0(
  "/u/arpa/bonafeg/src/complements/Data_extraction/",
  "R_scripts/etc/config_secrets.R"
)

EXAMPLE_STATION_ID <- 1167
EXAMPLE_SERIES_ID  <- 12900
EXAMPLE_START      <- "2024-03-01T00:00:00"
EXAMPLE_END        <- "2024-03-01T23:59:59"
EXAMPLE_YEAR       <- 2024

funs_to_document <- list(
  opas_stations = list(example = quote(opas_stations())),
  opas_series = list(
    example = quote(opas_series(station = EXAMPLE_STATION_ID))
  ),
  opas_parameters = list(example = quote(opas_parameters())),
  opas_get_data = list(
    example = quote(opas_get_data(
      series_id = EXAMPLE_SERIES_ID,
      start = EXAMPLE_START,
      end = EXAMPLE_END
    ))
  ),
  # Firma e help sono estratti, ma la chiamata live è disabilitata:
  # scaricherebbe tutte le serie annuali della stazione.
  opas_get_year = list(example = NULL),
  opas_convert = list(example = NULL),
  opas_convert_historical = list(example = NULL),
  opas_campaigns = list(
    example = quote(opas_campaigns(station_id = EXAMPLE_STATION_ID))
  ),
  opas_sites = list(example = quote(opas_sites())),
  # Firma e help sono estratti, ma la chiamata live è disabilitata:
  # elaborerebbe le statistiche annuali di tutte le serie della stazione.
  opas_annual_stats = list(example = NULL)
)

# --- Percorsi ----------------------------------------------------------------

get_script_dir <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- sub("^--file=", "", args[grepl("^--file=", args)])
  
  if (length(file_arg) == 1L && nzchar(file_arg)) {
    return(dirname(normalizePath(file_arg)))
  }
  if (basename(getwd()) == "dev") return(normalizePath(getwd()))
  if (dir.exists("dev")) return(normalizePath(file.path(getwd(), "dev")))
  normalizePath(getwd())
}

script_dir <- get_script_dir()
repo_root  <- dirname(script_dir)
out_path   <- file.path(script_dir, "function-reference.md")

message("Working directory corrente: ", getwd())
message("Cartella script rilevata: ", script_dir)
message("Output previsto in: ", out_path)

# Non tenere aperta una connessione persistente: opas_login() o codice caricato
# dal file delle credenziali potrebbe chiudere le connessioni aperte.
writeLines(character(), out_path, useBytes = TRUE)

w <- function(...) {
  cat(..., "\n", file = out_path, append = TRUE, sep = "")
}

capture_text <- function(expr) {
  paste(utils::capture.output(expr), collapse = "\n")
}

write_error_and_stop <- function(msg) {
  writeLines(
    c(
      "# ERRORE - script interrotto",
      "",
      msg,
      "",
      paste("Working directory:", getwd()),
      paste("Cartella script:", script_dir)
    ),
    out_path,
    useBytes = TRUE
  )
  stop(msg, call. = FALSE)
}

# --- Caricamento pacchetto ----------------------------------------------------

pkg_loaded <- requireNamespace("ropas", quietly = TRUE)

if (!pkg_loaded) {
  if (!requireNamespace("devtools", quietly = TRUE)) {
    write_error_and_stop(paste(
      "ropas non è installato e devtools non è disponibile.",
      "Installa devtools oppure installa ropas e rilancia lo script."
    ))
  }
  
  message("Carico ropas dal sorgente con devtools::load_all().")
  load_result <- tryCatch({
    devtools::load_all(repo_root)
    TRUE
  }, error = identity)
  
  if (inherits(load_result, "error")) {
    write_error_and_stop(paste0(
      "devtools::load_all() è fallito:\n", conditionMessage(load_result)
    ))
  }
}

suppressPackageStartupMessages(library(ropas))
message("Pacchetto ropas caricato correttamente.")

# --- Login -------------------------------------------------------------------

login_status <- "saltato (RUN_LIVE_CALLS = FALSE)"

if (RUN_LIVE_CALLS) {
  if (is.null(OPAS_CONFIG_PATH) || !nzchar(OPAS_CONFIG_PATH)) {
    login_status <- "saltato (OPAS_CONFIG_PATH non impostato)"
  } else if (!file.exists(OPAS_CONFIG_PATH)) {
    login_status <- paste0(
      "ERRORE: file di configurazione non trovato: ", OPAS_CONFIG_PATH
    )
  } else {
    login_result <- tryCatch({
      credentials_env <- new.env(parent = baseenv())
      sys.source(OPAS_CONFIG_PATH, envir = credentials_env)
      
      if (!exists("opas_config", envir = credentials_env, inherits = FALSE)) {
        stop("Il file non definisce 'opas_config'.")
      }
      
      cfg <- get("opas_config", envir = credentials_env, inherits = FALSE)
      if (is.null(cfg$user) || is.null(cfg$password)) {
        stop("'opas_config' deve contenere 'user' e 'password'.")
      }
      
      opas_login(cfg$user, cfg$password)
      rm(cfg, credentials_env)
      TRUE
    }, error = identity)
    
    if (inherits(login_result, "error")) {
      login_status <- paste0(
        "ERRORE durante il login: ", conditionMessage(login_result)
      )
      message(login_status)
      warning(
        "Login OPAS fallito: le chiamate live vengono disabilitate.",
        call. = FALSE
      )
      RUN_LIVE_CALLS <- FALSE
    } else {
      login_status <- "eseguito con successo"
      message("Login OPAS eseguito con successo.")
    }
  }
}

# Ricrea/azzera l'output DOPO il login: nessuna connessione resta aperta.
writeLines(character(), out_path, useBytes = TRUE)

w("# Riferimento funzioni ropas (generato automaticamente)")
w("")
w("Generato con `dev/extract-function-reference.R` il ", format(Sys.time()), ".")
w("Non modificare a mano: rilanciare lo script per aggiornare.")
w("")
w("Stato login OPAS: ", login_status)
w("")

# --- Help Rd -----------------------------------------------------------------

rd_db <- tryCatch(tools::Rd_db("ropas"), error = function(e) NULL)

if (is.null(rd_db) || length(rd_db) == 0L) {
  man_dir <- file.path(repo_root, "man")
  if (dir.exists(man_dir)) {
    rd_files <- list.files(man_dir, pattern = "\\.Rd$", full.names = TRUE)
    rd_db <- setNames(lapply(rd_files, tools::parse_Rd), basename(rd_files))
  }
}

get_rd_text <- function(fun_name) {
  rd_name <- paste0(fun_name, ".Rd")
  if (is.null(rd_db) || !rd_name %in% names(rd_db)) return(NULL)
  
  tmp <- tempfile(fileext = ".txt")
  on.exit(unlink(tmp), add = TRUE)
  
  tools::Rd2txt(
    rd_db[[rd_name]],
    out = tmp,
    options = list(underline_titles = FALSE)
  )
  
  txt <- readLines(tmp, warn = FALSE, encoding = "UTF-8")
  repeat {
    cleaned <- gsub(".\\x08", "", txt, perl = TRUE)
    if (identical(cleaned, txt)) break
    txt <- cleaned
  }
  paste(txt, collapse = "\n")
}

write_result <- function(result) {
  w("```")
  w(capture_text(str(result, max.level = 2, list.len = 20)))
  w("```")
  w("")
  w("Prime righe (`head()`):")
  w("```")
  w(capture_text(print(utils::head(result, 5))))
  w("```")
}

# --- Funzioni ----------------------------------------------------------------

for (fun_name in names(funs_to_document)) {
  w("## `", fun_name, "()`")
  w("")
  
  section_result <- tryCatch({
    fn <- getExportedValue("ropas", fun_name)
    sig <- paste(deparse(args(fn)), collapse = "\n")
    sig <- sub("\nNULL$", "", sig)
    
    w("**Firma:**")
    w("```r")
    w(sig)
    w("```")
    w("")
    
    rd_text <- get_rd_text(fun_name)
    if (is.null(rd_text)) {
      w("_Nessuna pagina .Rd trovata per questa funzione._")
    } else {
      w("**Help documentato (Rd):**")
      w("```")
      w(rd_text)
      w("```")
    }
    w("")
    
    example_expr <- funs_to_document[[fun_name]]$example
    if (RUN_LIVE_CALLS && !is.null(example_expr)) {
      w("**Struttura reale dell'output** (chiamata di esempio):")
      w("```r")
      w(paste(deparse(example_expr), collapse = "\n"))
      w("```")
      
      result <- tryCatch(eval(example_expr), error = identity)
      if (inherits(result, "error")) {
        w("```")
        w("ERRORE nell'esecuzione: ", conditionMessage(result))
        w("```")
      } else {
        write_result(result)
      }
      w("")
    } else if (RUN_LIVE_CALLS) {
      w("_Nessun esempio automatico: richiede l'output di una chiamata precedente._")
      w("")
    }
    
    TRUE
  }, error = identity)
  
  if (inherits(section_result, "error")) {
    w("_Errore imprevisto: ", conditionMessage(section_result), "_")
    w("")
  }
  
  w("---")
  w("")
}

# --- Casi concatenati ---------------------------------------------------------

if (RUN_LIVE_CALLS) {
  w("## Casi concatenati")
  w("")
  
  raw_data <- tryCatch(
    opas_get_data(
      series_id = EXAMPLE_SERIES_ID,
      start = EXAMPLE_START,
      end = EXAMPLE_END
    ),
    error = identity
  )
  
  for (converter in c("opas_convert", "opas_convert_historical")) {
    w("### `", converter, "()` applicato a `opas_get_data()`")
    w("")
    
    if (inherits(raw_data, "error")) {
      w("```")
      w("ERRORE nel download iniziale: ", conditionMessage(raw_data))
      w("```")
    } else {
      converted <- tryCatch(
        getExportedValue("ropas", converter)(raw_data),
        error = identity
      )
      if (inherits(converted, "error")) {
        w("```")
        w("ERRORE: ", conditionMessage(converted))
        w("```")
      } else {
        write_result(converted)
      }
    }
    w("")
  }
  
  w("### `opas_campaigns()` e `opas_sites()`: join su `site_id`")
  w("")
  joined_inputs <- tryCatch({
    list(
      campaigns = opas_campaigns(station_id = EXAMPLE_STATION_ID),
      sites = opas_sites()
    )
  }, error = identity)
  
  if (inherits(joined_inputs, "error")) {
    w("ERRORE: ", conditionMessage(joined_inputs))
  } else {
    w("Colonne `opas_campaigns()`: ",
      paste(names(joined_inputs$campaigns), collapse = ", "))
    w("")
    w("Colonne `opas_sites()`: ",
      paste(names(joined_inputs$sites), collapse = ", "))
    w("")
    w("Chiave `site_id` presente in entrambe: ",
      "site_id" %in% names(joined_inputs$campaigns) &&
        "site_id" %in% names(joined_inputs$sites))
  }
  w("")
}

# --- Colonne utili per i join -------------------------------------------------

if (RUN_LIVE_CALLS) {
  w("## Colonne per funzione (chiavi di join)")
  w("")
  
  for (fun_name in c(
    "opas_stations", "opas_series", "opas_parameters",
    "opas_campaigns", "opas_sites"
  )) {
    result <- tryCatch(
      eval(funs_to_document[[fun_name]]$example),
      error = identity
    )
    value <- if (inherits(result, "error")) {
      paste("ERRORE:", conditionMessage(result))
    } else {
      paste(names(result), collapse = ", ")
    }
    w("- **", fun_name, "()**: ", value)
  }
  w("")
}

# --- Dataset inclusi ----------------------------------------------------------

w("## Dataset inclusi nel pacchetto (senza rete)")
w("")
pkg_data <- tryCatch(data(package = "ropas")$results, error = function(e) NULL)

if (!is.null(pkg_data) && nrow(pkg_data) > 0L) {
  for (i in seq_len(nrow(pkg_data))) {
    w("- `", pkg_data[i, "Item"], "`: ", pkg_data[i, "Title"])
  }
} else {
  w("_Nessun dataset trovato in `data/`._")
}
w("")

message("Fatto. File scritto in: ", normalizePath(out_path))
