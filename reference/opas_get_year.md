# Download a full year of OPAS measurements

Retrieves all hourly or daily measurements for a full calendar year, for
all series in a region or at a single station. The result is a single
tibble ready for joining with model output.

## Usage

``` r
opas_get_year(
  year,
  region = NULL,
  station = NULL,
  daily = FALSE,
  valid_only = FALSE,
  auth = NULL,
  verbose = FALSE
)
```

## Arguments

- year:

  Integer. Four-digit completed calendar year, e.g. `2024`.

- region:

  Character or integer. ISTAT region code. Passed to
  [`opas_series`](https://jobonaf.github.io/ropas/reference/opas_series.md).
  Provide either `region` or `station`, not both.

- station:

  Integer. Station ID. Passed to
  [`opas_series`](https://jobonaf.github.io/ropas/reference/opas_series.md).
  Provide either `region` or `station`, not both.

- daily:

  Logical. If `TRUE`, retrieves daily aggregates via the
  `/series-data-dd/` endpoint. Default `FALSE` (hourly).

- valid_only:

  Logical. If `TRUE`, retains only records with
  `post_validity_code >= 0` (valid or reconstructed). Default `FALSE`:
  all records are returned and the user is responsible for filtering.

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

- verbose:

  Logical. If `TRUE`, emits a progress message for each series
  downloaded. Default `FALSE`.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per observation, with the same columns as
[`opas_get_data`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
(including `series_id`, `station_id`, `station_name`, `parameter_name`,
`parameter_unit`, `datetime`, `value_raw`, and validity codes). Returns
an empty tibble with a warning if no data could be retrieved.

## Details

Internally, one call to
[`opas_get_data`](https://jobonaf.github.io/ropas/reference/opas_get_data.md)
is made per series in the catalogue. Errors on individual series are
caught and reported as warnings; partial results are returned.

## Note

For large regions with many series, consider parallelising the download
using [`parallel::mclapply()`](https://rdrr.io/r/parallel/mclapply.html)
or `future.apply::future_lapply()` with an explicit `auth` object from
[`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).

## Examples

``` r
if (FALSE) { # \dontrun{
# All hourly data for Friuli-Venezia Giulia, 2024
data <- opas_get_year(2024, region = "06")

# Daily aggregates for a single station
data <- opas_get_year(2024, station = 1167, daily = TRUE)

# Only valid and reconstructed records
data <- opas_get_year(2024, region = "06", valid_only = TRUE)

# Parallel download with explicit auth
auth <- opas_auth("user@arpa.fvg.it", "my_password")
series <- opas_series(region = "06", auth = auth)
results <- parallel::mclapply(
  series$series_id,
  function(sid) opas_get_data(
    sid,
    start = "2024-01-01T00:00:00",
    end   = "2024-12-31T23:59:59",
    auth  = auth
  ),
  mc.cores = 4L
)
data <- dplyr::bind_rows(Filter(Negate(is.null), results))
} # }
```
