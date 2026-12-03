# Retrieve station parameters for a specific OPAS station and parameter

Retrieves detailed station metadata and the corresponding parameter
series metadata for a given station-parameter combination.

## Usage

``` r
opas_station_parameters(station_id, parameter_id, auth = NULL)
```

## Arguments

- station_id:

  Integer. Station identifier as returned by
  [`opas_stations`](https://jobonaf.github.io/ropas/reference/opas_stations.md).

- parameter_id:

  Integer. Parameter identifier as returned by
  [`opas_parameters`](https://jobonaf.github.io/ropas/reference/opas_parameters.md).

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
  one row per matching parameter series. Key columns include
  `series_id`, `parameter_id`, `parameter_name`, `parameter_unit`,
  `parameter_conv_curr`, and `parameter_conv_unit`. `conversion_history`
  is preserved as a list-column where each element is a tibble of all
  conversion intervals for that series.

## Details

The returned structure is intentionally consistent with
[`opas_station`](https://jobonaf.github.io/ropas/reference/opas_station.md):
a named list with a one-row station tibble and a parameter-series
tibble.

## Examples

``` r
if (FALSE) { # \dontrun{
opas_station_parameters(station_id = 1167, parameter_id = 34)

auth <- opas_auth("user@arpa.fvg.it", "my_password")
opas_station_parameters(1167, 34, auth = auth)
} # }
```
