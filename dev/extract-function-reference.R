# ==============================================================================
# extract-function-reference.R
#
# Genera un file di sintesi (dev/function-reference.md) con firma, help
# documentato (Usage/Arguments/Value/Examples) e struttura reale dell'output
# per le funzioni chiave di ropas usate nelle vignette.
#
# Uso:
#   1. Assicurati che il pacchetto ropas sia installato/caricabile
#      (devtools::load_all() se lavori dal sorgente, altrimenti library(ropas))
#   2. Se vuoi anche la sezione "struttura reale" servono credenziali/rete
#      OPAS valide; altrimenti salta quella parte (vedi RUN_LIVE_CALLS sotto)
#   3. Esegui: Rscript dev/extract-function-reference.R
#      (o sorgente riga per riga in una sessione interattiva)
#   4. Il risultato è scritto in dev/function-reference.md
# ==============================================================================

# --- Configurazione -----------------------------------------------------

# Se TRUE, esegue anche chiamate reali (richiede rete/credenziali OPAS) e
# stampa str() dell'output. Se FALSE, produce solo firma + help documentato.
RUN_LIVE_CALLS <- TRUE

# Percorso del file con le credenziali OPAS, usato solo se RUN_LIVE_CALLS è
# TRUE. Il file NON fa parte del repo (va in .gitignore) e deve definire un
# oggetto opas_config con i campi user/password, ad es.:
#
#   opas_config <- list(user = "...", password = "...")
#
# Imposta a NULL o "" per saltare il login (utile se sei già autenticato
# in sessione, o se RUN_LIVE_CALLS è FALSE).
OPAS_CONFIG_PATH <- "/u/arpa/bonafeg/src/complements/Data_extraction/R_scripts/etc/config_secrets.R"

# Valori di esempio noti/funzionanti (da dev/vignette.md e test del pacchetto)
EXAMPLE_STATION_ID <- 1167
EXAMPLE_SERIES_ID  <- 12900
EXAMPLE_START       <- "2024-03-01T00:00:00"
EXAMPLE_END         <- "2024-05-31T23:59:59"
EXAMPLE_YEAR        <- 2024

# Funzioni da documentare: nome + espressione di esempio (o NULL se nessuna
# chiamata di esempio è sicura/sensata per quella funzione)
funs_to_document <- list(
  opas_stations = list(
    example = quote(opas_stations())
  ),
  opas_series = list(
    example = quote(opas_series(station = EXAMPLE_STATION_ID))
  ),
  opas_parameters = list(
    example = quote(opas_parameters())
  ),
  opas_get_data = list(
    example = quote(opas_get_data(series_id = EXAMPLE_SERIES_ID,
                                  start = EXAMPLE_START,
                                  end   = EXAMPLE_END))
  ),
  opas_get_year = list(
    example = quote(opas_get_year(station = EXAMPLE_STATION_ID,
                                  year    = EXAMPLE_YEAR))
  ),
  opas_convert = list(
    example = NULL  # richiede un data.frame già scaricato: gestito a parte sotto
  ),
  opas_convert_historical = list(
    example = NULL  # idem
  ),
  opas_campaigns = list(
    # opas_campaigns() richiede station_id: non esiste un elenco generale
    example = quote(opas_campaigns(station_id = EXAMPLE_STATION_ID))
  ),
  opas_sites = list(
    # opas_sites() non accetta argomenti di filtro: restituisce tutti i siti
    example = quote(opas_sites())
  ),
  opas_annual_stats = list(
    example = quote(opas_annual_stats(station = EXAMPLE_STATION_ID,
                                      year    = EXAMPLE_YEAR))
  )
)

# --- Setup ----------------------------------------------------------------

if (!requireNamespace("tools", quietly = TRUE)) {
  stop("Il pacchetto 'tools' (base R) non è disponibile.")
}
library(tools)

# Determina la cartella dello script, per scrivere l'output lì accanto
# indipendentemente dalla working directory da cui viene lanciato Rscript.
get_script_dir <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- sub("^--file=", "", args[grepl("^--file=", args)])
  if (length(file_arg) == 1 && nzchar(file_arg)) {
    return(dirname(normalizePath(file_arg)))
  }
  # Fallback per sessioni interattive/RStudio: usa la working directory
  # corrente, assumendo che sia dev/ o la root del repo.
  if (basename(getwd()) == "dev") return(getwd())
  if (dir.exists("dev")) return(file.path(getwd(), "dev"))
  getwd()
}
script_dir <- get_script_dir()
repo_root  <- dirname(script_dir)  # assume che lo script viva in <repo>/dev/
out_path   <- file.path(script_dir, "function-reference.md")

# Apri subito il file di output e scrivi un log diagnostico: così, anche se
# il caricamento del pacchetto fallisce più sotto, resta un file leggibile
# con scritto ESATTAMENTE cosa è andato storto, invece di nessun file.
con <- file(out_path, open = "wt", encoding = "UTF-8")
w <- function(...) cat(..., "\n", file = con, sep = "")
finalize_and_stop <- function(msg) {
  w("# ERRORE — script interrotto")
  w("")
  w(msg)
  w("")
  w("Working directory al momento dell'esecuzione: ", getwd())
  w("Cartella script rilevata: ", script_dir)
  close(con)
  stop(msg, call. = FALSE)
}

message("Working directory corrente: ", getwd())
message("Cartella script rilevata: ", script_dir)
message("Output previsto in: ", out_path)

# Prova a caricare ropas: prima come pacchetto installato, poi via devtools
# lavorando dalla root del repo (presunta = cartella padre di dev/).
pkg_loaded <- requireNamespace("ropas", quietly = TRUE)
if (!pkg_loaded) {
  if (!requireNamespace("devtools", quietly = TRUE)) {
    finalize_and_stop(paste(
      "Il pacchetto 'ropas' non e' installato e 'devtools' non e'",
      "disponibile per caricarlo dal sorgente con load_all().",
      "Installa devtools (install.packages('devtools')) oppure installa",
      "ropas, poi rilancia lo script."
    ))
  }
  message("ropas non risulta installato: provo devtools::load_all('", repo_root, "')")
  load_result <- tryCatch({
    devtools::load_all(repo_root)
    TRUE
  }, error = function(e) e)
  if (inherits(load_result, "error")) {
    finalize_and_stop(paste0(
      "devtools::load_all('", repo_root, "') e' fallito con questo errore:\n\n",
      conditionMessage(load_result),
      "\n\nVerifica che '", repo_root, "' sia davvero la root del repo ropas ",
      "(deve contenere DESCRIPTION), e che lo script si trovi in <repo>/dev/."
    ))
  }
  pkg_loaded <- TRUE
}
suppressPackageStartupMessages(library(ropas))
message("Pacchetto ropas caricato correttamente.")

on.exit(close(con), add = TRUE)

# --- Login OPAS (se richiesto) ---------------------------------------------
# Va fatto prima di qualunque chiamata reale, altrimenti ogni funzione
# risulterebbe in errore di autenticazione anziché restituire dati veri.

login_status <- "saltato (RUN_LIVE_CALLS = FALSE)"
if (RUN_LIVE_CALLS && !is.null(OPAS_CONFIG_PATH) && nzchar(OPAS_CONFIG_PATH)) {
  if (!file.exists(OPAS_CONFIG_PATH)) {
    login_status <- paste0("ERRORE: file di configurazione non trovato in '",
                           OPAS_CONFIG_PATH, "' — impostare OPAS_CONFIG_PATH ",
                           "correttamente in cima allo script.")
    message(login_status)
  } else {
    login_result <- tryCatch({
      source(OPAS_CONFIG_PATH)
      if (!exists("opas_config") || is.null(opas_config$user) ||
          is.null(opas_config$password)) {
        stop("Il file di configurazione non definisce un oggetto ",
             "'opas_config' con i campi 'user' e 'password'.")
      }
      opas_login(opas_config$user, opas_config$password)
      TRUE
    }, error = function(e) e)
    if (inherits(login_result, "error")) {
      login_status <- paste0("ERRORE durante il login: ",
                             conditionMessage(login_result))
      message(login_status)
    } else {
      login_status <- "eseguito con successo"
      message("Login OPAS eseguito con successo.")
    }
  }
} else if (RUN_LIVE_CALLS) {
  login_status <- "saltato (OPAS_CONFIG_PATH non impostato)"
  message("RUN_LIVE_CALLS è TRUE ma OPAS_CONFIG_PATH non è impostato: ",
          "le chiamate reali falliranno se serve autenticazione.")
}

w("# Riferimento funzioni ropas (generato automaticamente)")
w("")
w("Generato con `dev/extract-function-reference.R` il ", format(Sys.time()), ".")
w("Non modificare a mano: rilanciare lo script per aggiornare.")
w("")
w("Stato login OPAS: ", login_status)
w("")

# --- Prova a caricare il DB di help (.Rd) ----------------------------------

rd_db <- NULL
try({
  rd_db <- Rd_db("ropas")
}, silent = TRUE)

if (is.null(rd_db) || length(rd_db) == 0) {
  # Fallback: se lavori da sorgente con devtools, i .Rd potrebbero non
  # essere ancora installati. Prova a leggerli direttamente da man/ nella
  # root del repo rilevata sopra.
  man_dir <- file.path(repo_root, "man")
  if (dir.exists(man_dir)) {
    rd_files <- list.files(man_dir, pattern = "\\.Rd$", full.names = TRUE)
    rd_db <- setNames(lapply(rd_files, parse_Rd), basename(rd_files))
  }
}

get_rd_text <- function(fun_name) {
  rd_name <- paste0(fun_name, ".Rd")
  if (is.null(rd_db) || !rd_name %in% names(rd_db)) {
    return(NULL)
  }
  tmp <- tempfile()
  tf <- file(tmp, open = "wt", encoding = "UTF-8")
  # options = list(underline_titles = FALSE) evita che Rd2txt emetta
  # sequenze overstrike (carattere + backspace) per grassetto/sottolineato,
  # pensate per un terminale ma che in un file appaiono come "_L_i_s_t".
  Rd2txt(rd_db[[rd_name]], out = tf,
         options = list(underline_titles = FALSE))
  close(tf)
  txt <- readLines(tmp, warn = FALSE)
  unlink(tmp)
  # Rimozione di sicurezza: elimina eventuali residui di overstrike
  # (un carattere qualsiasi seguito da backspace) che dovessero comunque
  # comparire, così il testo resta pulito indipendentemente dalla versione
  # di R/tools usata per generarlo. Va ripetuto perché sequenze come
  # "_\b_\bL" (sottolineato+grassetto) richiedono più passate.
  repeat {
    new_txt <- gsub(".\\x08", "", txt, perl = TRUE)
    if (identical(new_txt, txt)) break
    txt <- new_txt
  }
  paste(txt, collapse = "\n")
}

# --- Documenta ciascuna funzione --------------------------------------------
# Ogni funzione è trattata in un proprio tryCatch: un errore su una (es. rete
# assente) non deve bloccare la documentazione delle altre né impedire la
# scrittura finale del file.

for (fun_name in names(funs_to_document)) {
  
  w("## `", fun_name, "()`")
  w("")
  
  section_result <- tryCatch({
    
    # Firma
    if (exists(fun_name, mode = "function")) {
      sig <- paste(deparse(args(get(fun_name))), collapse = "\n")
      sig <- sub("\\nNULL$", "", sig)  # args() aggiunge un NULL finale
      w("**Firma:**")
      w("```r")
      w(sig)
      w("```")
      w("")
    } else {
      w("_Funzione non trovata nel namespace caricato — verificare nome/export._")
      w("")
    }
    
    # Help documentato (Usage/Arguments/Value/Examples)
    rd_text <- get_rd_text(fun_name)
    if (!is.null(rd_text)) {
      w("**Help documentato (Rd):**")
      w("```")
      w(rd_text)
      w("```")
      w("")
    } else {
      w("_Nessuna pagina .Rd trovata per questa funzione._")
      w("")
    }
    
    # Struttura reale dell'output, se richiesto e se esiste un esempio sicuro
    example_expr <- funs_to_document[[fun_name]]$example
    if (RUN_LIVE_CALLS && !is.null(example_expr)) {
      w("**Struttura reale dell'output** (da chiamata di esempio):")
      w("```r")
      w(deparse(example_expr))
      w("```")
      result <- tryCatch(eval(example_expr), error = function(e) e)
      if (inherits(result, "error")) {
        w("```")
        w("ERRORE nell'esecuzione: ", conditionMessage(result))
        w("```")
      } else {
        tmp <- tempfile()
        tf <- file(tmp, open = "wt", encoding = "UTF-8")
        utils::capture.output(str(result, max.level = 2, list.len = 20), file = tf)
        close(tf)
        str_out <- readLines(tmp, warn = FALSE)
        unlink(tmp)
        w("```")
        w(paste(str_out, collapse = "\n"))
        w("```")
        w("")
        w("Prime righe (`head()`):")
        w("```")
        head_out <- utils::capture.output(print(utils::head(result, 5)))
        w(paste(head_out, collapse = "\n"))
        w("```")
      }
      w("")
    } else if (RUN_LIVE_CALLS && is.null(example_expr)) {
      w("_Nessun esempio automatico definito per questa funzione ",
        "(richiede input da una chiamata precedente — vedi sezione dedicata ",
        "più sotto se presente)._")
      w("")
    }
    
    w("---")
    w("")
    
  }, error = function(e) e)  # chiude tryCatch della singola funzione
  
  if (inherits(section_result, "error")) {
    w("_Errore imprevisto durante la documentazione di questa funzione: ",
      conditionMessage(section_result), "_")
    w("")
    w("---")
    w("")
  }
}

# --- Casi speciali: funzioni che dipendono da output di altre chiamate -----
# opas_convert() e opas_convert_historical() hanno bisogno di un data.frame
# prodotto da opas_get_data(). opas_campaigns() e opas_sites() sono invece
# indipendenti (nessuna richiede l'output dell'altra): opas_campaigns()
# elenca le allocazioni per una stazione e include già site_id/site_name;
# opas_sites() restituisce l'anagrafica completa dei siti. Il collegamento
# utile è mostrare come joinare le due tabelle su site_id.

if (RUN_LIVE_CALLS) {
  
  w("## Casi concatenati")
  w("")
  
  # opas_convert() su dati scaricati con opas_get_data()
  w("### `opas_convert()` applicato a `opas_get_data()`")
  w("")
  chain_result <- tryCatch({
    raw_data <- opas_get_data(series_id = EXAMPLE_SERIES_ID,
                              start = EXAMPLE_START,
                              end   = EXAMPLE_END)
    opas_convert(raw_data)
  }, error = function(e) e)
  if (inherits(chain_result, "error")) {
    w("```")
    w("ERRORE: ", conditionMessage(chain_result))
    w("```")
  } else {
    tmp <- tempfile()
    tf <- file(tmp, open = "wt", encoding = "UTF-8")
    utils::capture.output(str(chain_result, max.level = 2, list.len = 20), file = tf)
    close(tf)
    str_out <- readLines(tmp, warn = FALSE)
    unlink(tmp)
    w("```")
    w(paste(str_out, collapse = "\n"))
    w("```")
  }
  w("")
  
  # opas_convert_historical() sulla stessa serie
  w("### `opas_convert_historical()` sulla stessa serie")
  w("")
  chain_result2 <- tryCatch({
    raw_data <- opas_get_data(series_id = EXAMPLE_SERIES_ID,
                              start = EXAMPLE_START,
                              end   = EXAMPLE_END)
    opas_convert_historical(raw_data)
  }, error = function(e) e)
  if (inherits(chain_result2, "error")) {
    w("```")
    w("ERRORE: ", conditionMessage(chain_result2))
    w("```")
  } else {
    tmp <- tempfile()
    tf <- file(tmp, open = "wt", encoding = "UTF-8")
    utils::capture.output(str(chain_result2, max.level = 2, list.len = 20), file = tf)
    close(tf)
    str_out <- readLines(tmp, warn = FALSE)
    unlink(tmp)
    w("```")
    w(paste(str_out, collapse = "\n"))
    w("```")
  }
  w("")
  
  # Collegamento opas_campaigns() <-> opas_sites() tramite site_id
  w("### `opas_campaigns()` e `opas_sites()`: join su `site_id`")
  w("")
  chain_result3 <- tryCatch({
    campaigns <- opas_campaigns(station_id = EXAMPLE_STATION_ID)
    sites     <- opas_sites()
    list(campaigns = campaigns, sites = sites)
  }, error = function(e) e)
  if (inherits(chain_result3, "error")) {
    w("```")
    w("ERRORE: ", conditionMessage(chain_result3))
    w("```")
  } else {
    w("Colonne `opas_campaigns()`: ",
      paste(names(chain_result3$campaigns), collapse = ", "))
    w("")
    w("Colonne `opas_sites()`: ",
      paste(names(chain_result3$sites), collapse = ", "))
    w("")
    has_site_id <- "site_id" %in% names(chain_result3$campaigns) &&
      "site_id" %in% names(chain_result3$sites)
    w("Chiave di join `site_id` presente in entrambe: ", has_site_id)
  }
  w("")
}

# --- Colonne condivise tra funzioni (per capire i join) ---------------------

if (RUN_LIVE_CALLS) {
  w("## Colonne per funzione (per identificare le chiavi di join)")
  w("")
  for (fun_name in c("opas_stations", "opas_series", "opas_parameters",
                     "opas_campaigns", "opas_sites")) {
    result <- tryCatch(eval(funs_to_document[[fun_name]]$example),
                       error = function(e) e)
    w("- **", fun_name, "()**: ",
      if (inherits(result, "error")) {
        paste("ERRORE:", conditionMessage(result))
      } else {
        paste(names(result), collapse = ", ")
      })
  }
  w("")
}

# --- Dataset di esempio inclusi nel pacchetto -------------------------------

w("## Dataset inclusi nel pacchetto (utilizzabili senza rete)")
w("")
pkg_data <- tryCatch(data(package = "ropas")$results, error = function(e) NULL)
if (!is.null(pkg_data) && nrow(pkg_data) > 0) {
  for (i in seq_len(nrow(pkg_data))) {
    w("- `", pkg_data[i, "Item"], "`: ", pkg_data[i, "Title"])
  }
} else {
  w("_Nessun dataset trovato in `data/`._")
}
w("")

message("Fatto. File scritto in: ", normalizePath(out_path))