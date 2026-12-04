# ropas 0.3.0 – TODO

## Obiettivo

Portare `ropas` da client sperimentale a strumento affidabile per
l'acquisizione, il controllo e la preparazione dei dati OPAS.

Lo sviluppo sarà guidato da vignette end-to-end che esercitano, con
interazioni minime, le API OPAS reali.

## Principi

- mantenere compatibilità con l'API pubblica della versione 0.2.0;
- separare test offline, contract test e vignette live;
- limitare numero e volume delle richieste effettuate durante la build;
- non includere mai credenziali, token o header HTTP nell'output;
- trasformare ogni problema osservato nelle vignette in un test automatico.

---

## Fase 1 – Vignetta introduttiva live

- [ ] Creare `vignettes/getting-started-opas.Rmd`.
- [ ] Documentare autenticazione tramite variabili d'ambiente:
  - `OPAS_USER`;
  - `OPAS_PASSWORD`.
- [x] Aggiungere i due repository secrets in GitHub Actions.
- [x] Passare i secrets al workflow `pkgdown.yaml`.
- [ ] Verificare che la vignetta funzioni anche senza credenziali.
- [ ] Eseguire una richiesta minima:
  - catalogo relativo alla regione `"06"`;
  - selezione di una singola serie;
  - download di massimo 24 ore.
- [ ] Non mostrare l'oggetto restituito da `opas_login()`.
- [ ] Chiudere la sessione con `opas_logout()`.
- [ ] Verificare che l'HTML pubblicato non contenga token o credenziali.
- [ ] Aggiungere la vignetta alla sezione `articles` di `_pkgdown.yml`.

### Criterio di completamento

La vignetta viene costruita da `pkgdown` e pubblicata sul sito usando
dati OPAS reali, con traffico minimo e senza informazioni riservate.

---

## Fase 2 – Contratto dell'API pubblica

- [ ] Inventariare funzioni esportate, argomenti e output.
- [ ] Decidere se esportare `opas_refresh()`.
- [ ] Confermare che `opas_request()` resti interno.
- [ ] Documentare colonne obbligatorie e opzionali.
- [ ] Definire la politica di compatibilità fino alla versione 1.0.
- [ ] Aggiungere snapshot o contract test per gli output pubblici.

---

## Fase 3 – Robustezza delle richieste

- [ ] Introdurre condizioni classificate:
  - `ropas_auth_error`;
  - `ropas_http_error`;
  - `ropas_rate_limit_error`;
  - `ropas_parse_error`;
  - `ropas_conversion_error`;
  - `ropas_partial_error`.
- [ ] Aggiungere timeout configurabile.
- [ ] Aggiungere retry esponenziale per HTTP 429, 502, 503 e 504.
- [ ] Rispettare l'header `Retry-After`.
- [ ] Impostare `User-Agent: ropas/<version>`.
- [ ] Verificare che errori e log non contengano credenziali o token.
- [ ] Supportare `failure = c("stop", "warn", "collect")` nelle
      operazioni composte.

---

## Fase 4 – Vignetta qualità e completezza

- [ ] Creare `vignettes/quality-and-completeness.Rmd`.
- [ ] Implementare `opas_filter_validity()`.
- [ ] Gestire esplicitamente:
  - `measure_code`;
  - `auto_validity_code`;
  - `post_validity_code`;
  - `final_validity_code`.
- [ ] Implementare `opas_completeness()`.
- [ ] Distinguere serie orarie e giornaliere.
- [ ] Gestire anni bisestili e cambio dell'ora.
- [ ] Riportare almeno:
  - valori attesi;
  - valori osservati;
  - valori validi;
  - percentuale di completezza.
- [ ] Validare il workflow su una serie OPAS reale.
- [ ] Convertire i casi osservati in fixture e test offline.

---

## Fase 5 – Metadati e disponibilità

- [ ] Implementare `opas_join_metadata()`.
- [ ] Evitare duplicazioni molti-a-molti inattese.
- [ ] Valutare e, se sostenibile dall'API, implementare
      `opas_availability()`.
- [ ] Documentare copertura temporale, unità e provenienza dei metadati.
- [ ] Integrare gli esempi nella vignetta qualità e completezza.

---

## Fase 6 – Vignetta conversione delle unità

- [ ] Creare `vignettes/unit-conversion.Rmd`.
- [ ] Verificare `opas_convert()` su dati reali.
- [ ] Verificare `opas_convert_historical()` su dati reali.
- [ ] Gestire:
  - intervalli sovrapposti;
  - lacune nella cronologia;
  - estremi inclusivi;
  - fattori mancanti o multipli;
  - intervalli aperti.
- [ ] Aggiungere `strict = TRUE`.
- [ ] Produrre errori espliciti per conversioni ambigue.
- [ ] Trasformare i casi reali in test offline.

---

## Fase 7 – Vignetta sincronizzazione incrementale

- [ ] Creare `vignettes/incremental-synchronisation.Rmd`.
- [ ] Definire la chiave naturale delle misure.
- [ ] Verificare:
  - `opas_sync_series()`;
  - `opas_sync_station()`;
  - `opas_sync_region()`.
- [ ] Documentare con precisione la semantica di `since`.
- [ ] Garantire ordinamento deterministico e deduplicazione.
- [ ] Verificare l'idempotenza della sincronizzazione.
- [ ] Aggiungere contract test live dedicati.

---

## Fase 8 – Vignetta statistiche annuali

- [ ] Creare `vignettes/annual-statistics.Rmd`.
- [ ] Verificare `opas_get_year()` su una serie reale.
- [ ] Verificare `opas_annual_stats()`.
- [ ] Confrontare statistiche OPAS e statistiche calcolate dai dati.
- [ ] Decidere il comportamento per serie native giornaliere richieste
      con risoluzione oraria.
- [ ] Documentare requisiti di completezza e limiti interpretativi.

---

## Fase 9 – Test e CI

- [ ] Mantenere i test ordinari completamente offline.
- [ ] Aggiungere fixture JSON anonimizzate.
- [ ] Ampliare i contract test live per:
  - range personalizzati orari;
  - range personalizzati giornalieri;
  - `opas_campaigns(at = ...)`;
  - `opas_sync_station()`.
- [ ] Mantenere contract test e build pkgdown come workflow separati.
- [ ] Eseguire i contract test anche su schedulazione settimanale.
- [ ] Raggiungere almeno:
  - 85% di coverage complessiva;
  - 95% per parser e conversioni.
- [ ] Verificare `R CMD check` su release, devel e oldrel-1.

---

## Fase 10 – Preparazione del rilascio

- [ ] Aggiornare README e reference pkgdown.
- [ ] Aggiornare `NEWS.md`.
- [ ] Scrivere la guida di migrazione 0.2.0 → 0.3.0.
- [ ] Verificare che tutte le funzioni esportate siano documentate.
- [ ] Verificare che tutte le vignette siano incluse nell'indice.
- [ ] Eseguire `devtools::check()`.
- [ ] Eseguire `pkgdown::check_pkgdown()`.
- [ ] Eseguire i contract test live.
- [ ] Impostare `Version: 0.3.0`.
- [ ] Creare tag `v0.3.0`.
- [ ] Pubblicare la release GitHub.

---

## Fuori ambito per la 0.3.0

- dataset D, finché non saranno disponibili endpoint adeguati;
- cache persistente;
- backend Arrow o DuckDB;
- parallelizzazione dei download;
- reporting grafico;
- integrazione diretta con `sf`.