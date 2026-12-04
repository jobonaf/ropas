# Getting started with ropas

## Overview

`ropas` provides access to the OPAS environmental monitoring web
services maintained by ISPRA. This vignette illustrates a small
end-to-end workflow: authentication, catalogue inspection, retrieval of
24 recent hourly observations, validity filtering, and conversion to the
reporting unit.

The live examples use the environment variables `OPAS_USER` and
`OPAS_PASSWORD`. Credentials and tokens are never printed. If the
variables are unavailable, the vignette remains buildable but the live
API chunks are skipped.

## Installation

``` r

# install.packages("pak")
pak::pak("jobonaf/ropas")
```

``` r

library(ropas)
```

## Authentication

For local interactive work, store the credentials in a private
`.Renviron` file:

``` text
OPAS_USER=your-user
OPAS_PASSWORD=your-password
```

Restart R after editing `.Renviron`, then verify only that both
variables are available:

``` r

stopifnot(
  nzchar(Sys.getenv("OPAS_USER")),
  nzchar(Sys.getenv("OPAS_PASSWORD"))
)
```

Never commit `.Renviron`, passwords, or tokens. Create an explicit
authentication object so that the workflow does not depend on
package-global authentication state:

``` r

auth <- opas_auth(
  Sys.getenv("OPAS_USER"),
  Sys.getenv("OPAS_PASSWORD")
)
```

## Find a monitoring series

[`opas_series()`](https://jobonaf.github.io/ropas/reference/opas_series.md)
accepts either an ISTAT region code or a station identifier. Here the
catalogue is restricted to Friuli-Venezia Giulia (`"06"`).

``` r

series_fvg <- opas_series(region = "06", auth = auth)

nrow(series_fvg)
#> [1] 4471
```

A compact view of the fields most useful for selecting a series is:

``` r

series_fvg[
  c(
    "series_id", "series_name", "station_id", "station_name",
    "parameter_id", "parameter_name", "parameter_unit",
    "parameter_conv_unit", "parameter_cadence_type_desc",
    "series_active"
  )
] |>
  utils::head(6)
#> # A tibble: 6 × 10
#>   series_id series_name station_id station_name parameter_id parameter_name
#>       <int> <chr>            <int> <chr>               <int> <chr>         
#> 1       123 NOx               1135 MM-TS (TS)             30 NOx           
#> 2       124 NO                1135 MM-TS (TS)             31 NO            
#> 3       125 NO2               1135 MM-TS (TS)             32 NO2           
#> 4       397 O3                1135 MM-TS (TS)             34 O3            
#> 5       436 Pressione         1135 MM-TS (TS)              7 Pressione     
#> 6       133 PM10              1135 MM-TS (TS)             50 PM10          
#> # ℹ 4 more variables: parameter_unit <chr>, parameter_conv_unit <chr>,
#> #   parameter_cadence_type_desc <chr>, series_active <lgl>
```

For a reproducible and lightweight website build, the following examples
use series `12900`, ozone measured at **Brugnera - via Villa Varda**.
The catalogue reports raw values in `ppb`; conversion metadata
identifies the reporting unit as `µg/m³`.

Verify that this series is still present before requesting data:

``` r

series_id <- 12900L

keep <- !is.na(series_fvg$series_id) &
  series_fvg$series_id == series_id

selected_series <- series_fvg[keep, ]

selected_series[
  c(
    "series_id", "station_id", "station_name", "parameter_name",
    "parameter_unit", "parameter_conv_unit",
    "parameter_cadence_type_desc", "series_active"
  )
]
#> # A tibble: 1 × 8
#>   series_id station_id station_name               parameter_name parameter_unit
#>       <int>      <int> <chr>                      <chr>          <chr>         
#> 1     12900       1173 Brugnera - via Villa Varda O3             ppb           
#> # ℹ 3 more variables: parameter_conv_unit <chr>,
#> #   parameter_cadence_type_desc <chr>, series_active <lgl>
```

## Retrieve 24 recent observations

[`opas_get_data()`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
supports recent hours, recent daily aggregates, and custom ranges. Using
`last_hours = 24` keeps the online example small and avoids hard-coding
a historical interval.

``` r

o3_raw <- opas_get_data(
  series_id = series_id,
  last_hours = 24L,
  auth = auth
)

nrow(o3_raw)
#> [1] 24
```

The main output fields are the timestamp, raw value, raw unit, coverage,
and validity codes:

``` r

o3_raw[
  c(
    "datetime", "value_raw", "parameter_unit", "measure_perc",
    "post_validity_code", "final_validity_code"
  )
] |>
  utils::head(8)
#> # A tibble: 8 × 6
#>   datetime            value_raw parameter_unit measure_perc post_validity_code
#>   <dttm>                  <dbl> <chr>                 <int>              <int>
#> 1 2026-12-03 21:00:00       4.6 ppb                      99                  0
#> 2 2026-12-03 22:00:00       2.9 ppb                      99                  0
#> 3 2026-12-03 23:00:00       2.3 ppb                      99                  0
#> 4 2026-12-04 00:00:00       2.2 ppb                      97                  0
#> 5 2026-12-04 01:00:00       2.1 ppb                      99                  0
#> 6 2026-12-04 02:00:00       1.2 ppb                      34                 -4
#> 7 2026-12-04 03:00:00       1.5 ppb                      99                  0
#> 8 2026-12-04 04:00:00       1.2 ppb                      99                  0
#> # ℹ 1 more variable: final_validity_code <int>
```

OPAS timestamps are represented by `ropas` as `POSIXct` in fixed Italian
standard time (`Etc/GMT-1`). The API’s `measure_value` is exposed as
`value_raw`.

## Inspect validity

For `post_validity_code`, values `0` and `1` identify valid and
reconstructed records, while negative values identify invalid records.
Keep the filtering step explicit:

``` r

table(o3_raw$post_validity_code, useNA = "ifany")
#> 
#> -4  0 
#>  1 23

o3_valid <- o3_raw[
  !is.na(o3_raw$post_validity_code) &
    o3_raw$post_validity_code >= 0L,
]

nrow(o3_valid)
#> [1] 23
```

Other validity fields, including `measure_code`, `auto_validity_code`,
and `final_validity_code`, are retained in the result. Their
interpretation may depend on the data provider and intended use.

## Convert to the reporting unit

[`opas_convert()`](https://jobonaf.github.io/ropas/reference/opas_convert.md)
retrieves the current conversion metadata for the station and adds
`value` and `parameter_unit_conv`. It is appropriate for a short recent
period that does not span a factor change.

``` r

o3 <- opas_convert(o3_valid, auth = auth)

o3[
  c(
    "datetime", "value_raw", "parameter_unit",
    "value", "parameter_unit_conv", "post_validity_code"
  )
] |>
  utils::head(8)
#> # A tibble: 8 × 6
#>   datetime            value_raw parameter_unit value parameter_unit_conv
#>   <dttm>                  <dbl> <chr>          <dbl> <chr>              
#> 1 2026-12-03 21:00:00       4.6 ppb              9.2 µg/m³              
#> 2 2026-12-03 22:00:00       2.9 ppb              5.8 µg/m³              
#> 3 2026-12-03 23:00:00       2.3 ppb              4.6 µg/m³              
#> 4 2026-12-04 00:00:00       2.2 ppb              4.4 µg/m³              
#> 5 2026-12-04 01:00:00       2.1 ppb              4.2 µg/m³              
#> 6 2026-12-04 03:00:00       1.5 ppb              3   µg/m³              
#> 7 2026-12-04 04:00:00       1.2 ppb              2.4 µg/m³              
#> 8 2026-12-04 05:00:00       0.8 ppb              1.6 µg/m³              
#> # ℹ 1 more variable: post_validity_code <int>
```

For long historical periods that may cross conversion-factor changes,
use
[`opas_convert_historical()`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md)
instead.

``` r

o3_historical <- opas_convert_historical(o3_raw, auth = auth)
```

## Daily aggregates and custom ranges

The same function provides alternative retrieval modes:

``` r

# Last seven daily aggregates
opas_get_data(series_id, last_days = 7L, auth = auth)

# Hourly values for a fixed interval
opas_get_data(
  series_id,
  start = "2024-03-01T00:00:00",
  end   = "2024-03-01T23:59:59",
  auth  = auth
)

# Daily aggregates for a fixed interval
opas_get_data(
  series_id,
  start = "2024-03-01T00:00:00",
  end   = "2024-03-31T23:59:59",
  daily = TRUE,
  auth  = auth
)
```

Only one retrieval mode may be used in a call: `last_hours`,
`last_days`, or the pair `start`/`end`.

## Automated website build

The pkgdown workflow receives credentials from the GitHub Actions
repository secrets `OPAS_USER` and `OPAS_PASSWORD`. Pull requests from
forks and local checks may not receive those secrets; in that case, the
live chunks are skipped and the vignette still builds successfully.
