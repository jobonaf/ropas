# Get detailed metadata for a single OPAS station

Retrieves full metadata for one station by ID, including the list of all
parameters (data series) currently or historically measured at that
station.

## Usage

``` r
opas_station(station_id, auth = NULL)
```

## Arguments

- station_id:

  Integer. Station identifier as returned by the `station_id` column of
  [`opas_stations`](https://jobonaf.github.io/ropas/reference/opas_stations.md).

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A named list with two elements:

- station:

  A one-row
  [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
  station metadata.

- parameters:

  A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
  one row per parameter measured at the station. When present, fields
  are renamed consistently to `parameter_name`, `parameter_unit`,
  `parameter_conv_curr`, and `parameter_conv_unit`. `conversion_history`
  is preserved as a list-column where each element is a tibble of all
  conversion intervals for that parameter.

## Examples

``` r
if (FALSE) { # \dontrun{
det <- opas_station(1167)
det$station
det$parameters
det$parameters$conversion_history[[1]]
} # }
```
