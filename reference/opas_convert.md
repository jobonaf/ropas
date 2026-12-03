# Convert raw OPAS measurements to reporting units

Applies the current conversion factor to the `value_raw` column of a
tibble returned by
[`opas_get_data`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
or a sync function.

## Usage

``` r
opas_convert(data, auth = NULL, keep_raw = TRUE, verbose = FALSE)
```

## Arguments

- data:

  Tibble returned by
  [`opas_get_data`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
  or a sync function
  ([`opas_sync_series`](https://jobonaf.github.io/ropas/reference/opas_sync_series.md),
  etc.). Must contain columns `value_raw`, `series_id`, and
  `station_id`.

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

- keep_raw:

  Logical. If `TRUE` (default), `value_raw` is kept alongside `value`.
  If `FALSE`, `value_raw` is removed.

- verbose:

  Logical. If `TRUE`, emits a message for each station catalogue
  retrieved.

## Value

The input tibble with two additional columns:

- value:

  `value_raw` multiplied by the current conversion factor. Placed
  immediately after `value_raw` when `keep_raw = TRUE`.

- parameter_unit_conv:

  Reporting unit after conversion, e.g. `"µg/m³"`. Added when available
  from the catalogue.

If `keep_raw = FALSE`, `value_raw` is removed and `value` takes its
position.

## Details

Conversion factors and reporting units are retrieved automatically from
the OPAS series catalogue using the `station_id` values present in
`data`. One catalogue call is made per distinct station; series from the
same station share a single call.

**Important:** this function uses the current conversion factor
(`parameter_conv_curr`), which is the factor in use at the time of the
API call. It is safe when the requested period does not span a
conversion factor change. For long historical series, use
[`opas_convert_historical`](https://jobonaf.github.io/ropas/reference/opas_convert_historical.md)
instead.

## Examples

``` r
if (FALSE) { # \dontrun{
data <- opas_get_data(12900, last_hours = 48)
data_conv <- opas_convert(data)

# Explicit auth for parallel workflows
auth <- opas_auth("user@arpa.fvg.it", "my_password")
data_conv <- opas_convert(data, auth = auth)

# Drop raw values
data_conv <- opas_convert(data, keep_raw = FALSE)
} # }
```
