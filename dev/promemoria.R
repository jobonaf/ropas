# 1. Rigenera documentazione e NAMESPACE
devtools::document()

# 2. Carica il pacchetto aggiornato senza installarlo
devtools::load_all()

# 3. Esegui i controlli
devtools::check()

# 4. Costruisci il tarball sorgente
devtools::build()

# 5. Login
source("~/src/carminio/etc/config_secrets.R")
opas_login(opas_config$user, opas_config$password)

# 6. Package coverage
covr::package_coverage()