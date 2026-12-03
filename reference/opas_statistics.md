# Get OPAS statistic types

Retrieves the table of statistic types defined in the OPAS system (e.g.
hourly mean, daily mean, annual mean).

## Usage

``` r
opas_statistics(auth = NULL)
```

## Arguments

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per statistic type:

- statistic_id:

  Unique statistic identifier.

- statistic_description:

  Human-readable description (e.g. `"Media"`, `"Media giornaliera"`).

- statistic_active:

  Logical; whether the statistic is currently in use.

- statistic_order:

  Display order.

## Details

This is a static reference table. For the mapping between statistics,
pollutants, and regulatory limits, use
[`opas_statistics_limits`](https://jobonaf.github.io/ropas/reference/opas_statistics_limits.md).

## Examples

``` r
if (FALSE) { # \dontrun{
opas_statistics()

auth <- opas_auth("user@arpa.fvg.it", "my_password")
opas_statistics(auth = auth)
} # }
```
