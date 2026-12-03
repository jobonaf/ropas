# Piano vignette — pacchetto `ropas`

Questo documento guida la scrittura delle 6 vignette del pacchetto. Non è
destinato al pacchetto compilato: vive in `dev/` come riferimento di lavoro
e va aggiornato mano a mano che le vignette prendono forma.

> **Nota**: per le firme esatte, gli argomenti e la struttura reale
> dell'output di ogni endpoint, fare riferimento a
> `dev/function-reference.md` (generato da `dev/extract-function-reference.R`)
> anziché fidarsi degli argomenti citati qui nel testo, che sono a scopo
> illustrativo e possono non essere aggiornati rispetto all'ultima versione
> del pacchetto.

## Indice delle vignette

| # | File | Titolo | Endpoint chiave | Dati |
|---|---|---|---|---|
| 1 | `getting-started.Rmd` | Esplorare la rete OPAS | `opas_stations()`, `opas_series()`, `opas_parameters()` | reale |
| 2 | `working-with-data.Rmd` | Scaricare e analizzare serie storiche | `opas_get_data()`, `opas_convert()` | reale |
| 3 | `regional-analysis.Rmd` | Analisi su scala regionale | `opas_get_year()`, `opas_convert()` | pre-calcolata |
| 4 | `mobile-campaigns.Rmd` | Campagne con laboratori mobili | `opas_campaigns()`, `opas_sites()`, `opas_get_data()` | reale |
| 5 | `spatial-indicators.Rmd` | Indicatori annuali su mappa | `opas_annual_stats()`, `sf` | pre-calcolata |
| 6 | `unit-conversion.Rmd` | Conversione delle unità di misura | `opas_convert()`, `opas_convert_historical()` | reale |

L'ordine 1→6 è anche l'ordine di lettura consigliato: dalla scoperta della
rete fino ai casi d'uso avanzati. `getting-started.Rmd` è il prerequisito
concettuale per tutte le altre.

## Contenuto di ciascuna vignette

Schede sintetiche: cosa deve coprire ciascuna vignette e come si articola,
seguendo lo scheletro standard descritto più sotto.

### 1. `getting-started.Rmd` — Esplorare la rete OPAS

- **Scopo**: presentare i concetti base della rete OPAS e i tre endpoint
  di anagrafica, così che tutte le altre vignette possano darli per noti.
- **Contenuto**: cos'è una stazione (`opas_stations()`), cos'è una serie
  temporale e come si lega a stazione e parametro (`opas_series()`), come
  interrogare l'elenco dei parametri disponibili (`opas_parameters()`).
  Chiudere con un mini-esempio che combina i tre endpoint per rispondere
  a una domanda concreta ("quali serie di O3 sono disponibili a
  Brugnera?").
- **Non deve fare**: scaricare dati di misura (quello è compito della
  vignette 2) né entrare nella conversione delle unità.

### 2. `working-with-data.Rmd` — Scaricare e analizzare serie storiche

- **Scopo**: insegnare il ciclo base download → conversione → analisi su
  una singola serie storica.
- **Contenuto**: `opas_get_data()` per scaricare una serie (usando
  `series_id` individuato come in vignette 1), un esempio minimo di
  `opas_convert()` per ottenere valori in unità fisiche, un grafico
  temporale semplice della serie convertita.
- **Non deve fare**: approfondire i dettagli di `opas_convert()` (fattori
  storici, cambi di fattore) — quello è compito di vignette 6. Qui basta
  mostrare che esiste e come si usa nel caso standard.

### 3. `regional-analysis.Rmd` — Analisi su scala regionale

- **Scopo**: mostrare come estendere il flusso a più stazioni/serie
  contemporaneamente, per un'analisi di scala regionale su un anno.
- **Contenuto**: `opas_get_year()` per scaricare un anno di dati su un
  insieme di stazioni, conversione in batch con `opas_convert()`,
  aggregazione e confronto tra stazioni (es. medie annuali, boxplot per
  stazione). Dati pre-calcolati: prima chunk deve spiegare che il
  download è stato fatto in anticipo via script e indicarne il percorso.
- **Non deve fare**: entrare in dettagli spaziali (mappe, `sf`) — quello
  è compito di vignette 5, anche se i dati di partenza possono coincidere.

### 4. `mobile-campaigns.Rmd` — Campagne con laboratori mobili

- **Scopo**: coprire il caso d'uso delle campagne temporanee con
  laboratori mobili, distinto dalla rete fissa.
- **Contenuto**: `opas_campaigns(station_id = ...)` per elencare le
  allocazioni di campagna di una stazione (include già `site_id`/
  `site_name`), `opas_sites()` per l'anagrafica completa dei siti
  (coordinate, comune, provincia — nessun filtro per campagna: va
  incrociata con `opas_campaigns()` tramite `site_id`),
  `opas_get_data()` per scaricare le misure di una serie legata al sito
  di campagna. Evidenziare le differenze pratiche rispetto alle stazioni
  fisse (durata limitata dell'allocazione, siti non permanenti).
- **Non deve fare**: ripetere la spiegazione generale di `opas_get_data()`
  già data in vignette 2 — qui va data per nota, focus solo su
  `opas_campaigns()`/`opas_sites()` e sul loro join.

### 5. `spatial-indicators.Rmd` — Indicatori annuali su mappa

- **Scopo**: portare l'utente dagli indicatori annuali puntuali a una
  loro visualizzazione geografica (non a una stima spaziale continua).
- **Contenuto**: `opas_annual_stats()` per calcolare indicatori annuali
  regolamentari per stazione, conversione delle stazioni in oggetto `sf`
  (join tra indicatori e coordinate), mappa tematica semplice con
  `ggplot2`+`sf` (es. media annuale per stazione). Dati pre-calcolati:
  stessa nota di trasparenza sulla vignette 3.
- **Non deve fare**: introdurre tecniche geostatistiche avanzate
  (interpolazione, kriging) — la vignette si limita alla visualizzazione
  puntuale, non alla stima spaziale continua.

### 6. `unit-conversion.Rmd` — Conversione delle unità di misura

- **Scopo**: approfondimento tecnico dedicato alla conversione delle
  unità, per chi deve gestire casi non banali.
- **Contenuto**: richiamo rapido di `opas_convert()` nel caso semplice
  (già visto in vignette 2), poi il caso con cambio di fattore nel tempo
  con `opas_convert_historical()`: perché serve, come cambia il risultato
  rispetto a un fattore fisso, esempio con una serie che attraversa un
  cambio di fattore (es. serie 12900, cambio 1 aprile). Discutere anche
  il comportamento in caso di fattore mancante (errore esplicito).
- **Non deve fare**: reintrodurre da zero i concetti di stazione/serie —
  presuppone che il lettore arrivi da vignette 2 o comunque conosca già
  `opas_get_data()`.

## Criterio dati reali vs pre-calcolati

- **Dati reali (chiamate API dal vivo)**: vignette 1, 2, 4, 6. Sono quelle
  con volumi di dati piccoli, endpoint stabili, e dove vedere la chiamata
  API dal vivo ha valore didattico diretto (l'utente deve imparare a fare
  quella chiamata lui stesso).
- **Dati pre-calcolati (`readRDS`, come da prassi CRAN)**: vignette
  3 e 5. Coinvolgono cicli su più stazioni/anni o elaborazioni spaziali
  pesanti (`sf`), che renderebbero il check CRAN lento o fragile in assenza
  di rete. Anche se non esiste ancora una vignette scritta con questo
  pattern, è l'approccio raccomandato per CRAN quando l'esecuzione
  richiede tempo o rete: i dati vanno scaricati una volta in uno script
  separato (`data-raw/vignette-data.R` o analogo) e salvati come `.rds` in
  `vignettes/data/`.
- In ogni vignette con dati pre-calcolati, la prima chunk deve dichiarare
  esplicitamente che i dati sono stati scaricati in anticipo e indicare
  dove si trova lo script di generazione, così il lettore capisce che può
  riprodurlo con una chiamata reale.

## Dipendenze tra vignette

```
getting-started.Rmd (concetti base: stazioni, serie, parametri)
    │
    ├──> working-with-data.Rmd (scaricare + opas_convert)
    │        │
    │        ├──> regional-analysis.Rmd (estende a opas_get_year, multi-stazione)
    │        └──> unit-conversion.Rmd (approfondisce opas_convert/opas_convert_historical)
    │
    ├──> mobile-campaigns.Rmd (introduce opas_campaigns/opas_sites, riusa opas_get_data)
    │
    └──> spatial-indicators.Rmd (richiede opas_get_year o opas_annual_stats + sf)
```

Regole pratiche:
- Ogni vignette successiva alla prima può assumere che il lettore conosca
  già i concetti di `station_id` / `series_id` / `parameter` introdotti in
  `getting-started.Rmd` — non vanno ripetuti da capo.
- `unit-conversion.Rmd` approfondisce un argomento solo accennato in
  `working-with-data.Rmd`: lì basta un esempio minimo di `opas_convert()`,
  qui va il trattamento esteso (fattori storici, `opas_convert_historical()`,
  edge case del cambio fattore a metà serie).
- `spatial-indicators.Rmd` può riusare gli stessi dati pre-calcolati di
  `regional-analysis.Rmd` se la copertura stazioni/anni coincide, per
  evitare di generare due dataset diversi per lo stesso periodo.

## Struttura standard di ogni vignette

Ogni `.Rmd` segue questo scheletro (adattando le sezioni al contenuto):

1. **Header YAML**: title, output (`rmarkdown::html_vignette`), vignette
   engine/encoding standard `knitr`, `vignette: >` con `%\VignetteIndexEntry`.
2. **Introduzione (2-4 frasi)**: cosa imparerà il lettore, perché è utile,
   quali endpoint useremo. Niente premesse generiche su OPAS ripetute in
   ogni vignette — un rimando a `getting-started.Rmd` basta.
3. **Setup**: `library(ropas)`, eventuale `library(sf)` etc. Se dati
   pre-calcolati: chunk che carica il `.rds` con un commento esplicito.
4. **Corpo**: 2-4 sezioni tematiche, ciascuna con codice eseguibile e
   1-2 frasi di commento prima/dopo, mai un muro di codice senza testo
   che lo introduce.
5. **Interpretazione dei risultati**: almeno un paragrafo che commenta
   l'output (tabella o grafico), non solo lo mostra.
6. **Prossimi passi**: chiusura breve con link alla vignette successiva
   nella catena di dipendenze, se pertinente.

## Stile e tono

- Inglese tecnico, colloquiale ma preciso — coerente con il resto della
  documentazione del pacchetto (help `roxygen2`, README), per non creare
  dissonanza linguistica all'interno dello stesso pacchetto CRAN.
- Frasi brevi. Un concetto per frase. Evitare subordinate annidate.
- Codice sempre commentato quando introduce un endpoint per la prima
  volta; non ripetere commenti ovvi nelle chiamate successive allo stesso
  endpoint.
- Preferire esempi con dati/stazioni reali della rete FVG quando possibile
  (es. `station_id = 1167`, `series_id = 12900`, già usati nei test), per
  coerenza tra test, esempi `roxygen2` e vignette.
- Grafici: `ggplot2` con tema minimale coerente in tutte le vignette
  (stesso tema, stessa palette) — da definire una volta sola, non
  reinventare lo stile in ogni file.
- Tabelle: `knitr::kable()` per output semplice; evitare dipendenze
  aggiuntive (`gt`, `DT`) a meno che non aggiungano valore reale.
- Nessuna promessa implicita di dati "in tempo reale" nel testo di
  vignette 3 e 5, dato che i dati lì sono pre-calcolati.

> **Nota per il futuro — versione italiana/bilingue**: la platea dei
> tecnici ARPA trarrebbe beneficio da una versione in italiano, ma
> scrivere le vignette ufficiali del pacchetto in italiano creerebbe una
> dissonanza con il resto della documentazione (in inglese). Per ora si
> procede solo in inglese nel pacchetto; da valutare in un secondo
> momento come gestire una modalità bilingue — ad esempio vignette
> italiane "gemelle" (`getting-started-it.Rmd`), oppure una guida
> italiana parallela fuori dal pacchetto (in `dev/` o in un sito
> `pkgdown` separato, non incluso nel build CRAN).

## Checklist di completamento per vignette

- [ ] Header YAML corretto e voce in `DESCRIPTION`/`Suggests` se servono
      pacchetti aggiuntivi (`sf`, `ggplot2`, `knitr`, `rmarkdown`)
- [ ] Build locale con `devtools::build_vignettes()` senza errori/warning
- [ ] Tempo di build ragionevole (vignette con dati reali: verificare che
      non dipendano da endpoint lenti o instabili)
- [ ] Nessuna credenziale o token hardcoded nel codice mostrato
- [ ] Cross-reference alle altre vignette coerenti con lo schema di
      dipendenze sopra
- [ ] Rilettura per coerenza terminologica (stessi nomi di parametri
      usati in `getting-started.Rmd`)

## Prossimi passi operativi

1. Definire il tema `ggplot2` condiviso e lo script `data-raw/` per i
   dati pre-calcolati (serve prima di scrivere vignette 3 e 5).
2. Scrivere `getting-started.Rmd` per prima, essendo il prerequisito
   concettuale di tutte le altre.
3. Procedere nell'ordine 2 → 4 → 6 (dati reali) e poi 3 → 5
   (pre-calcolate), oppure in parallelo se comodo, rispettando comunque
   le dipendenze concettuali sopra descritte.
4. Valutare in un secondo momento la modalità bilingue (vedi nota nella
   sezione "Stile e tono") una volta completata la prima versione in
   inglese.