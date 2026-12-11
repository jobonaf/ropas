# Per cominciare

## Introduzione

`ropas` è un pacchetto R che permette di accedere ai servizi web OPAS,
dedicati ai dati del monitoraggio ambientale.

Con poche istruzioni è possibile:

- consultare il catalogo delle serie di monitoraggio;
- individuare una stazione e un parametro;
- scaricare misure orarie o aggregazioni giornaliere;
- verificare i codici di validità delle osservazioni;
- convertire i valori nelle unità di misura previste per la
  rendicontazione;
- recuperare dati relativi a periodi temporali specifici.

Questa guida presenta un primo esempio completo, utilizzando le misure
di ozono di una stazione del Friuli-Venezia Giulia. Le diverse
operazioni vengono illustrate passo dopo passo.

Gli esempi che interrogano OPAS richiedono credenziali valide. Il
pacchetto usa variabili d’ambiente e non stampa password o token. Se le
credenziali non sono disponibili, i chunk che richiedono l’accesso al
servizio vengono saltati e la vignetta può comunque essere generata.

## Installazione e caricamento

Il pacchetto può essere installato da GitHub con `pak`:

``` r

# install.packages("pak")
pak::pak("jobonaf/ropas")
```

Una volta installato, è sufficiente caricarlo:

``` r

library(ropas)
```

## Accesso al servizio OPAS

È consigliabile memorizzare nome utente e password nel file privato
`.Renviron`:

``` text
OPAS_USER=your-user
OPAS_PASSWORD=your-password
```

Dopo aver modificato `.Renviron`, riavviare R. È possibile verificare la
presenza delle variabili senza visualizzarne il contenuto:

``` r

stopifnot(
  nzchar(Sys.getenv("OPAS_USER")),
  nzchar(Sys.getenv("OPAS_PASSWORD"))
)
```

Non inserire mai `.Renviron`, password o token in un repository Git.

[`opas_auth()`](https://jobonaf.github.io/ropas/reference/opas_auth.md)
crea un oggetto di autenticazione esplicito, da passare alle funzioni
che interrogano OPAS:

``` r

auth <- opas_auth(
  Sys.getenv("OPAS_USER"),
  Sys.getenv("OPAS_PASSWORD")
)
```

## Consultare il catalogo delle serie

Una serie identifica le misure di un parametro effettuate in una
specifica stazione, con una determinata frequenza di acquisizione.
[`opas_series()`](https://jobonaf.github.io/ropas/reference/opas_series.md)
permette di consultare il catalogo per regione ISTAT o per stazione.

Per ottenere le serie disponibili in Friuli-Venezia Giulia si usa il
codice ISTAT `"06"`:

``` r

series_fvg <- opas_series(region = "06", auth = auth)

nrow(series_fvg)
#> [1] 4471
```

``` r

series_fvg |>
  dplyr::select(
    series_id,
    station_name,
    parameter_name,
    parameter_unit,
    parameter_cadence_type_desc,
    series_active
  ) |>
  utils::head(6) |>
  knitr::kable(
    col.names = c(
      "ID serie", "Stazione", "Parametro",
      "Unità", "Frequenza", "Attiva"
    ),
    caption = "Esempio di serie disponibili in Friuli-Venezia Giulia"
  )
```

| ID serie | Stazione   | Parametro | Unità | Frequenza   | Attiva |
|---------:|:-----------|:----------|:------|:------------|:-------|
|      123 | MM-TS (TS) | NOx       | ppb   | oraria      | FALSE  |
|      124 | MM-TS (TS) | NO        | ppb   | oraria      | FALSE  |
|      125 | MM-TS (TS) | NO2       | ppb   | oraria      | FALSE  |
|      397 | MM-TS (TS) | O3        | ppb   | oraria      | FALSE  |
|      436 | MM-TS (TS) | Pressione | hPa   | oraria      | FALSE  |
|      133 | MM-TS (TS) | PM10      | µg/m³ | giornaliera | FALSE  |

Esempio di serie disponibili in Friuli-Venezia Giulia {.table}

I campi principali sono:

- `series_id`: identificativo utilizzato per richiedere i dati;
- `station_name`: nome della stazione;
- `parameter_name`: parametro misurato;
- `parameter_unit`: unità dei valori originali;
- `parameter_cadence_type_desc`: frequenza di acquisizione;
- `series_active`: stato della serie nel catalogo.

## Selezionare una serie

Gli esempi successivi utilizzano la serie `12900`, relativa alle misure
di ozono presso la stazione **Brugnera - via Villa Varda**. I valori
originali sono espressi in `ppb`; l’unità prevista per la conversione è
`µg/m³`.

``` r

series_id <- 12900L

keep <- !is.na(series_fvg$series_id) &
  series_fvg$series_id == series_id

selected_series <- series_fvg[keep, ]

selected_series |>
  dplyr::select(
    series_id,
    station_name,
    parameter_name,
    parameter_unit,
    parameter_conv_unit,
    series_active
  ) |>
  knitr::kable(
    col.names = c(
      "ID serie", "Stazione", "Parametro",
      "Unità originale", "Unità di conversione", "Attiva"
    ),
    caption = "Serie selezionata"
  )
```

| ID serie | Stazione | Parametro | Unità originale | Unità di conversione | Attiva |
|---:|:---|:---|:---|:---|:---|
| 12900 | Brugnera - via Villa Varda | O3 | ppb | µg/m³ | TRUE |

Serie selezionata {.table}

## Scaricare le osservazioni

[`opas_get_data()`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
può scaricare le ultime ore, le ultime aggregazioni giornaliere oppure
un intervallo definito dall’utente. Scarichiamo le ultime 24 ore della
serie selezionata:

``` r

o3_raw <- opas_get_data(
  series_id = series_id,
  last_hours = 24L,
  auth = auth
)

nrow(o3_raw)
#> [1] 24
```

``` r

o3_raw |>
  dplyr::select(
    datetime,
    value_raw,
    parameter_unit,
    measure_perc
  ) |>
  utils::head(8) |>
  dplyr::mutate(
    datetime = format(datetime, "%d/%m/%Y %H:%M"),
    value_raw = round(value_raw, 2),
    measure_perc = round(measure_perc, 1)
  ) |>
  knitr::kable(
    col.names = c(
      "Data e ora", "Valore", "Unità", "Copertura (%)"
    ),
    caption = "Prime osservazioni di ozono"
  )
```

| Data e ora       | Valore | Unità | Copertura (%) |
|:-----------------|-------:|:------|--------------:|
| 10/12/2026 17:00 |    2.5 | ppb   |            98 |
| 10/12/2026 18:00 |    2.0 | ppb   |            98 |
| 10/12/2026 19:00 |    1.6 | ppb   |            98 |
| 10/12/2026 20:00 |    2.1 | ppb   |            97 |
| 10/12/2026 21:00 |    1.2 | ppb   |            98 |
| 10/12/2026 22:00 |    1.5 | ppb   |            98 |
| 10/12/2026 23:00 |    1.4 | ppb   |            98 |
| 11/12/2026 00:00 |    0.8 | ppb   |            97 |

Prime osservazioni di ozono {.table}

`datetime` è un oggetto `POSIXct` nel fuso fisso `Etc/GMT-1` (UTC+1).
`value_raw` corrisponde a `measure_value` nella risposta OPAS.

## Controllare la validità

`post_validity_code` distingue:

- `0`: misura valida;
- `1`: misura ricostruita;
- valori negativi: misura non valida.

``` r

validity_summary <- as.data.frame(
  table(o3_raw$post_validity_code, useNA = "ifany")
)

names(validity_summary) <- c("Codice", "Numero osservazioni")

knitr::kable(
  validity_summary,
  caption = "Distribuzione dei codici di validità"
)
```

| Codice | Numero osservazioni |
|:-------|--------------------:|
| -4     |                   1 |
| 0      |                  23 |

Distribuzione dei codici di validità {.table}

Manteniamo le misure valide e ricostruite:

``` r

o3_valid <- o3_raw[
  !is.na(o3_raw$post_validity_code) &
    o3_raw$post_validity_code >= 0L,
]

nrow(o3_valid)
#> [1] 23
```

Il risultato conserva anche `measure_code`, `auto_validity_code` e
`final_validity_code`. La loro interpretazione deve tenere conto delle
indicazioni del fornitore e della finalità dell’elaborazione.

## Convertire i valori

[`opas_convert()`](https://jobonaf.github.io/ropas/reference/opas_convert.md)
recupera i metadati di conversione e aggiunge:

- `value`: valore convertito;
- `parameter_unit_conv`: unità del valore convertito.

``` r

o3 <- opas_convert(o3_valid, auth = auth)

o3 |>
  dplyr::select(
    datetime,
    value_raw,
    value,
    parameter_unit_conv
  ) |>
  utils::head(8) |>
  dplyr::mutate(
    datetime = format(datetime, "%d/%m/%Y %H:%M"),
    value_raw = round(value_raw, 2),
    value = round(value, 2)
  ) |>
  knitr::kable(
    col.names = c(
      "Data e ora", "Valore originale (ppb)",
      "Valore convertito (µg/m³)", "Unità"
    ),
    caption = "Confronto tra valori originali e convertiti"
  )
```

| Data e ora       | Valore originale (ppb) | Valore convertito (µg/m³) | Unità |
|:-----------------|-----------------------:|--------------------------:|:------|
| 10/12/2026 17:00 |                    2.5 |                       5.0 | µg/m³ |
| 10/12/2026 18:00 |                    2.0 |                       4.0 | µg/m³ |
| 10/12/2026 19:00 |                    1.6 |                       3.2 | µg/m³ |
| 10/12/2026 20:00 |                    2.1 |                       4.2 | µg/m³ |
| 10/12/2026 21:00 |                    1.2 |                       2.4 | µg/m³ |
| 10/12/2026 22:00 |                    1.5 |                       3.0 | µg/m³ |
| 10/12/2026 23:00 |                    1.4 |                       2.8 | µg/m³ |
| 11/12/2026 00:00 |                    0.8 |                       1.6 | µg/m³ |

Confronto tra valori originali e convertiti {.table}

La conversione corrente è adatta a periodi recenti che non attraversano
variazioni del fattore. Per periodi storici più estesi usare
[`opas_convert_historical()`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md):

``` r

o3_historical <- opas_convert_historical(o3_raw, auth = auth)
```

## Altre modalità di scarico

Le ultime sette aggregazioni giornaliere:

``` r

opas_get_data(
  series_id,
  last_days = 7L,
  auth = auth
)
```

Le misure orarie del 1° marzo 2024:

``` r

opas_get_data(
  series_id,
  start = "2024-03-01T00:00:00",
  end = "2024-03-01T23:59:59",
  auth = auth
)
```

Le aggregazioni giornaliere di marzo 2024:

``` r

opas_get_data(
  series_id,
  start = "2024-03-01T00:00:00",
  end = "2024-03-31T23:59:59",
  daily = TRUE,
  auth = auth
)
```

In ogni chiamata va usata una sola modalità temporale: `last_hours`,
`last_days` oppure la coppia `start`/`end`.

## Utilizzare ropas nei propri progetti

Il flusso di lavoro presentato comprende:

1.  autenticazione al servizio OPAS;
2.  consultazione del catalogo;
3.  selezione della serie;
4.  acquisizione delle osservazioni;
5.  controllo della validità;
6.  conversione nell’unità desiderata.

I risultati sono oggetti R utilizzabili direttamente in elaborazioni
statistiche, grafici, analisi di serie temporali e procedure
automatizzate.

## Generazione automatica della documentazione

La vignetta viene pubblicata nel sito generato con `pkgdown`. Il
workflow di GitHub Actions riceve le credenziali dai repository secrets
`OPAS_USER` e `OPAS_PASSWORD`. Se i secrets non sono disponibili, i
chunk live vengono saltati e la documentazione viene comunque generata.
