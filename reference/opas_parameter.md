# Get detailed metadata for a single OPAS parameter

Retrieves full metadata for one parameter by ID, including raw unit,
conversion factor, reporting unit, aggregation settings, and conversion
history.

## Usage

``` r
opas_parameter(parameter_id, auth = NULL)
```

## Arguments

- parameter_id:

  Integer. Parameter identifier as returned by the `parameter_id` column
  of
  [`opas_parameters`](https://jobonaf.github.io/ropas/reference/opas_parameters.md).

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A one-row [`tibble`](https://tibble.tidyverse.org/reference/tibble.html)
with all parameter fields. `conversion_history` is preserved as a
list-column where the single element is a tibble of all conversion
intervals. `date_from`/`date_to` entries of `"-infinity"` and
`"infinity"` are left as character strings.

## Examples

``` r
if (FALSE) { # \dontrun{
opas_parameter(7)   # Pressione
opas_parameter(29)  # SO2

# Inspect conversion history
p <- opas_parameter(29)
p$conversion_history[[1]]
} # }
```
