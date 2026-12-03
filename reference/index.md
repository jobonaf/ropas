# Package index

## Authentication

Login, explicit authentication objects, and session management.

- [`opas_login()`](https://jobonaf.github.io/ropas/reference/opas_login.md)
  : Login to OPAS API
- [`opas_auth()`](https://jobonaf.github.io/ropas/reference/opas_auth.md)
  : Create an OPAS authentication object
- [`opas_current_auth()`](https://jobonaf.github.io/ropas/reference/opas_current_auth.md)
  : Get current OPAS authentication object
- [`opas_logout()`](https://jobonaf.github.io/ropas/reference/opas_logout.md)
  : Logout from OPAS API

## Metadata

Stations, sites, campaigns, parameters, and series catalogues.

- [`opas_stations()`](https://jobonaf.github.io/ropas/reference/opas_stations.md)
  : List OPAS monitoring stations
- [`opas_station()`](https://jobonaf.github.io/ropas/reference/opas_station.md)
  : Get detailed metadata for a single OPAS station
- [`opas_sites()`](https://jobonaf.github.io/ropas/reference/opas_sites.md)
  : List OPAS monitoring sites
- [`opas_campaigns()`](https://jobonaf.github.io/ropas/reference/opas_campaigns.md)
  : Retrieve OPAS station campaign allocations
- [`opas_station_parameters()`](https://jobonaf.github.io/ropas/reference/opas_station_parameters.md)
  : Retrieve station parameters for a specific OPAS station and
  parameter
- [`opas_parameters()`](https://jobonaf.github.io/ropas/reference/opas_parameters.md)
  : List OPAS measured parameters
- [`opas_parameter()`](https://jobonaf.github.io/ropas/reference/opas_parameter.md)
  : Get detailed metadata for a single OPAS parameter
- [`opas_parameter_types()`](https://jobonaf.github.io/ropas/reference/opas_parameter_types.md)
  : List OPAS parameter types
- [`opas_series()`](https://jobonaf.github.io/ropas/reference/opas_series.md)
  : List available OPAS data series

## Measurements

Hourly and daily measurement data.

- [`opas_get_data()`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
  : Retrieve OPAS time series measurements

## High-level data retrieval

Convenience functions for retrieving complete annual datasets.

- [`opas_get_year()`](https://jobonaf.github.io/ropas/reference/opas_get_year.md)
  : Download a full year of OPAS measurements
- [`opas_annual_stats()`](https://jobonaf.github.io/ropas/reference/opas_annual_stats.md)
  : Retrieve geocoded annual statistics for a region or station

## Unit conversion

Conversion of measurements using current or historical factors.

- [`opas_convert()`](https://jobonaf.github.io/ropas/reference/opas_convert.md)
  : Convert raw OPAS measurements to reporting units
- [`opas_convert_historical()`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md)
  : Convert raw OPAS measurements using historical conversion factors

## Station logs

Station log events over date-time ranges.

- [`opas_station_log()`](https://jobonaf.github.io/ropas/reference/opas_station_log.md)
  : Retrieve OPAS station log events

## Incremental synchronisation

Endpoints for retrieving inserted or updated measurements.

- [`opas_sync_series()`](https://jobonaf.github.io/ropas/reference/opas_sync_series.md)
  : Retrieve updated measurements for a single series
- [`opas_sync_station()`](https://jobonaf.github.io/ropas/reference/opas_sync_station.md)
  : Retrieve updated measurements for all series at a station
- [`opas_sync_region()`](https://jobonaf.github.io/ropas/reference/opas_sync_region.md)
  : Retrieve updated measurements for all series in a region

## Statistics and regulatory limits

Annual statistics and lookup tables for regulatory limits.

- [`opas_get_station_stats()`](https://jobonaf.github.io/ropas/reference/opas_get_station_stats.md)
  : Retrieve OPAS annual statistics for a station
- [`opas_get_series_stats()`](https://jobonaf.github.io/ropas/reference/opas_get_series_stats.md)
  : Retrieve OPAS annual statistics for a series
- [`opas_limits()`](https://jobonaf.github.io/ropas/reference/opas_limits.md)
  : Get OPAS regulatory limits
- [`opas_statistics()`](https://jobonaf.github.io/ropas/reference/opas_statistics.md)
  : Get OPAS statistic types
- [`opas_statistics_limits()`](https://jobonaf.github.io/ropas/reference/opas_statistics_limits.md)
  : Get OPAS statistic-pollutant-limit combinations
