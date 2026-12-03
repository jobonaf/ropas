# Retrieve geocoded annual statistics for a region or station

Fetches pre-computed annual statistics for all series in a region or at
a single station, and enriches them with station coordinates and
parameter metadata. The result is ready for spatial analysis and
indicator kriging.

## Usage

``` r
opas_annual_stats(
  year,
  region = NULL,
  station = NULL,
  parameter_id = NULL,
  auth = NULL,
  verbose = FALSE
)
```

## Arguments

- year:

  Integer. Four-digit completed calendar year, e.g. `2024`.

- region:

  Character or integer. ISTAT region code. Provide either `region` or
  `station`, not both.

- station:

  Integer. Station ID. Provide either `region` or `station`, not both.

- parameter_id:

  Integer. Optional. If supplied, only series for this parameter are
  retrieved, reducing the number of API calls. The filter is applied
  client-side on the series catalogue.

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

- verbose:

  Logical. If `TRUE`, emits a progress message for each series
  processed. Default `FALSE`.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per statistic, with columns from
[`opas_get_series_stats`](https://jobonaf.github.io/ropas/reference/opas_get_series_stats.md)
joined with station position metadata and parameter metadata:

- series_id, station_id:

  Join keys.

- stat_poll_type, result_value, result_exceedance:

  Core statistics from
  [`opas_get_series_stats`](https://jobonaf.github.io/ropas/reference/opas_get_series_stats.md).

- lat_wgs84, lon_wgs84, altitude:

  Station coordinates.

- area_classification, typology_desc:

  Station type fields, useful for filtering background / traffic /
  industrial stations.

- municipality_name, province_name:

  Administrative location.

- parameter_name, parameter_unit, parameter_conv_curr,
  parameter_conv_unit:

  Parameter metadata from the series catalogue.

Returns an empty tibble with a warning if no statistics could be
retrieved.

## Details

Internally, one call to
[`opas_get_series_stats`](https://jobonaf.github.io/ropas/reference/opas_get_series_stats.md)
is made per series. Errors on individual series are caught and reported
as warnings; partial results are returned.

## Note

Station coordinates are taken from
[`opas_stations`](https://jobonaf.github.io/ropas/reference/opas_stations.md)
or
[`opas_station`](https://jobonaf.github.io/ropas/reference/opas_station.md)
and represent the current recorded position, not necessarily the
position valid during `year`. For stations with historical relocations,
use
[`opas_campaigns`](https://jobonaf.github.io/ropas/reference/opas_campaigns.md)
to verify the effective position for the period of interest.

## Examples

``` r
if (FALSE) { # \dontrun{
# Annual statistics for Friuli-Venezia Giulia, 2024
stats <- opas_annual_stats(2024, region = "06")

# Only O3 (parameter_id = 34)
stats_o3 <- opas_annual_stats(2024, region = "06", parameter_id = 34)

# Convert to sf for kriging
library(sf)
stats_sf <- sf::st_as_sf(
  stats_o3[!is.na(stats_o3$lon_wgs84), ],
  coords = c("lon_wgs84", "lat_wgs84"),
  crs    = 4326
)
} # }
```
