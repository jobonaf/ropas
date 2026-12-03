# List OPAS monitoring sites

Retrieves the table of OPAS monitoring sites.

## Usage

``` r
opas_sites(auth = NULL)
```

## Arguments

- auth:

  Optional object returned by
  [`opas_auth`](https://jobonaf.github.io/ropas/reference/opas_auth.md).
  If supplied, it is used instead of the package-global authentication
  state. Useful for process-based parallel workflows.

## Value

A [`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with
one row per site. Key columns:

- site_id:

  Unique site identifier.

- site_name:

  Site name.

- wgs84_lat, wgs84_lon:

  Geographic coordinates.

- altitude:

  Site altitude.

- municipality_name, province_name, region_name:

  Administrative location fields.

- network_names:

  List-column with network names associated with the site.

## Details

Sites represent physical locations where stations may be allocated,
including geographic coordinates and associated network names.

## Examples

``` r
if (FALSE) { # \dontrun{
sites <- opas_sites()

auth <- opas_auth("user@arpa.fvg.it", "my_password")
sites <- opas_sites(auth = auth)
} # }
```
