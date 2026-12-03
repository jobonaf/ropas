# List available OPAS data series

Retrieves the catalogue of data series from the OPAS API. Each series
corresponds to one parameter measured at one station, and carries the
`series_id` needed to download measurements via
[`opas_get_data`](https://jobonaf.github.io/ropas/reference/opas_get_data.md).

## Usage

``` r
opas_series(region = NULL, station = NULL, auth = NULL)
```

## Arguments

- region:

  Character or integer. ISTAT region code. Single-digit values are
  accepted and padded automatically, e.g. `6` or `"6"` become `"06"`.
  Valid values: `"01"`–`"20"`.

- station:

  Integer or character. Station ID as returned by the `station_id`
  column of
  [`opas_stations`](https://jobonaf.github.io/ropas/reference/opas_stations.md).

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per series. Key columns include:

- series_id:

  Unique series identifier; use this with
  [`opas_get_data`](https://jobonaf.github.io/ropas/reference/opas_get_data.md).

- station_id, station_name:

  Station identifiers.

- parameter_id, parameter_name:

  Parameter identifiers.

- parameter_unit:

  Raw measurement unit, e.g. `"ppb"`.

- parameter_conv_curr:

  Current conversion factor used to transform raw measurements into the
  reporting unit.

- parameter_conv_unit:

  Reporting unit after applying `parameter_conv_curr`, e.g. `"µg/m³"`.

- parameter_conv_history:

  Conversion factor history as a list-column. Each element is a
  [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
  columns `index` (integer), `value` (numeric), `date_from` (character,
  ISO 8601 or `"-infinity"`), `date_to` (character, ISO 8601 or
  `"infinity"`). Use `parameter_conv_history[[i]]` to access the full
  history for row `i`. Required by
  [`opas_convert_historical`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md).

- region_istat_code, region_name:

  Region identifiers.

## Details

Exactly one of `region` or `station` should normally be supplied.
Calling the function with no arguments fetches the full catalogue, which
can be a large object; a confirmation prompt is shown in interactive
sessions.

## Examples

``` r
if (FALSE) { # \dontrun{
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
} # }
```
