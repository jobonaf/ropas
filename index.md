# ropas

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/jobonaf/ropas/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/jobonaf/ropas/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/jobonaf/ropas/graph/badge.svg)](https://app.codecov.io/gh/jobonaf/ropas)
[![api-contract](https://github.com/jobonaf/ropas/actions/workflows/api-contract.yaml/badge.svg)](https://github.com/jobonaf/ropas/actions/workflows/api-contract.yaml)

`ropas` is an R client for the [OPAS](https://opas.isprambiente.it)
(OPen Air System) REST API.

The package provides access to the OPAS endpoints for:

- monitoring stations, sites and campaigns;
- parameters and data-series catalogues;
- hourly measurements and daily aggregates;
- current and historical unit conversion;
- incremental synchronisation;
- annual statistics and regulatory reference tables.

OPAS contains data supplied by participating Italian environmental
agencies. The catalogue exposed by the service should not be assumed to
represent the complete official national air-quality monitoring network.

> \[!IMPORTANT\] `ropas` is an independent, community-developed client.
> It is not affiliated with, endorsed by, or maintained by the
> organisation that operates OPAS. In particular, OPAS is not maintained
> or managed by ISPRA. The hostname and references to ISPRA identify the
> public endpoint currently used by the client, not responsibility for
> operating the OPAS platform.

## Documentation

- [Package website](https://jobonaf.github.io/ropas/)
- [Getting
  started](https://jobonaf.github.io/ropas/articles/getting-started-opas.html)
- [Per
  cominciare](https://jobonaf.github.io/ropas/articles/per-cominciare.html)
- [Function
  reference](https://jobonaf.github.io/ropas/reference/index.html)

## Installation

Install the development version from GitHub:

``` r

# install.packages("pak")
pak::pak("jobonaf/ropas")
```

Alternatively:

``` r

# install.packages("remotes")
remotes::install_github("jobonaf/ropas")
```

## Quick start

Store credentials in environment variables, for example in a private
`.Renviron` file:

``` text
OPAS_USER=your-user
OPAS_PASSWORD=your-password
```

Restart R after editing `.Renviron`, then use an explicit authentication
object:

``` r

library(ropas)

auth <- opas_auth(
  Sys.getenv("OPAS_USER"),
  Sys.getenv("OPAS_PASSWORD")
)

# Browse series available for Friuli-Venezia Giulia (ISTAT code "06")
series <- opas_series(region = "06", auth = auth)

series[, c(
  "series_id",
  "station_name",
  "parameter_name",
  "parameter_unit",
  "parameter_conv_curr",
  "parameter_conv_unit"
)]

# Download the last 24 hourly observations for a known series
data <- opas_get_data(
  series_id = 12900L,
  last_hours = 24L,
  auth = auth
)

# Keep valid and reconstructed observations
data_usable <- data[
  !is.na(data$post_validity_code) &
    data$post_validity_code >= 0L,
]

# Convert from the raw unit to the current reporting unit
data_converted <- opas_convert(data_usable, auth = auth)
```

The introductory vignettes provide the same workflow with live,
lightweight queries against OPAS.

## Authentication

Interactive workflows can store authentication state for the current R
session:

``` r

opas_login(
  Sys.getenv("OPAS_USER"),
  Sys.getenv("OPAS_PASSWORD")
)
```

API functions then use the stored state automatically. For reproducible,
non-interactive or process-based workflows, prefer an explicit object:

``` r

auth <- opas_auth(
  Sys.getenv("OPAS_USER"),
  Sys.getenv("OPAS_PASSWORD")
)

series <- opas_series(region = "06", auth = auth)
data <- opas_get_data(12900L, last_hours = 24L, auth = auth)
```

Inspect or clear the package-global state with:

``` r

opas_current_auth()
opas_logout()
```

[`opas_logout()`](https://jobonaf.github.io/ropas/reference/opas_logout.md)
clears the local authentication state and attempts a server-side logout
on a best-effort basis.

## Main functions

### Metadata

| Function | Description |
|----|----|
| [`opas_stations()`](https://jobonaf.github.io/ropas/reference/opas_stations.md) | List stations, optionally filtered by ISTAT region code |
| [`opas_station()`](https://jobonaf.github.io/ropas/reference/opas_station.md) | Retrieve one station and its metadata |
| [`opas_sites()`](https://jobonaf.github.io/ropas/reference/opas_sites.md) | Retrieve monitoring-site metadata |
| [`opas_campaigns()`](https://jobonaf.github.io/ropas/reference/opas_campaigns.md) | Retrieve campaign allocations for a station |
| [`opas_parameters()`](https://jobonaf.github.io/ropas/reference/opas_parameters.md) | List parameters and conversion metadata |
| [`opas_parameter()`](https://jobonaf.github.io/ropas/reference/opas_parameter.md) | Retrieve one parameter |
| [`opas_parameter_types()`](https://jobonaf.github.io/ropas/reference/opas_parameter_types.md) | List parameter categories |
| [`opas_station_parameters()`](https://jobonaf.github.io/ropas/reference/opas_station_parameters.md) | Retrieve parameter metadata for a station |
| [`opas_series()`](https://jobonaf.github.io/ropas/reference/opas_series.md) | List available data series |

### Measurements and conversion

| Function | Description |
|----|----|
| [`opas_get_data()`](https://jobonaf.github.io/ropas/reference/opas_get_data.md) | Download hourly measurements or daily aggregates |
| [`opas_get_year()`](https://jobonaf.github.io/ropas/reference/opas_get_year.md) | Retrieve annual data for a station or region |
| [`opas_convert()`](https://jobonaf.github.io/ropas/reference/opas_convert.md) | Apply the current conversion factor |
| [`opas_convert_historical()`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md) | Apply factors valid at each observation date |

### Synchronisation

| Function | Description |
|----|----|
| [`opas_sync_series()`](https://jobonaf.github.io/ropas/reference/opas_sync_series.md) | Retrieve records inserted or updated for one series |
| [`opas_sync_station()`](https://jobonaf.github.io/ropas/reference/opas_sync_station.md) | Retrieve updates for a station |
| [`opas_sync_region()`](https://jobonaf.github.io/ropas/reference/opas_sync_region.md) | Retrieve updates for a region |

### Statistics and regulatory references

| Function | Description |
|----|----|
| [`opas_annual_stats()`](https://jobonaf.github.io/ropas/reference/opas_annual_stats.md) | Retrieve annual statistics for a station or region |
| [`opas_get_station_stats()`](https://jobonaf.github.io/ropas/reference/opas_get_station_stats.md) | Retrieve pre-computed annual station statistics |
| [`opas_get_series_stats()`](https://jobonaf.github.io/ropas/reference/opas_get_series_stats.md) | Retrieve pre-computed annual series statistics |
| [`opas_limits()`](https://jobonaf.github.io/ropas/reference/opas_limits.md) | Retrieve limit definitions |
| [`opas_statistics()`](https://jobonaf.github.io/ropas/reference/opas_statistics.md) | Retrieve statistic definitions |
| [`opas_statistics_limits()`](https://jobonaf.github.io/ropas/reference/opas_statistics_limits.md) | Retrieve statistic-pollutant-limit mappings |

## Retrieving data

[`opas_get_data()`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
supports three mutually exclusive retrieval modes:

``` r

# Last N hourly observations
opas_get_data(12900L, last_hours = 24L, auth = auth)

# Last N daily aggregates
opas_get_data(12900L, last_days = 30L, auth = auth)

# Custom range, hourly observations
opas_get_data(
  12900L,
  start = "2026-01-01T00:00:00",
  end = "2026-03-31T23:59:59",
  auth = auth
)

# Custom range, daily aggregates
opas_get_data(
  12900L,
  start = "2026-01-01T00:00:00",
  end = "2026-03-31T23:59:59",
  daily = TRUE,
  auth = auth
)
```

The returned tibble includes series, station and parameter context. The
API field `measure_value` is exposed as `value_raw`.

## Units and conversion factors

Measurement endpoints return raw instrument values. Catalogue endpoints
expose:

- `parameter_unit`: raw unit;
- `parameter_conv_curr`: current conversion factor;
- `parameter_conv_unit`: reporting unit;
- `conversion_history`: dated conversion intervals, when available.

For short recent periods, apply the current factor:

``` r

converted <- opas_convert(data, auth = auth)
```

For periods that may cross a factor change:

``` r

converted <- opas_convert_historical(data, auth = auth)
```

Both helpers preserve `value_raw` and add the converted value and unit.

## Validity codes

`post_validity_code` is the primary field for basic filtering:

|   Code | Meaning                   |
|-------:|---------------------------|
|    `0` | Valid                     |
|    `1` | Reconstructed             |
|   `-1` | Suspect                   |
| `< -1` | Invalid for another cause |

Strictly valid observations:

``` r

data_valid <- data[
  !is.na(data$post_validity_code) &
    data$post_validity_code == 0L,
]
```

Valid and reconstructed observations:

``` r

data_usable <- data[
  !is.na(data$post_validity_code) &
    data$post_validity_code >= 0L,
]
```

Other validity fields, including `measure_code`, `auto_validity_code`
and `final_validity_code`, are retained when supplied by the API. Their
meaning must be interpreted in the context of the data provider and
intended use.

## Timestamps

Measurement timestamps do not include an explicit offset. `ropas` parses
them as fixed Italian standard time, UTC+1 without daylight-saving
adjustment:

``` r

tz = "Etc/GMT-1"
```

The parsed column is `datetime`. Daily aggregates are timestamped at
midnight of the reference day. Synchronisation timestamps are parsed as
UTC when the corresponding endpoints provide them.

## Incremental synchronisation

``` r

opas_sync_series(
  series_id = 12900L,
  since = "2026-06-01T00:00:00",
  auth = auth
)

opas_sync_station(
  station_id = 1167L,
  since = "2026-06-01T00:00:00",
  auth = auth
)

opas_sync_region(
  region = "06",
  since = "2026-06-01T00:00:00",
  auth = auth
)
```

Region-level synchronisation may return large results. Prefer recent
timestamps or station-level requests in operational pipelines.

## Diagnostics

Enable request-level diagnostics with:

``` r

options(ropas.verbose = TRUE)
```

Some endpoints may return gzip-compressed content without a usable
`Content-Encoding` header. `ropas` applies a fallback decompression
strategy. The related warnings can be disabled in controlled operational
pipelines:

``` r

options(ropas.warn_unexpected_gzip = FALSE)
```

## Region ISTAT codes

The API uses two-digit ISTAT region codes. Single-digit inputs such as
`6` and `"6"` are normalised to `"06"`.

``` r

opas_stations(region = "06", auth = auth)
opas_series(region = "06", auth = auth)
```

## Development status

`ropas` is experimental. The package prioritises faithful access to the
OPAS API, explicit handling of authentication and validity metadata, and
reproducible retrieval and conversion workflows. API availability,
catalogue contents and response schemas remain external dependencies and
may change.

## License

GPL-3.
