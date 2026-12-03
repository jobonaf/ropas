# Get OPAS regulatory limits

Retrieves the table of regulatory limit definitions used by the OPAS
system. Each row defines a limit threshold and the maximum number of
allowed exceedances per year for a given pollutant statistic.

## Usage

``` r
opas_limits(auth = NULL)
```

## Arguments

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per limit definition:

- limit_id:

  Unique limit identifier; used as a foreign key in
  [`opas_statistics_limits`](https://jobonaf.github.io/ropas/reference/opas_statistics_limits.md)
  and in statistics results.

- limit_description:

  Human-readable description including pollutant, statistic type,
  threshold, and allowed exceedances.

- limit_threshold:

  Numerical threshold value.

- limit_exceedances:

  Maximum number of allowed exceedances per year; `NA` when no
  exceedance count applies.

- limit_unit:

  Physical unit of the threshold.

## Details

This is a static reference table; it does not contain observed
exceedances. For observed results against limits, use
[`opas_get_station_stats`](https://jobonaf.github.io/ropas/reference/opas_get_station_stats.md)
or
[`opas_get_series_stats`](https://jobonaf.github.io/ropas/reference/opas_get_series_stats.md).

## Examples

``` r
if (FALSE) { # \dontrun{
opas_limits()

auth <- opas_auth("user@arpa.fvg.it", "my_password")
opas_limits(auth = auth)
} # }
```
