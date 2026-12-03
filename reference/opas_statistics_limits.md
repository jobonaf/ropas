# Get OPAS statistic-pollutant-limit combinations

Retrieves the full cross-reference table linking pollutants, statistic
types, and regulatory limits, including the temporal validity of each
limit. This is the pre-joined version of
[`opas_limits`](https://jobonaf.github.io/ropas/reference/opas_limits.md)
and
[`opas_statistics`](https://jobonaf.github.io/ropas/reference/opas_statistics.md).

## Usage

``` r
opas_statistics_limits(auth = NULL)
```

## Arguments

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per statistic × pollutant × limit combination:

- stat_poll_id:

  Unique identifier for the statistic-pollutant combination; foreign key
  in statistics results.

- stat_poll_type:

  Aggregation period: `"D"` = daily, `"M"` = monthly, `"Y"` = annual.

- stat_poll_active:

  Logical; whether this combination is active.

- pollutant_id, parameter_id, pollutant_name:

  Pollutant identifiers.

- statistic_id, statistic_description, statistic_active:

  Statistic type fields.

- limit_id, limit_description, limit_threshold, limit_exceedances,
  limit_unit:

  Limit definition fields.

- limit_from, limit_to:

  Temporal validity of the limit as character strings; `"-infinity"` and
  `"infinity"` are left as-is and are not coerced to `Date`.

## Details

Useful for understanding which limits apply to a given pollutant and
statistic, and for interpreting the `limit_id` column returned by
[`opas_get_station_stats`](https://jobonaf.github.io/ropas/reference/opas_get_station_stats.md)
and
[`opas_get_series_stats`](https://jobonaf.github.io/ropas/reference/opas_get_series_stats.md).

## Examples

``` r
if (FALSE) { # \dontrun{
sl <- opas_statistics_limits()

# Annual limits only
sl[sl$stat_poll_type == "Y", ]

# All limits for NO2
sl[sl$pollutant_name == "NO2", ]

auth <- opas_auth("user@arpa.fvg.it", "my_password")
opas_statistics_limits(auth = auth)
} # }
```
