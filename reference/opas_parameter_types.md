# List OPAS parameter types

Retrieves the classification of parameters into categories (e.g.
*Chimici*, *Meteo*). Useful for filtering the output of
[`opas_parameters`](https://jobonaf.github.io/ropas/reference/opas_parameters.md)
by category.

## Usage

``` r
opas_parameter_types(auth = NULL)
```

## Arguments

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per parameter type, containing at minimum a type identifier and
a description.

## Examples

``` r
if (FALSE) { # \dontrun{
opas_parameter_types()
} # }
```
