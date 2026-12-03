# Convert raw OPAS measurements using historical conversion factors

Applies the correct conversion factor for each observation timestamp,
using the full conversion history retrieved from the OPAS series
catalogue. Use this function when the requested period may span one or
more conversion factor changes.

## Usage

``` r
opas_convert_historical(data, auth = NULL, keep_raw = TRUE, verbose = FALSE)
```

## Arguments

- data:

  Tibble returned by
  [`opas_get_data`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
  or a sync function. Must contain columns `value_raw`, `datetime`
  (POSIXct), `series_id`, and `station_id`.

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
  retrieved and each series processed.

## Value

The input tibble with two additional columns:

- value:

  `value_raw` multiplied by the historically correct conversion factor
  for each observation. `NA` where no interval matched the observation
  date.

- parameter_unit_conv:

  Reporting unit after conversion, added when available from the
  catalogue.

A warning is emitted if any observations fall outside all known
conversion intervals, or if intervals overlap.

## Details

For short or recent periods where no factor change is expected, the
simpler
[`opas_convert`](https://jobonaf.github.io/ropas/reference/opas_convert.md)
is sufficient.

## Examples

``` r
if (FALSE) { # \dontrun{
data <- opas_get_data(
  12900,
  start = "2023-01-01T00:00:00",
  end   = "2025-12-31T23:59:59"
)
data_conv <- opas_convert_historical(data)

# Check how many distinct factors were applied
unique(data_conv$value / data_conv$value_raw)
} # }
```
