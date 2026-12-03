# Changelog

## ropas 0.2.0

### New features

- Added
  [`opas_sites()`](https://jobonaf.github.io/ropas/reference/opas_sites.md)
  to retrieve OPAS monitoring site metadata, including geographic
  coordinates and network names.
- Added
  [`opas_campaigns()`](https://jobonaf.github.io/ropas/reference/opas_campaigns.md)
  to retrieve campaign allocation metadata for a station, with optional
  filtering by date-time (`at` argument).
- Added
  [`opas_station_parameters()`](https://jobonaf.github.io/ropas/reference/opas_station_parameters.md)
  to retrieve detailed metadata for a specific station-parameter
  combination.
- Added
  [`opas_station_log()`](https://jobonaf.github.io/ropas/reference/opas_station_log.md)
  to retrieve station maintenance and validation log entries for a given
  time range.
- Added
  [`opas_convert()`](https://jobonaf.github.io/ropas/reference/opas_convert.md)
  to apply the current conversion factor to raw measurements, retrieving
  factors automatically from the OPAS series catalogue. One catalogue
  call is made per distinct station.
- Added
  [`opas_convert_historical()`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md)
  to apply historically correct conversion factors to each observation
  timestamp, using the full conversion history from the series
  catalogue.
- Added
  [`opas_get_year()`](https://jobonaf.github.io/ropas/reference/opas_get_year.md)
  to download a full calendar year of hourly or daily measurements for
  all series in a region or at a station. Supports optional validity
  filtering via `valid_only`. Parallel download is possible via
  [`parallel::makeCluster()`](https://rdrr.io/r/parallel/makeCluster.html)
  and `parLapply()` with an explicit `auth` object; benchmarks on FVG O3
  (24 series, 2024) show ~1.9x speedup with 4 cores over sequential
  download.
- Added
  [`opas_annual_stats()`](https://jobonaf.github.io/ropas/reference/opas_annual_stats.md)
  to retrieve pre-computed annual statistics joined with station
  coordinates and parameter metadata, ready for spatial analysis and
  indicator kriging. Supports optional filtering by `parameter_id`.

### Bug fixes

- [`opas_get_data()`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
  now correctly reflects the catalogue `series_id` in the output tibble.
  Previously, the OPAS API returned an internal identifier in the
  `series_id` field of `/series-data/` responses, which could differ
  from the catalogue value. Fixed server-side by the OPAS developers.
- [`opas_series()`](https://jobonaf.github.io/ropas/reference/opas_series.md),
  [`opas_parameters()`](https://jobonaf.github.io/ropas/reference/opas_parameters.md),
  [`opas_station()`](https://jobonaf.github.io/ropas/reference/opas_station.md),
  [`opas_station_parameters()`](https://jobonaf.github.io/ropas/reference/opas_station_parameters.md),
  and
  [`opas_parameter()`](https://jobonaf.github.io/ropas/reference/opas_parameter.md)
  now return one row per series or parameter, with `conversion_history`
  as a proper list-column where each element is a tibble of all
  conversion intervals for that series. Previously,
  [`dplyr::bind_rows()`](https://dplyr.tidyverse.org/reference/bind_rows.html)
  exploded the JSON array into one row per interval, duplicating all
  other fields.

### Internal changes

- Added `.opas_collect_conv_history()`: shared helper that pre-collects
  conversion history intervals into a single data frame per object
  before
  [`dplyr::bind_rows()`](https://dplyr.tidyverse.org/reference/bind_rows.html),
  used by
  [`opas_parameters()`](https://jobonaf.github.io/ropas/reference/opas_parameters.md),
  [`opas_station()`](https://jobonaf.github.io/ropas/reference/opas_station.md),
  and
  [`opas_station_parameters()`](https://jobonaf.github.io/ropas/reference/opas_station_parameters.md).
- Added `.opas_check_region_station()`: shared helper that validates the
  mutual exclusivity of `region` and `station` arguments, used by
  [`opas_get_year()`](https://jobonaf.github.io/ropas/reference/opas_get_year.md)
  and
  [`opas_annual_stats()`](https://jobonaf.github.io/ropas/reference/opas_annual_stats.md).
- Added `.opas_fetch_conversion_lookup()`: shared helper that retrieves
  conversion factors and history from the series catalogue for all
  distinct stations in a dataset, used by
  [`opas_convert()`](https://jobonaf.github.io/ropas/reference/opas_convert.md)
  and
  [`opas_convert_historical()`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md).
- Added `.opas_apply_historical_factors()`: shared helper that performs
  the interval join between observation timestamps and conversion
  history, used by
  [`opas_convert_historical()`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md).

## ropas 0.1.0

### New features

- Added authentication workflows with explicit `auth` objects.
- Added metadata endpoints for stations, sites, campaigns, parameters
  and series.
- Added hourly and daily measurement retrieval.
- Added incremental synchronisation endpoints.
- Added annual statistics and regulatory limit lookup endpoints.
- Added station log endpoint.
- Added OPAS API contract tests.

### Improvements

- Added robust parsing for optional and nested API fields.
- Added fallback handling for gzip-compressed responses without usable
  `Content-Encoding`.
- Added diagnostic options via `ropas.verbose` and
  `ropas.warn_unexpected_gzip`.
- Added technical notes on OPAS API field semantics.
