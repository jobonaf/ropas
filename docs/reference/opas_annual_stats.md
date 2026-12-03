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

  - parameter\_id:
    
    Integer. Optional. If supplied, only series for this parameter are
    retrieved, reducing the number of API calls. The filter is applied
    client-side on the series catalogue.

  - auth:
    
    Optional object returned by `opas_auth`. If supplied, it is used
    instead of the package-global authentication state. Useful for
    process-based parallel workflows.

  - verbose:
    
    Logical. If `TRUE`, emits a progress message for each series
    processed. Default `FALSE`.

## Value

A `tibble` with one row per statistic, with columns from
`opas_get_series_stats` joined with station position metadata and
parameter metadata:

  - series\_id, station\_id:
    
    Join keys.

  - stat\_poll\_type, result\_value, result\_exceedance:
    
    Core statistics from `opas_get_series_stats`.

  - lat\_wgs84, lon\_wgs84, altitude:
    
    Station coordinates.

  - area\_classification, typology\_desc:
    
    Station type fields, useful for filtering background / traffic /
    industrial stations.

  - municipality\_name, province\_name:
    
    Administrative location.

  - parameter\_name, parameter\_unit, parameter\_conv\_curr,
    parameter\_conv\_unit:
    
    Parameter metadata from the series catalogue.

Returns an empty tibble with a warning if no statistics could be
retrieved.

## Details

Internally, one call to `opas_get_series_stats` is made per series.
Errors on individual series are caught and reported as warnings; partial
results are returned.

## Note

Station coordinates are taken from `opas_stations` or `opas_station` and
represent the current recorded position, not necessarily the position
valid during `year`. For stations with historical relocations, use
`opas_campaigns` to verify the effective position for the period of
interest.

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
