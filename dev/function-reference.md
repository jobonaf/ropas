# Riferimento funzioni ropas (generato automaticamente)

Generato con `dev/extract-function-reference.R` il 2026-09-02 10:10:16.
Non modificare a mano: rilanciare lo script per aggiornare.

Stato login OPAS: eseguito con successo

## `opas_stations()`

**Firma:**
```r
function (region = NULL, auth = NULL) 
```

**Help documentato (Rd):**
```
List OPAS monitoring stations

Description:

     Retrieves metadata for OPAS monitoring stations. Results can be
     optionally filtered by ISTAT region code.

Usage:

     opas_stations(region = NULL, auth = NULL)
     
Arguments:

  region: Character or integer. ISTAT region code. Single-digit values
          are accepted and padded automatically, e.g. ‘6’ or ‘"6"’
          become ‘"06"’. Valid values: ‘"01"’–‘"20"’.

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

Details:

     The national catalogue is not large (a few hundred stations) and
     can be downloaded without filtering.

Value:

     A ‘tibble’ with one row per station. The ‘id’ and ‘name’ fields
     from the API are renamed to ‘station_id’ and ‘station_name’ for
     consistency with other package functions when present.

Examples:

     ## Not run:
     
     # All stations in Friuli-Venezia Giulia
     opas_stations(region = "06")
     
     # Equivalent
     opas_stations(region = 6)
     
     # All stations — national catalogue
     opas_stations()
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_stations()
```
```
tibble [732 × 36] (S3: tbl_df/tbl/data.frame)
 $ station_id             : int [1:732] 1000 1001 1002 1003 1004 1005 1006 1007 1008 1009 ...
 $ eu_code                : chr [1:732] "IT0983A" NA "IT0977A" "IT0988A" ...
 $ station_name           : chr [1:732] "Aosta - Plouves" "Courmayeur - Entrèves" "La Thuile" "Donnas" ...
 $ area_classification    : chr [1:732] "Urbana" NA "Rurale-Remota" "Rurale" ...
 $ active                 : logi [1:732] TRUE TRUE TRUE TRUE TRUE TRUE ...
 $ external_id            : chr [1:732] "4000" "4040" "4050" "4110" ...
 $ startup_date           : chr [1:732] "2000-01-01T00:00:00" "2000-01-01T00:00:00" "2000-01-01T00:00:00" "2000-01-01T00:00:00" ...
 $ media_path             : chr [1:732] "media/arpavda/1000" "media/arpavda/1001" "media/arpavda/1002" "media/arpavda/1003" ...
 $ municipality_istat_code: chr [1:732] "003" "022" "041" "023" ...
 $ municipality_name      : chr [1:732] "Aosta" "Courmayeur" "La Thuile" "Donnas" ...
 $ province_istat_code    : chr [1:732] "007" "007" "007" "007" ...
 $ province_name          : chr [1:732] "Aosta" "Aosta" "Aosta" "Aosta" ...
 $ province_code          : chr [1:732] "AO" "AO" "AO" "AO" ...
 $ region_istat_code      : chr [1:732] "02" "02" "02" "02" ...
 $ region_name            : chr [1:732] "Valle d'Aosta" "Valle d'Aosta" "Valle d'Aosta" "Valle d'Aosta" ...
 $ locality               : chr [1:732] "Piazza Plouves" "Entrèves" "Les Granges" "Clapey" ...
 $ zone                   : chr [1:732] "A" "D" "D" "B" ...
 $ basin                  : chr [1:732] "Dora Baltea" "Dora di Courmayeur" "Dora di La Thuile" "Dora Baltea" ...
 $ community              : chr [1:732] "-" "Valdigne Mont Blanc" "Valdigne Mont Blanc" "Mont Rose" ...
 $ north_utm              : num [1:732] 5066377 5075893 5066222 5050162 5065867 ...
  [list output truncated]
```

Prime righe (`head()`):
```
# A tibble: 5 × 36
  station_id eu_code station_name         area_classification active external_id
       <int> <chr>   <chr>                <chr>               <lgl>  <chr>      
1       1000 IT0983A Aosta - Plouves      Urbana              TRUE   4000       
2       1001 <NA>    Courmayeur - Entrèv… <NA>                TRUE   4040       
3       1002 IT0977A La Thuile            Rurale-Remota       TRUE   4050       
4       1003 IT0988A Donnas               Rurale              TRUE   4110       
5       1004 IT2284A Aosta - I Maggio     Suburbana           TRUE   4120       
# ℹ 30 more variables: startup_date <chr>, media_path <chr>,
#   municipality_istat_code <chr>, municipality_name <chr>,
#   province_istat_code <chr>, province_name <chr>, province_code <chr>,
#   region_istat_code <chr>, region_name <chr>, locality <chr>, zone <chr>,
#   basin <chr>, community <chr>, north_utm <dbl>, east_utm <dbl>,
#   altitude <int>, lat_wgs84 <dbl>, lon_wgs84 <dbl>, network_type_desc <chr>,
#   network_type_name <chr>, roaming_type_desc <chr>, typology_desc <chr>, …
```

---

## `opas_series()`

**Firma:**
```r
function (region = NULL, station = NULL, auth = NULL) 
```

**Help documentato (Rd):**
```
List available OPAS data series

Description:

     Retrieves the catalogue of data series from the OPAS API. Each
     series corresponds to one parameter measured at one station, and
     carries the ‘series_id’ needed to download measurements via
     ‘opas_get_data’.

Usage:

     opas_series(region = NULL, station = NULL, auth = NULL)
     
Arguments:

  region: Character or integer. ISTAT region code. Single-digit values
          are accepted and padded automatically, e.g. ‘6’ or ‘"6"’
          become ‘"06"’. Valid values: ‘"01"’–‘"20"’.

 station: Integer or character. Station ID as returned by the
          ‘station_id’ column of ‘opas_stations’.

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

Details:

     Exactly one of ‘region’ or ‘station’ should normally be supplied.
     Calling the function with no arguments fetches the full catalogue,
     which can be a large object; a confirmation prompt is shown in
     interactive sessions.

Value:

     A ‘tibble’ with one row per series. Key columns include:

     series_id Unique series identifier; use this with ‘opas_get_data’.

     station_id, station_name Station identifiers.

     parameter_id, parameter_name Parameter identifiers.

     parameter_unit Raw measurement unit, e.g. ‘"ppb"’.

     parameter_conv_curr Current conversion factor used to transform
          raw measurements into the reporting unit.

     parameter_conv_unit Reporting unit after applying
          ‘parameter_conv_curr’, e.g. ‘"µg/m³"’.

     parameter_conv_history Conversion factor history as a list-column.
          Each element is a ‘tibble’ with columns ‘index’ (integer),
          ‘value’ (numeric), ‘date_from’ (character, ISO 8601 or
          ‘"-infinity"’), ‘date_to’ (character, ISO 8601 or
          ‘"infinity"’). Use ‘parameter_conv_history[[i]]’ to access
          the full history for row ‘i’. Required by
          ‘opas_convert_historical’.

     region_istat_code, region_name Region identifiers.

Examples:

     ## Not run:
     
     # All series for Friuli-Venezia Giulia
     opas_series(region = "06")
     
     # Equivalent
     opas_series(region = 6)
     
     # All series for a specific station
     opas_series(station = 1167)
     
     # Inspect conversion history for the first series
     s <- opas_series(region = "06")
     s$parameter_conv_history[[1]]
     
     # Stateless authentication object
     auth <- opas_auth("user@arpa.fvg.it", "my_password")
     opas_series(region = "06", auth = auth)
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_series(station = EXAMPLE_STATION_ID)
```
```
tibble [72 × 23] (S3: tbl_df/tbl/data.frame)
 $ series_id                  : int [1:72] 60981 3034 3035 3036 3041 3039 3037 3040 3038 3042 ...
 $ series_name                : chr [1:72] "SO2" "NOx" "NO" "NO2" ...
 $ database_id                : int [1:72] 1 2 3 4 7 25 170 300 901 1051 ...
 $ station_id                 : int [1:72] 1167 1167 1167 1167 1167 1167 1167 1167 1167 1167 ...
 $ station_external_id        : chr [1:72] "227" "227" "227" "227" ...
 $ station_name               : chr [1:72] "Ugovizza - via Stazione" "Ugovizza - via Stazione" "Ugovizza - via Stazione" "Ugovizza - via Stazione" ...
 $ station_active             : logi [1:72] TRUE TRUE TRUE TRUE TRUE TRUE ...
 $ parameter_id               : int [1:72] 29 30 31 32 34 50 163 138 165 210 ...
 $ parameter_name             : chr [1:72] "SO2" "NOx" "NO" "NO2" ...
 $ parameter_active           : logi [1:72] TRUE TRUE TRUE TRUE TRUE TRUE ...
 $ parameter_unit             : chr [1:72] "ppb" "ppb" "ppb" "ppb" ...
 $ parameter_conv_curr        : num [1:72] 2.66 1.91 1.25 1.91 2 ...
 $ parameter_conv_history     :List of 72
 $ parameter_conv_unit        : chr [1:72] "µg/m³" "µg/m³" "µg/m³" "µg/m³" ...
 $ parameter_decimals         : int [1:72] 2 2 2 2 2 2 1 0 1 4 ...
 $ parameter_type_desc        : chr [1:72] "Chimici" "Chimici" "Chimici" "Chimici" ...
 $ parameter_cadence_type_desc: chr [1:72] "oraria" "oraria" "oraria" "oraria" ...
 $ parameter_cadence_type_min : int [1:72] 60 60 60 60 60 1440 60 60 60 60 ...
 $ series_active              : logi [1:72] FALSE TRUE TRUE TRUE TRUE TRUE ...
 $ region_istat_code          : chr [1:72] "06" "06" "06" "06" ...
  [list output truncated]
```

Prime righe (`head()`):
```
# A tibble: 5 × 23
  series_id series_name database_id station_id station_external_id station_name 
      <int> <chr>             <int>      <int> <chr>               <chr>        
1     60981 SO2                   1       1167 227                 Ugovizza - v…
2      3034 NOx                   2       1167 227                 Ugovizza - v…
3      3035 NO                    3       1167 227                 Ugovizza - v…
4      3036 NO2                   4       1167 227                 Ugovizza - v…
5      3041 O3                    7       1167 227                 Ugovizza - v…
# ℹ 17 more variables: station_active <lgl>, parameter_id <int>,
#   parameter_name <chr>, parameter_active <lgl>, parameter_unit <chr>,
#   parameter_conv_curr <dbl>, parameter_conv_history <list>,
#   parameter_conv_unit <chr>, parameter_decimals <int>,
#   parameter_type_desc <chr>, parameter_cadence_type_desc <chr>,
#   parameter_cadence_type_min <int>, series_active <lgl>,
#   region_istat_code <chr>, region_name <chr>, station_param_active <lgl>, …
```

---

## `opas_parameters()`

**Firma:**
```r
function (auth = NULL) 
```

**Help documentato (Rd):**
```
List OPAS measured parameters

Description:

     Retrieves metadata for all parameters measured by OPAS stations,
     including raw units, conversion factors, reporting units, and
     aggregation settings.

Usage:

     opas_parameters(auth = NULL)
     
Arguments:

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

Value:

     A ‘tibble’ with one row per parameter. Key columns:

     parameter_id Unique parameter identifier.

     parameter_name Human-readable parameter name, e.g. ‘"NO2"’.

     parameter_unit Raw measurement unit used by the instrument, e.g.
          ‘"ppb"’.

     parameter_conv_curr Current conversion factor used to transform
          raw measurements into the reporting unit.

     parameter_conv_unit Reporting unit after applying
          ‘parameter_conv_curr’, e.g. ‘"µg/m³"’.

     conversion_history List-column with historical conversion factors
          as a tibble of intervals per parameter; relevant for long
          time series spanning conversion changes.

Examples:

     ## Not run:
     
     params <- opas_parameters()
     params[, c("parameter_id", "parameter_name", "parameter_unit",
                "parameter_conv_curr", "parameter_conv_unit")]
     
     # Inspect conversion history for the first parameter
     params$conversion_history[[1]]
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_parameters()
```
```
tibble [1,261 × 21] (S3: tbl_df/tbl/data.frame)
 $ parameter_id       : int [1:1261] 0 1 2 3 4 5 6 7 8 9 ...
 $ parameter_name     : chr [1:1261] "Param. generico" "Temperatura" "Temperatura min" "Temperatura max" ...
 $ parameter_unit     : chr [1:1261] "--" "°C" "°C" "°C" ...
 $ parameter_conv_curr: num [1:1261] 1 1 1 1 1 1 1 1 1 1 ...
 $ conversion_history :List of 1261
 $ parameter_conv_unit: chr [1:1261] "--" "°C" "°C" "°C" ...
 $ decimals           : int [1:1261] 0 1 1 1 1 1 1 1 1 1 ...
 $ active             : logi [1:1261] TRUE TRUE TRUE TRUE TRUE TRUE ...
 $ type_desc          : chr [1:1261] "Chimici" "Meteo" "Meteo" "Meteo" ...
 $ treatment          : chr [1:1261] "avg" "avg" "avg" "avg" ...
 $ aggr_hh_enabled    : logi [1:1261] NA NA NA NA NA NA ...
 $ aggr_hh_perc       : chr [1:1261] NA NA NA NA ...
 $ aggr_dd_enabled    : logi [1:1261] NA NA NA NA NA NA ...
 $ aggr_dd_perc       : chr [1:1261] NA NA NA NA ...
 $ aggr_mm_enabled    : logi [1:1261] NA NA NA NA NA NA ...
 $ aggr_mm_perc       : chr [1:1261] NA NA NA NA ...
 $ aggr_yy_enabled    : logi [1:1261] NA NA NA NA NA NA ...
 $ aggr_yy_perc       : chr [1:1261] NA NA NA NA ...
 $ note               : chr [1:1261] NA NA NA NA ...
 $ offset             : int [1:1261] NA NA NA NA NA NA NA NA NA NA ...
  [list output truncated]
```

Prime righe (`head()`):
```
# A tibble: 5 × 21
  parameter_id parameter_name  parameter_unit parameter_conv_curr
         <int> <chr>           <chr>                        <dbl>
1            0 Param. generico --                               1
2            1 Temperatura     °C                               1
3            2 Temperatura min °C                               1
4            3 Temperatura max °C                               1
5            4 Umidità         %                                1
# ℹ 17 more variables: conversion_history <list>, parameter_conv_unit <chr>,
#   decimals <int>, active <lgl>, type_desc <chr>, treatment <chr>,
#   aggr_hh_enabled <lgl>, aggr_hh_perc <chr>, aggr_dd_enabled <lgl>,
#   aggr_dd_perc <chr>, aggr_mm_enabled <lgl>, aggr_mm_perc <chr>,
#   aggr_yy_enabled <lgl>, aggr_yy_perc <chr>, note <chr>, offset <int>,
#   info_note <chr>
```

---

## `opas_get_data()`

**Firma:**
```r
function (series_id, start = NULL, end = NULL, last_hours = NULL, 
    last_days = NULL, daily = FALSE, auth = NULL) 
```

**Help documentato (Rd):**
```
Retrieve OPAS time series measurements

Description:

     Downloads measurement data for a single data series from the OPAS
     API. Three retrieval modes are supported:

Usage:

     opas_get_data(
       series_id,
       start = NULL,
       end = NULL,
       last_hours = NULL,
       last_days = NULL,
       daily = FALSE,
       auth = NULL
     )
     
Arguments:

series_id: Integer. Series identifier as returned by ‘opas_series’
          (‘series_id’ column).

start, end: Start and end of the requested period.  Accepted inputs:

            • A ‘POSIXct’ object.

            • A character string in ISO 8601 format
              ‘"YYYY-MM-DDTHH:MM:SS"’, interpreted as UTC+1 fixed
              (‘"Etc/GMT-1"’).

          Both must be supplied together.

last_hours: Integer. Return data for the last _N_ hours. Mutually
          exclusive with ‘last_days’ and ‘start’/‘end’.

last_days: Integer. Return daily-aggregated data for the last _N_ days.
          Mutually exclusive with ‘last_hours’ and ‘start’/‘end’.

   daily: Logical. When using a custom ‘start’/‘end’ range, set ‘TRUE’
          to use the daily-aggregated endpoint (‘/series-data-dd/’)
          instead of the raw hourly one (‘/series-data/’).  Ignored
          when ‘last_hours’ or ‘last_days’ is supplied.

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state. This
          is useful for process-based parallel workflows.

Details:

        • *Recent hours*: supply ‘last_hours’.

        • *Recent days* (daily-aggregated endpoint): supply
          ‘last_days’.

        • *Custom range*: supply both ‘start’ and ‘end’. Use ‘daily =
          TRUE’ to hit the daily-aggregated endpoint instead of the raw
          hourly one.

     *Note on ‘measure_value’*: the API returns raw instrument values.
     This function exposes them as ‘value_raw’.  Conversion metadata is
     available from catalogue endpoints such as ‘opas_series’ and
     ‘opas_parameters’.  Automatic conversion is intentionally left to
     higher-level helper functions.

     *Note on validity*: filter on ‘post_validity_code’ to keep only
     the records you trust: ‘0’ = valid, ‘1’ = reconstructed, negative
     = invalid.

     *Note on timestamps*: ‘measure_date_time’ strings returned by the
     OPAS API carry no explicit timezone offset and always represent
     Italian standard time (UTC+1 fixed, no daylight saving), as
     confirmed by ISPRA developers.  This is consistent with the legal
     reference time required by D.Lgs. 155/2010 and EU Directive
     2024/2881.  The ‘datetime’ column is parsed with ‘tz =
     "Etc/GMT-1"’. For daily aggregates (‘last_days’ or ‘daily =
     TRUE’), each record is timestamped at midnight (‘00:00:00’) of the
     reference day.

Value:

     A ‘tibble’ with one row per measurement, including:

     datetime ‘POSIXct’ in UTC+1 fixed (‘"Etc/GMT-1"’), derived from
          ‘measure_date_time’.  See the note on timestamps in the
          Details section.

     value_raw ‘measure_value’ as returned by the API; the source
          column ‘measure_value’ is dropped.

     post_validity_code Primary validity flag when provided by the API
          (0 = valid, 1 = reconstructed, negative = invalid).

     series_id, station_id, station_name, parameter_name,
          parameter_unit Series context columns, prepended for
          convenience. ‘parameter_unit’ is the raw measurement unit
          returned by the data endpoint.

     ...  All remaining API fields except ‘measure_value’ and
          ‘measure_date_time’, which are replaced by ‘value_raw’ and
          ‘datetime’ respectively.

Examples:

     ## Not run:
     
     # Last 24 hours
     opas_get_data(12900, last_hours = 24)
     
     # Last 7 daily aggregates
     opas_get_data(12900, last_days = 7)
     
     # Custom range (raw hourly)
     opas_get_data(12900,
                   start = "2026-01-01T00:00:00",
                   end   = "2026-02-01T00:00:00")
     
     # Custom range (daily aggregates)
     opas_get_data(12900,
                   start = "2026-01-01T00:00:00",
                   end   = "2026-02-01T00:00:00",
                   daily = TRUE)
     
     # Stateless authentication object, useful in parallel workflows
     auth <- opas_auth("user@arpa.fvg.it", "my_password")
     opas_get_data(12900, last_hours = 24, auth = auth)
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_get_data(series_id = EXAMPLE_SERIES_ID, start = EXAMPLE_START,     end = EXAMPLE_END)
```
```
tibble [6,615 × 22] (S3: tbl_df/tbl/data.frame)
 $ series_id          : int [1:6615] 12900 12900 12900 12900 12900 12900 12900 12900 12900 12900 ...
 $ station_id         : int [1:6615] 1173 1173 1173 1173 1173 1173 1173 1173 1173 1173 ...
 $ station_name       : chr [1:6615] "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" ...
 $ parameter_name     : chr [1:6615] "O3" "O3" "O3" "O3" ...
 $ parameter_unit     : chr [1:6615] "ppb" "ppb" "ppb" "ppb" ...
 $ datetime           : POSIXct[1:6615], format: "2024-02-29 23:00:00" "2024-02-29 23:00:00" ...
 $ value_raw          : num [1:6615] 16.8 16.8 16.8 15.8 15.8 15.8 12.5 12.5 12.5 14.2 ...
 $ post_validity_code : int [1:6615] 0 0 0 0 0 0 -4 -4 -4 0 ...
 $ measure_id         : int [1:6615] 7 7 7 7 7 7 7 7 7 7 ...
 $ measure_perc       : int [1:6615] 100 100 100 99 99 99 42 42 42 100 ...
 $ measure_min        : num [1:6615] 13.1 13.1 13.1 11.7 11.7 11.7 11.3 11.3 11.3 11.4 ...
 $ measure_min_time   : chr [1:6615] "23:07:08" "23:07:08" "23:07:08" "00:28:41" ...
 $ measure_max        : num [1:6615] 19.2 19.2 19.2 19.2 19.2 19.2 13.9 13.9 13.9 17.1 ...
 $ measure_max_time   : chr [1:6615] "23:53:12" "23:53:12" "23:53:12" "00:06:06" ...
 $ measure_std_dev    : num [1:6615] 1.4 1.4 1.4 1.7 1.7 1.7 0.6 0.6 0.6 1.7 ...
 $ measure_code       : int [1:6615] 0 0 0 0 0 0 144 144 144 0 ...
 $ station_code       : int [1:6615] 0 0 0 0 0 0 0 0 0 0 ...
 $ auto_validity_code : int [1:6615] 0 0 0 0 0 0 0 0 0 0 ...
 $ final_validity_code: int [1:6615] 11 11 11 11 11 11 11 11 11 11 ...
 $ extract_code       : int [1:6615] 1 1 1 1 1 1 1 1 1 1 ...
  [list output truncated]
```

Prime righe (`head()`):
```
# A tibble: 5 × 22
  series_id station_id station_name               parameter_name parameter_unit
      <int>      <int> <chr>                      <chr>          <chr>         
1     12900       1173 Brugnera - via Villa Varda O3             ppb           
2     12900       1173 Brugnera - via Villa Varda O3             ppb           
3     12900       1173 Brugnera - via Villa Varda O3             ppb           
4     12900       1173 Brugnera - via Villa Varda O3             ppb           
5     12900       1173 Brugnera - via Villa Varda O3             ppb           
# ℹ 17 more variables: datetime <dttm>, value_raw <dbl>,
#   post_validity_code <int>, measure_id <int>, measure_perc <int>,
#   measure_min <dbl>, measure_min_time <chr>, measure_max <dbl>,
#   measure_max_time <chr>, measure_std_dev <dbl>, measure_code <int>,
#   station_code <int>, auto_validity_code <int>, final_validity_code <int>,
#   extract_code <int>, measure_insert_ts <chr>, measure_update_obj <list>
```

---

## `opas_get_year()`

**Firma:**
```r
function (year, region = NULL, station = NULL, daily = FALSE, 
    valid_only = FALSE, auth = NULL, verbose = FALSE) 
```

**Help documentato (Rd):**
```
Download a full year of OPAS measurements

Description:

     Retrieves all hourly or daily measurements for a full calendar
     year, for all series in a region or at a single station. The
     result is a single tibble ready for joining with model output.

Usage:

     opas_get_year(
       year,
       region = NULL,
       station = NULL,
       daily = FALSE,
       valid_only = FALSE,
       auth = NULL,
       verbose = FALSE
     )
     
Arguments:

    year: Integer. Four-digit completed calendar year, e.g. ‘2024’.

  region: Character or integer. ISTAT region code. Passed to
          ‘opas_series’. Provide either ‘region’ or ‘station’, not
          both.

 station: Integer. Station ID. Passed to ‘opas_series’. Provide either
          ‘region’ or ‘station’, not both.

   daily: Logical. If ‘TRUE’, retrieves daily aggregates via the
          ‘/series-data-dd/’ endpoint. Default ‘FALSE’ (hourly).

valid_only: Logical. If ‘TRUE’, retains only records with
          ‘post_validity_code >= 0’ (valid or reconstructed). Default
          ‘FALSE’: all records are returned and the user is responsible
          for filtering.

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

 verbose: Logical. If ‘TRUE’, emits a progress message for each series
          downloaded. Default ‘FALSE’.

Details:

     Internally, one call to ‘opas_get_data’ is made per series in the
     catalogue. Errors on individual series are caught and reported as
     warnings; partial results are returned.

Value:

     A ‘tibble’ with one row per observation, with the same columns as
     ‘opas_get_data’ (including ‘series_id’, ‘station_id’,
     ‘station_name’, ‘parameter_name’, ‘parameter_unit’, ‘datetime’,
     ‘value_raw’, and validity codes). Returns an empty tibble with a
     warning if no data could be retrieved.

Note:

     For large regions with many series, consider parallelising the
     download using ‘parallel::mclapply()’ or
     ‘future.apply::future_lapply()’ with an explicit ‘auth’ object
     from ‘opas_auth’.

Examples:

     ## Not run:
     
     # All hourly data for Friuli-Venezia Giulia, 2024
     data <- opas_get_year(2024, region = "06")
     
     # Daily aggregates for a single station
     data <- opas_get_year(2024, station = 1167, daily = TRUE)
     
     # Only valid and reconstructed records
     data <- opas_get_year(2024, region = "06", valid_only = TRUE)
     
     # Parallel download with explicit auth
     auth <- opas_auth("user@arpa.fvg.it", "my_password")
     series <- opas_series(region = "06", auth = auth)
     results <- parallel::mclapply(
       series$series_id,
       function(sid) opas_get_data(
         sid,
         start = "2024-01-01T00:00:00",
         end   = "2024-12-31T23:59:59",
         auth  = auth
       ),
       mc.cores = 4L
     )
     data <- dplyr::bind_rows(Filter(Negate(is.null), results))
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_get_year(station = EXAMPLE_STATION_ID, year = EXAMPLE_YEAR)
```
```
tibble [393,934 × 22] (S3: tbl_df/tbl/data.frame)
 $ series_id          : int [1:393934] 3034 3034 3034 3034 3034 3034 3034 3034 3034 3034 ...
 $ station_id         : int [1:393934] 1167 1167 1167 1167 1167 1167 1167 1167 1167 1167 ...
 $ station_name       : chr [1:393934] "Ugovizza - via Stazione" "Ugovizza - via Stazione" "Ugovizza - via Stazione" "Ugovizza - via Stazione" ...
 $ parameter_name     : chr [1:393934] "NOx" "NOx" "NOx" "NOx" ...
 $ parameter_unit     : chr [1:393934] "ppb" "ppb" "ppb" "ppb" ...
 $ datetime           : POSIXct[1:393934], format: "2023-12-31 23:00:00" "2023-12-31 23:00:00" ...
 $ value_raw          : num [1:393934] 1.88 1.88 1.88 2.81 2.81 2.81 2.28 2.28 2.28 1.79 ...
 $ post_validity_code : int [1:393934] 0 0 0 0 0 0 -4 -4 -4 0 ...
 $ measure_id         : int [1:393934] 2 2 2 2 2 2 2 2 2 2 ...
 $ measure_perc       : int [1:393934] 100 100 100 100 100 100 42 42 42 100 ...
 $ measure_min        : num [1:393934] 1.1 1.1 1.1 1.3 1.3 1.3 1.7 1.7 1.7 0.8 ...
 $ measure_min_time   : chr [1:393934] "23:31:43" "23:31:43" "23:31:43" "00:14:32" ...
 $ measure_max        : num [1:393934] 3.1 3.1 3.1 22.1 22.1 22.1 3.3 3.3 3.3 4.8 ...
 $ measure_max_time   : chr [1:393934] "23:43:30" "23:43:30" "23:43:30" "00:03:21" ...
 $ measure_std_dev    : num [1:393934] 0.55 0.55 0.55 2.66 2.66 2.66 0.34 0.34 0.34 0.83 ...
 $ measure_code       : int [1:393934] 0 0 0 0 0 0 144 144 144 0 ...
 $ station_code       : int [1:393934] 0 0 0 0 0 0 0 0 0 0 ...
 $ auto_validity_code : int [1:393934] 0 0 0 0 0 0 0 0 0 0 ...
 $ final_validity_code: int [1:393934] 11 11 11 11 11 11 11 11 11 11 ...
 $ extract_code       : int [1:393934] 1 1 1 1 1 1 1 1 1 1 ...
  [list output truncated]
```

Prime righe (`head()`):
```
# A tibble: 5 × 22
  series_id station_id station_name            parameter_name parameter_unit
      <int>      <int> <chr>                   <chr>          <chr>         
1      3034       1167 Ugovizza - via Stazione NOx            ppb           
2      3034       1167 Ugovizza - via Stazione NOx            ppb           
3      3034       1167 Ugovizza - via Stazione NOx            ppb           
4      3034       1167 Ugovizza - via Stazione NOx            ppb           
5      3034       1167 Ugovizza - via Stazione NOx            ppb           
# ℹ 17 more variables: datetime <dttm>, value_raw <dbl>,
#   post_validity_code <int>, measure_id <int>, measure_perc <int>,
#   measure_min <dbl>, measure_min_time <chr>, measure_max <dbl>,
#   measure_max_time <chr>, measure_std_dev <dbl>, measure_code <int>,
#   station_code <int>, auto_validity_code <int>, final_validity_code <int>,
#   extract_code <int>, measure_insert_ts <chr>, measure_update_obj <list>
```

---

## `opas_convert()`

**Firma:**
```r
function (data, auth = NULL, keep_raw = TRUE, verbose = FALSE) 
```

**Help documentato (Rd):**
```
Convert raw OPAS measurements to reporting units

Description:

     Applies the current conversion factor to the ‘value_raw’ column of
     a tibble returned by ‘opas_get_data’ or a sync function.

Usage:

     opas_convert(data, auth = NULL, keep_raw = TRUE, verbose = FALSE)
     
Arguments:

    data: Tibble returned by ‘opas_get_data’ or a sync function
          (‘opas_sync_series’, etc.). Must contain columns ‘value_raw’,
          ‘series_id’, and ‘station_id’.

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

keep_raw: Logical. If ‘TRUE’ (default), ‘value_raw’ is kept alongside
          ‘value’. If ‘FALSE’, ‘value_raw’ is removed.

 verbose: Logical. If ‘TRUE’, emits a message for each station
          catalogue retrieved.

Details:

     Conversion factors and reporting units are retrieved automatically
     from the OPAS series catalogue using the ‘station_id’ values
     present in ‘data’. One catalogue call is made per distinct
     station; series from the same station share a single call.

     *Important:* this function uses the current conversion factor
     (‘parameter_conv_curr’), which is the factor in use at the time of
     the API call. It is safe when the requested period does not span a
     conversion factor change. For long historical series, use
     ‘opas_convert_historical’ instead.

Value:

     The input tibble with two additional columns:

     value ‘value_raw’ multiplied by the current conversion factor.
          Placed immediately after ‘value_raw’ when ‘keep_raw = TRUE’.

     parameter_unit_conv Reporting unit after conversion, e.g.
          ‘"µg/m³"’. Added when available from the catalogue.

     If ‘keep_raw = FALSE’, ‘value_raw’ is removed and ‘value’ takes
     its position.

Examples:

     ## Not run:
     
     data <- opas_get_data(12900, last_hours = 48)
     data_conv <- opas_convert(data)
     
     # Explicit auth for parallel workflows
     auth <- opas_auth("user@arpa.fvg.it", "my_password")
     data_conv <- opas_convert(data, auth = auth)
     
     # Drop raw values
     data_conv <- opas_convert(data, keep_raw = FALSE)
     ## End(Not run)
     
```

_Nessun esempio automatico definito per questa funzione (richiede input da una chiamata precedente — vedi sezione dedicata più sotto se presente)._

---

## `opas_convert_historical()`

**Firma:**
```r
function (data, auth = NULL, keep_raw = TRUE, verbose = FALSE) 
```

**Help documentato (Rd):**
```
Convert raw OPAS measurements using historical conversion factors

Description:

     Applies the correct conversion factor for each observation
     timestamp, using the full conversion history retrieved from the
     OPAS series catalogue. Use this function when the requested period
     may span one or more conversion factor changes.

Usage:

     opas_convert_historical(data, auth = NULL, keep_raw = TRUE, verbose = FALSE)
     
Arguments:

    data: Tibble returned by ‘opas_get_data’ or a sync function. Must
          contain columns ‘value_raw’, ‘datetime’ (POSIXct),
          ‘series_id’, and ‘station_id’.

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

keep_raw: Logical. If ‘TRUE’ (default), ‘value_raw’ is kept alongside
          ‘value’. If ‘FALSE’, ‘value_raw’ is removed.

 verbose: Logical. If ‘TRUE’, emits a message for each station
          catalogue retrieved and each series processed.

Details:

     For short or recent periods where no factor change is expected,
     the simpler ‘opas_convert’ is sufficient.

Value:

     The input tibble with two additional columns:

     value ‘value_raw’ multiplied by the historically correct
          conversion factor for each observation. ‘NA’ where no
          interval matched the observation date.

     parameter_unit_conv Reporting unit after conversion, added when
          available from the catalogue.

     A warning is emitted if any observations fall outside all known
     conversion intervals, or if intervals overlap.

Examples:

     ## Not run:
     
     data <- opas_get_data(
       12900,
       start = "2023-01-01T00:00:00",
       end   = "2025-12-31T23:59:59"
     )
     data_conv <- opas_convert_historical(data)
     
     # Check how many distinct factors were applied
     unique(data_conv$value / data_conv$value_raw)
     ## End(Not run)
     
```

_Nessun esempio automatico definito per questa funzione (richiede input da una chiamata precedente — vedi sezione dedicata più sotto se presente)._

---

## `opas_campaigns()`

**Firma:**
```r
function (station_id, at = NULL, auth = NULL) 
```

**Help documentato (Rd):**
```
Retrieve OPAS station campaign allocations

Description:

     Retrieves campaign allocation metadata for a station. If ‘at’ is
     supplied, only campaigns active at that date-time are returned.

Usage:

     opas_campaigns(station_id, at = NULL, auth = NULL)
     
Arguments:

station_id: Integer. Station identifier as returned by ‘opas_stations’.

      at: Optional date-time used to filter active campaigns. Accepted
          inputs are:

            • A ‘POSIXct’ object.

            • A character string in ISO 8601 format
              ‘"YYYY-MM-DDTHH:MM:SS"’, interpreted as UTC+1 fixed
              (‘"Etc/GMT-1"’).

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

Value:

     A ‘tibble’ with one row per allocation, or an empty tibble if no
     campaigns are available for the query. Key columns:

     station_id, station_name Station identifiers.

     station_override_id, station_external_id Additional station
          identifiers returned by the API.

     site_id, site_name Site identifiers.

     site_locality Site locality.

     site_wgs84_lat, site_wgs84_lon Site coordinates.

     allocation_startup_date, allocation_dismiss_date Allocation period
          as ‘POSIXct’ in UTC+1 fixed (‘"Etc/GMT-1"’), when returned by
          the API.

     network_names List-column with network names.

     ...  Additional allocation or campaign fields returned by the API,
          such as ‘campaign_id’ and ‘campaign_name’ when available.

Examples:

     ## Not run:
     
     # All campaigns for a station
     opas_campaigns(1167)
     
     # Campaigns active at a specific date-time
     opas_campaigns(1167, at = "2026-06-01T00:00:00")
     
     auth <- opas_auth("user@arpa.fvg.it", "my_password")
     opas_campaigns(1167, auth = auth)
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_campaigns(station_id = EXAMPLE_STATION_ID)
```
```
tibble [0 × 0] (S3: tbl_df/tbl/data.frame)
 Named list()
```

Prime righe (`head()`):
```
# A tibble: 0 × 0
```

---

## `opas_sites()`

**Firma:**
```r
function (auth = NULL) 
```

**Help documentato (Rd):**
```
List OPAS monitoring sites

Description:

     Retrieves the table of OPAS monitoring sites.

Usage:

     opas_sites(auth = NULL)
     
Arguments:

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

Details:

     Sites represent physical locations where stations may be
     allocated, including geographic coordinates and associated network
     names.

Value:

     A ‘tibble’ with one row per site. Key columns:

     site_id Unique site identifier.

     site_name Site name.

     wgs84_lat, wgs84_lon Geographic coordinates.

     altitude Site altitude.

     municipality_name, province_name, region_name Administrative
          location fields.

     network_names List-column with network names associated with the
          site.

Examples:

     ## Not run:
     
     sites <- opas_sites()
     
     auth <- opas_auth("user@arpa.fvg.it", "my_password")
     sites <- opas_sites(auth = auth)
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_sites()
```
```
tibble [297 × 11] (S3: tbl_df/tbl/data.frame)
 $ site_id          : int [1:297] 1 2 3 5 6 7 8 9 10 11 ...
 $ site_name        : chr [1:297] "Gressoney-Saint-Jean" "Pont-Saint-Martin" "La Spezia - Località Pegazzano" "La Spezia - Via Aurelio Saffi" ...
 $ network_names    :List of 297
 $ municipality_name: chr [1:297] "Gressoney-Saint-Jean" "Pont-Saint-Martin" "La Spezia" "La Spezia" ...
 $ province_name    : chr [1:297] "Aosta" "Aosta" "La Spezia" "La Spezia" ...
 $ region_name      : chr [1:297] "Valle d'Aosta" "Valle d'Aosta" "Liguria" "Liguria" ...
 $ locality         : chr [1:297] "Lago Gover" "Via Carlo Viola" "Pegazzano" "Via Aurelio Saffi" ...
 $ altitude         : int [1:297] 1385 345 NA NA NA 409 737 30 2 350 ...
 $ wgs84_lat        : num [1:297] 45.8 45.6 44.1 44.1 44.1 ...
 $ wgs84_lon        : num [1:297] 7.82 7.79 9.81 9.84 9.83 ...
 $ note             : chr [1:297] NA NA "Possibile nuovo sito di fondo urbano in sostituzione di Maggiolina" NA ...
```

Prime righe (`head()`):
```
# A tibble: 5 × 11
  site_id site_name    network_names municipality_name province_name region_name
    <int> <chr>        <list>        <chr>             <chr>         <chr>      
1       1 Gressoney-S… <chr [1]>     Gressoney-Saint-… Aosta         Valle d'Ao…
2       2 Pont-Saint-… <chr [1]>     Pont-Saint-Martin Aosta         Valle d'Ao…
3       3 La Spezia -… <chr [1]>     La Spezia         La Spezia     Liguria    
4       5 La Spezia -… <chr [1]>     La Spezia         La Spezia     Liguria    
5       6 La Spezia -… <chr [1]>     La Spezia         La Spezia     Liguria    
# ℹ 5 more variables: locality <chr>, altitude <int>, wgs84_lat <dbl>,
#   wgs84_lon <dbl>, note <chr>
```

---

## `opas_annual_stats()`

**Firma:**
```r
function (year, region = NULL, station = NULL, parameter_id = NULL, 
    auth = NULL, verbose = FALSE) 
```

**Help documentato (Rd):**
```
Retrieve geocoded annual statistics for a region or station

Description:

     Fetches pre-computed annual statistics for all series in a region
     or at a single station, and enriches them with station coordinates
     and parameter metadata. The result is ready for spatial analysis
     and indicator kriging.

Usage:

     opas_annual_stats(
       year,
       region = NULL,
       station = NULL,
       parameter_id = NULL,
       auth = NULL,
       verbose = FALSE
     )
     
Arguments:

    year: Integer. Four-digit completed calendar year, e.g. ‘2024’.

  region: Character or integer. ISTAT region code. Provide either
          ‘region’ or ‘station’, not both.

 station: Integer. Station ID. Provide either ‘region’ or ‘station’,
          not both.

parameter_id: Integer. Optional. If supplied, only series for this
          parameter are retrieved, reducing the number of API calls.
          The filter is applied client-side on the series catalogue.

    auth: Optional object returned by ‘opas_auth’. If supplied, it is
          used instead of the package-global authentication state.
          Useful for process-based parallel workflows.

 verbose: Logical. If ‘TRUE’, emits a progress message for each series
          processed. Default ‘FALSE’.

Details:

     Internally, one call to ‘opas_get_series_stats’ is made per
     series. Errors on individual series are caught and reported as
     warnings; partial results are returned.

Value:

     A ‘tibble’ with one row per statistic, with columns from
     ‘opas_get_series_stats’ joined with station position metadata and
     parameter metadata:

     series_id, station_id Join keys.

     stat_poll_type, result_value, result_exceedance Core statistics
          from ‘opas_get_series_stats’.

     lat_wgs84, lon_wgs84, altitude Station coordinates.

     area_classification, typology_desc Station type fields, useful for
          filtering background / traffic / industrial stations.

     municipality_name, province_name Administrative location.

     parameter_name, parameter_unit, parameter_conv_curr,
          parameter_conv_unit Parameter metadata from the series
          catalogue.

     Returns an empty tibble with a warning if no statistics could be
     retrieved.

Note:

     Station coordinates are taken from ‘opas_stations’ or
     ‘opas_station’ and represent the current recorded position, not
     necessarily the position valid during ‘year’. For stations with
     historical relocations, use ‘opas_campaigns’ to verify the
     effective position for the period of interest.

Examples:

     ## Not run:
     
     # Annual statistics for Friuli-Venezia Giulia, 2024
     stats <- opas_annual_stats(2024, region = "06")
     
     # Only O3 (parameter_id = 34)
     stats_o3 <- opas_annual_stats(2024, region = "06", parameter_id = 34)
     
     # Convert to sf for kriging
     library(sf)
     stats_sf <- sf::st_as_sf(
       stats_o3[!is.na(stats_o3$lon_wgs84), ],
       coords = c("lon_wgs84", "lat_wgs84"),
       crs    = 4326
     )
     ## End(Not run)
     
```

**Struttura reale dell'output** (da chiamata di esempio):
```r
opas_annual_stats(station = EXAMPLE_STATION_ID, year = EXAMPLE_YEAR)
```
```
tibble [114 × 25] (S3: tbl_df/tbl/data.frame)
 $ series_id          : int [1:114] 3034 3034 3034 3034 3034 3036 3036 3036 3036 3036 ...
 $ station_id         : int [1:114] 1167 1167 1167 1167 1167 1167 1167 1167 1167 1167 ...
 $ pollutant_id       : int [1:114] 9 9 9 9 9 8 8 8 8 8 ...
 $ stat_poll_id       : int [1:114] 5 326 326 353 353 387 387 4 4 323 ...
 $ stat_poll_type     : chr [1:114] "Y" "Y" "Y" "Y" ...
 $ limit_id           : int [1:114] 65 NA NA NA NA NA NA 7 52 NA ...
 $ limit_description  : chr [1:114] "NOX - livello critico per la vegetazione: 30 µg/m³" NA NA NA ...
 $ limit_threshold    : int [1:114] 30 NA NA NA NA NA NA 40 20 NA ...
 $ result_from        : Date[1:114], format: "2024-01-01" "2024-01-01" ...
 $ result_to          : Date[1:114], format: "2024-12-31" "2024-12-31" ...
 $ result_value       : num [1:114] 13 168 168 1 1 ...
 $ result_exceedance  : logi [1:114] FALSE FALSE FALSE FALSE FALSE FALSE ...
 $ result_valid       : logi [1:114] TRUE TRUE TRUE TRUE TRUE TRUE ...
 $ limit_exceedances  : int [1:114] NA NA NA NA NA NA NA NA NA NA ...
 $ lat_wgs84          : num [1:114] 46.5 46.5 46.5 46.5 46.5 ...
 $ lon_wgs84          : num [1:114] 13.5 13.5 13.5 13.5 13.5 ...
 $ altitude           : int [1:114] 761 761 761 761 761 761 761 761 761 761 ...
 $ area_classification: chr [1:114] "Suburbana" "Suburbana" "Suburbana" "Suburbana" ...
 $ typology_desc      : chr [1:114] "Chimica" "Chimica" "Chimica" "Chimica" ...
 $ municipality_name  : chr [1:114] "Malborghetto Valbruna" "Malborghetto Valbruna" "Malborghetto Valbruna" "Malborghetto Valbruna" ...
  [list output truncated]
```

Prime righe (`head()`):
```
# A tibble: 5 × 25
  series_id station_id pollutant_id stat_poll_id stat_poll_type limit_id
      <int>      <int>        <int>        <int> <chr>             <int>
1      3034       1167            9            5 Y                    65
2      3034       1167            9          326 Y                    NA
3      3034       1167            9          326 Y                    NA
4      3034       1167            9          353 Y                    NA
5      3034       1167            9          353 Y                    NA
# ℹ 19 more variables: limit_description <chr>, limit_threshold <int>,
#   result_from <date>, result_to <date>, result_value <dbl>,
#   result_exceedance <lgl>, result_valid <lgl>, limit_exceedances <int>,
#   lat_wgs84 <dbl>, lon_wgs84 <dbl>, altitude <int>,
#   area_classification <chr>, typology_desc <chr>, municipality_name <chr>,
#   province_name <chr>, parameter_name <chr>, parameter_unit <chr>,
#   parameter_conv_curr <dbl>, parameter_conv_unit <chr>
```

---

## Casi concatenati

### `opas_convert()` applicato a `opas_get_data()`

```
tibble [6,615 × 24] (S3: tbl_df/tbl/data.frame)
 $ series_id          : int [1:6615] 12900 12900 12900 12900 12900 12900 12900 12900 12900 12900 ...
 $ station_id         : int [1:6615] 1173 1173 1173 1173 1173 1173 1173 1173 1173 1173 ...
 $ station_name       : chr [1:6615] "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" ...
 $ parameter_name     : chr [1:6615] "O3" "O3" "O3" "O3" ...
 $ parameter_unit     : chr [1:6615] "ppb" "ppb" "ppb" "ppb" ...
 $ datetime           : POSIXct[1:6615], format: "2024-02-29 23:00:00" "2024-02-29 23:00:00" ...
 $ value_raw          : num [1:6615] 16.8 16.8 16.8 15.8 15.8 15.8 12.5 12.5 12.5 14.2 ...
 $ value              : num [1:6615] 33.6 33.6 33.6 31.6 31.6 31.6 25 25 25 28.4 ...
 $ post_validity_code : int [1:6615] 0 0 0 0 0 0 -4 -4 -4 0 ...
 $ measure_id         : int [1:6615] 7 7 7 7 7 7 7 7 7 7 ...
 $ measure_perc       : int [1:6615] 100 100 100 99 99 99 42 42 42 100 ...
 $ measure_min        : num [1:6615] 13.1 13.1 13.1 11.7 11.7 11.7 11.3 11.3 11.3 11.4 ...
 $ measure_min_time   : chr [1:6615] "23:07:08" "23:07:08" "23:07:08" "00:28:41" ...
 $ measure_max        : num [1:6615] 19.2 19.2 19.2 19.2 19.2 19.2 13.9 13.9 13.9 17.1 ...
 $ measure_max_time   : chr [1:6615] "23:53:12" "23:53:12" "23:53:12" "00:06:06" ...
 $ measure_std_dev    : num [1:6615] 1.4 1.4 1.4 1.7 1.7 1.7 0.6 0.6 0.6 1.7 ...
 $ measure_code       : int [1:6615] 0 0 0 0 0 0 144 144 144 0 ...
 $ station_code       : int [1:6615] 0 0 0 0 0 0 0 0 0 0 ...
 $ auto_validity_code : int [1:6615] 0 0 0 0 0 0 0 0 0 0 ...
 $ final_validity_code: int [1:6615] 11 11 11 11 11 11 11 11 11 11 ...
  [list output truncated]
```

### `opas_convert_historical()` sulla stessa serie

```
tibble [6,615 × 24] (S3: tbl_df/tbl/data.frame)
 $ series_id          : int [1:6615] 12900 12900 12900 12900 12900 12900 12900 12900 12900 12900 ...
 $ station_id         : int [1:6615] 1173 1173 1173 1173 1173 1173 1173 1173 1173 1173 ...
 $ station_name       : chr [1:6615] "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" "Brugnera - via Villa Varda" ...
 $ parameter_name     : chr [1:6615] "O3" "O3" "O3" "O3" ...
 $ parameter_unit     : chr [1:6615] "ppb" "ppb" "ppb" "ppb" ...
 $ datetime           : POSIXct[1:6615], format: "2024-02-29 23:00:00" "2024-02-29 23:00:00" ...
 $ value_raw          : num [1:6615] 16.8 16.8 16.8 15.8 15.8 15.8 12.5 12.5 12.5 14.2 ...
 $ value              : num [1:6615] 33.5 33.5 33.5 31.5 31.5 ...
 $ post_validity_code : int [1:6615] 0 0 0 0 0 0 -4 -4 -4 0 ...
 $ measure_id         : int [1:6615] 7 7 7 7 7 7 7 7 7 7 ...
 $ measure_perc       : int [1:6615] 100 100 100 99 99 99 42 42 42 100 ...
 $ measure_min        : num [1:6615] 13.1 13.1 13.1 11.7 11.7 11.7 11.3 11.3 11.3 11.4 ...
 $ measure_min_time   : chr [1:6615] "23:07:08" "23:07:08" "23:07:08" "00:28:41" ...
 $ measure_max        : num [1:6615] 19.2 19.2 19.2 19.2 19.2 19.2 13.9 13.9 13.9 17.1 ...
 $ measure_max_time   : chr [1:6615] "23:53:12" "23:53:12" "23:53:12" "00:06:06" ...
 $ measure_std_dev    : num [1:6615] 1.4 1.4 1.4 1.7 1.7 1.7 0.6 0.6 0.6 1.7 ...
 $ measure_code       : int [1:6615] 0 0 0 0 0 0 144 144 144 0 ...
 $ station_code       : int [1:6615] 0 0 0 0 0 0 0 0 0 0 ...
 $ auto_validity_code : int [1:6615] 0 0 0 0 0 0 0 0 0 0 ...
 $ final_validity_code: int [1:6615] 11 11 11 11 11 11 11 11 11 11 ...
  [list output truncated]
```

### `opas_campaigns()` e `opas_sites()`: join su `site_id`

Colonne `opas_campaigns()`: 

Colonne `opas_sites()`: site_id, site_name, network_names, municipality_name, province_name, region_name, locality, altitude, wgs84_lat, wgs84_lon, note

Chiave di join `site_id` presente in entrambe: FALSE

## Colonne per funzione (per identificare le chiavi di join)

- **opas_stations()**: station_id, eu_code, station_name, area_classification, active, external_id, startup_date, media_path, municipality_istat_code, municipality_name, province_istat_code, province_name, province_code, region_istat_code, region_name, locality, zone, basin, community, north_utm, east_utm, altitude, lat_wgs84, lon_wgs84, network_type_desc, network_type_name, roaming_type_desc, typology_desc, measure_type_desc, cadence_type_desc, cadence_type_min, dismiss_date, note, export_id, ws_name, national_code
- **opas_series()**: series_id, series_name, database_id, station_id, station_external_id, station_name, station_active, parameter_id, parameter_name, parameter_active, parameter_unit, parameter_conv_curr, parameter_conv_history, parameter_conv_unit, parameter_decimals, parameter_type_desc, parameter_cadence_type_desc, parameter_cadence_type_min, series_active, region_istat_code, region_name, station_param_active, parameter_note
- **opas_parameters()**: parameter_id, parameter_name, parameter_unit, parameter_conv_curr, conversion_history, parameter_conv_unit, decimals, active, type_desc, treatment, aggr_hh_enabled, aggr_hh_perc, aggr_dd_enabled, aggr_dd_perc, aggr_mm_enabled, aggr_mm_perc, aggr_yy_enabled, aggr_yy_perc, note, offset, info_note
- **opas_campaigns()**: 
- **opas_sites()**: site_id, site_name, network_names, municipality_name, province_name, region_name, locality, altitude, wgs84_lat, wgs84_lon, note

## Dataset inclusi nel pacchetto (utilizzabili senza rete)

_Nessun dataset trovato in `data/`._

