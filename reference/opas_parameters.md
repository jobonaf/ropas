# List OPAS measured parameters

Retrieves metadata for all parameters measured by OPAS stations,
including raw units, conversion factors, reporting units, and
aggregation settings.

## Usage

``` r
opas_parameters(auth = NULL)
```

## Arguments

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per parameter. Key columns:

- parameter_id:

  Unique parameter identifier.

- parameter_name:

  Human-readable parameter name, e.g. `"NO2"`.

- parameter_unit:

  Raw measurement unit used by the instrument, e.g. `"ppb"`.

- parameter_conv_curr:

  Current conversion factor used to transform raw measurements into the
  reporting unit.

- parameter_conv_unit:

  Reporting unit after applying `parameter_conv_curr`, e.g. `"µg/m³"`.

- conversion_history:

  List-column with historical conversion factors as a tibble of
  intervals per parameter; relevant for long time series spanning
  conversion changes.

## Examples

``` r
if (FALSE) { # \dontrun{
params <- opas_parameters()
params[, c("parameter_id", "parameter_name", "parameter_unit",
           "parameter_conv_curr", "parameter_conv_unit")]

# Inspect conversion history for the first parameter
params$conversion_history[[1]]
} # }
```
