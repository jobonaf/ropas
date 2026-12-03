#' Check that exactly one of region or station is supplied
#'
#' Internal helper shared by high-level functions. Aborts with an
#' informative message if both or neither argument is provided.
#'
#' @param region Value of the \code{region} argument (may be \code{NULL}).
#' @param station Value of the \code{station} argument (may be \code{NULL}).
#'
#' @return Invisibly \code{NULL}.
#'
#' @noRd
.opas_check_region_station <- function(region, station) {
  if (!is.null(region) && !is.null(station)) {
    rlang::abort("Provide only one of `region` or `station`, not both.")
  }
  if (is.null(region) && is.null(station)) {
    rlang::abort("One of `region` or `station` must be supplied.")
  }
  invisible(NULL)
}


#' Download a full year of OPAS measurements
#'
#' Retrieves all hourly or daily measurements for a full calendar year,
#' for all series in a region or at a single station. The result is a
#' single tibble ready for joining with model output.
#'
#' Internally, one call to \code{\link{opas_get_data}} is made per series
#' in the catalogue. Errors on individual series are caught and reported as
#' warnings; partial results are returned.
#'
#' @note For large regions with many series, consider parallelising the
#'   download using \code{parallel::mclapply()} or
#'   \code{future.apply::future_lapply()} with an explicit \code{auth}
#'   object from \code{\link{opas_auth}}.
#'
#' @param year Integer. Four-digit completed calendar year, e.g.
#'   \code{2024}.
#' @param region Character or integer. ISTAT region code. Passed to
#'   \code{\link{opas_series}}. Provide either \code{region} or
#'   \code{station}, not both.
#' @param station Integer. Station ID. Passed to \code{\link{opas_series}}.
#'   Provide either \code{region} or \code{station}, not both.
#' @param daily Logical. If \code{TRUE}, retrieves daily aggregates via
#'   the \code{/series-data-dd/} endpoint. Default \code{FALSE} (hourly).
#' @param valid_only Logical. If \code{TRUE}, retains only records with
#'   \code{post_validity_code >= 0} (valid or reconstructed). Default
#'   \code{FALSE}: all records are returned and the user is responsible
#'   for filtering.
#' @param auth Optional object returned by \code{\link{opas_auth}}.
#'   If supplied, it is used instead of the package-global authentication
#'   state. Useful for process-based parallel workflows.
#' @param verbose Logical. If \code{TRUE}, emits a progress message for
#'   each series downloaded. Default \code{FALSE}.
#'
#' @return A \code{\link[tibble]{tibble}} with one row per observation,
#'   with the same columns as \code{\link{opas_get_data}} (including
#'   \code{series_id}, \code{station_id}, \code{station_name},
#'   \code{parameter_name}, \code{parameter_unit}, \code{datetime},
#'   \code{value_raw}, and validity codes). Returns an empty tibble with
#'   a warning if no data could be retrieved.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # All hourly data for Friuli-Venezia Giulia, 2024
#' data <- opas_get_year(2024, region = "06")
#'
#' # Daily aggregates for a single station
#' data <- opas_get_year(2024, station = 1167, daily = TRUE)
#'
#' # Only valid and reconstructed records
#' data <- opas_get_year(2024, region = "06", valid_only = TRUE)
#'
#' # Parallel download with explicit auth
#' auth <- opas_auth("user@arpa.fvg.it", "my_password")
#' series <- opas_series(region = "06", auth = auth)
#' results <- parallel::mclapply(
#'   series$series_id,
#'   function(sid) opas_get_data(
#'     sid,
#'     start = "2024-01-01T00:00:00",
#'     end   = "2024-12-31T23:59:59",
#'     auth  = auth
#'   ),
#'   mc.cores = 4L
#' )
#' data <- dplyr::bind_rows(Filter(Negate(is.null), results))
#' }
opas_get_year <- function(year,
                          region     = NULL,
                          station    = NULL,
                          daily      = FALSE,
                          valid_only = FALSE,
                          auth       = NULL,
                          verbose    = FALSE) {
  
  # --- Input validation -----------------------------------------------------
  
  year <- .opas_validate_stats_year(year)
  .opas_check_region_station(region, station)
  
  start <- sprintf("%d-01-01T00:00:00", year)
  end   <- sprintf("%d-12-31T23:59:59", year)
  
  # --- Series catalogue -----------------------------------------------------
  
  series_catalogue <- opas_series(
    region  = region,
    station = station,
    auth    = auth
  )
  
  if (is.null(series_catalogue) || nrow(series_catalogue) == 0L) {
    rlang::warn("No series found for this query. Returning empty tibble.")
    return(tibble::tibble())
  }
  
  # Keep only series with a valid series_id.
  series_catalogue <- series_catalogue[!is.na(series_catalogue$series_id), ]
  
  if (nrow(series_catalogue) == 0L) {
    rlang::warn("All series have missing series_id. Returning empty tibble.")
    return(tibble::tibble())
  }
  
  n <- nrow(series_catalogue)
  rlang::inform(sprintf(
    "Downloading %d series for year %d (%s).",
    n,
    year,
    if (daily) "daily" else "hourly"
  ))
  
  # --- Download loop --------------------------------------------------------
  
  results <- vector("list", n)
  
  for (i in seq_len(n)) {
    sid <- series_catalogue$series_id[[i]]
    
    if (verbose) {
      rlang::inform(sprintf(
        "  Series %d (%d/%d): %s at %s.",
        sid, i, n,
        series_catalogue$parameter_name[[i]] %||% "?",
        series_catalogue$station_name[[i]]   %||% "?"
      ))
    }
    
    results[[i]] <- tryCatch(
      opas_get_data(
        series_id = sid,
        start     = start,
        end       = end,
        daily     = daily,
        auth      = auth
      ),
      error = function(e) {
        rlang::warn(sprintf(
          "Series %d failed: %s. Skipping.",
          sid, conditionMessage(e)
        ))
        NULL
      }
    )
  }
  
  # --- Assemble -------------------------------------------------------------
  
  results <- Filter(Negate(is.null), results)
  
  # Also drop empty tibbles (series with no data in the period).
  results <- Filter(function(x) nrow(x) > 0L, results)
  
  if (length(results) == 0L) {
    rlang::warn("No data retrieved for any series. Returning empty tibble.")
    return(tibble::tibble())
  }
  
  out <- dplyr::bind_rows(results)
  
  # --- Validity filter ------------------------------------------------------
  
  if (valid_only) {
    if (!"post_validity_code" %in% names(out)) {
      rlang::warn(
        "`valid_only = TRUE` requested but `post_validity_code` is absent.",
        " Returning unfiltered data."
      )
    } else {
      out <- out[
        !is.na(out$post_validity_code) & out$post_validity_code >= 0L,
      ]
    }
  }
  
  out
}


#' Retrieve geocoded annual statistics for a region or station
#'
#' Fetches pre-computed annual statistics for all series in a region or at
#' a single station, and enriches them with station coordinates and
#' parameter metadata. The result is ready for spatial analysis and
#' indicator kriging.
#'
#' Internally, one call to \code{\link{opas_get_series_stats}} is made per
#' series. Errors on individual series are caught and reported as warnings;
#' partial results are returned.
#'
#' @note Station coordinates are taken from \code{\link{opas_stations}} or
#'   \code{\link{opas_station}} and represent the current recorded position,
#'   not necessarily the position valid during \code{year}. For stations
#'   with historical relocations, use \code{\link{opas_campaigns}} to
#'   verify the effective position for the period of interest.
#'
#' @param year Integer. Four-digit completed calendar year, e.g.
#'   \code{2024}.
#' @param region Character or integer. ISTAT region code. Provide either
#'   \code{region} or \code{station}, not both.
#' @param station Integer. Station ID. Provide either \code{region} or
#'   \code{station}, not both.
#' @param parameter_id Integer. Optional. If supplied, only series for this
#'   parameter are retrieved, reducing the number of API calls. The filter
#'   is applied client-side on the series catalogue.
#' @param auth Optional object returned by \code{\link{opas_auth}}.
#'   If supplied, it is used instead of the package-global authentication
#'   state. Useful for process-based parallel workflows.
#' @param verbose Logical. If \code{TRUE}, emits a progress message for
#'   each series processed. Default \code{FALSE}.
#'
#' @return A \code{\link[tibble]{tibble}} with one row per statistic, with
#'   columns from \code{\link{opas_get_series_stats}} joined with station
#'   position metadata and parameter metadata:
#'   \describe{
#'     \item{series_id, station_id}{Join keys.}
#'     \item{stat_poll_type, result_value, result_exceedance}{
#'       Core statistics from \code{\link{opas_get_series_stats}}.}
#'     \item{lat_wgs84, lon_wgs84, altitude}{Station coordinates.}
#'     \item{area_classification, typology_desc}{Station type fields,
#'       useful for filtering background / traffic / industrial stations.}
#'     \item{municipality_name, province_name}{Administrative location.}
#'     \item{parameter_name, parameter_unit, parameter_conv_curr,
#'       parameter_conv_unit}{Parameter metadata from the series catalogue.}
#'   }
#'   Returns an empty tibble with a warning if no statistics could be
#'   retrieved.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Annual statistics for Friuli-Venezia Giulia, 2024
#' stats <- opas_annual_stats(2024, region = "06")
#'
#' # Only O3 (parameter_id = 34)
#' stats_o3 <- opas_annual_stats(2024, region = "06", parameter_id = 34)
#'
#' # Convert to sf for kriging
#' library(sf)
#' stats_sf <- sf::st_as_sf(
#'   stats_o3[!is.na(stats_o3$lon_wgs84), ],
#'   coords = c("lon_wgs84", "lat_wgs84"),
#'   crs    = 4326
#' )
#' }
opas_annual_stats <- function(year,
                              region       = NULL,
                              station      = NULL,
                              parameter_id = NULL,
                              auth         = NULL,
                              verbose      = FALSE) {
  
  # --- Input validation -----------------------------------------------------
  
  year <- .opas_validate_stats_year(year)
  .opas_check_region_station(region, station)
  
  if (!is.null(parameter_id)) {
    parameter_id <- suppressWarnings(as.integer(parameter_id))
    if (is.na(parameter_id)) {
      rlang::abort("`parameter_id` must be numeric.")
    }
  }
  
  # --- Series catalogue -----------------------------------------------------
  
  series_catalogue <- opas_series(
    region  = region,
    station = station,
    auth    = auth
  )
  
  if (is.null(series_catalogue) || nrow(series_catalogue) == 0L) {
    rlang::warn("No series found for this query. Returning empty tibble.")
    return(tibble::tibble())
  }
  
  series_catalogue <- series_catalogue[!is.na(series_catalogue$series_id), ]
  
  if (!is.null(parameter_id)) {
    series_catalogue <- series_catalogue[
      !is.na(series_catalogue$parameter_id) &
        series_catalogue$parameter_id == parameter_id,
    ]
    
    if (nrow(series_catalogue) == 0L) {
      rlang::warn(sprintf(
        "No series found for parameter_id = %d. Returning empty tibble.",
        parameter_id
      ))
      return(tibble::tibble())
    }
  }
  
  # Deduplicate by series_id: a series may appear more than once in the
  # catalogue (e.g. multiple conversion intervals). For statistics retrieval
  # only series_id matters.
  series_ids <- unique(series_catalogue$series_id)
  n <- length(series_ids)
  
  rlang::inform(sprintf(
    "Retrieving annual statistics for %d series (year %d).",
    n, year
  ))
  
  # --- Station metadata -----------------------------------------------------
  
  if (!is.null(region)) {
    stations_meta <- opas_stations(region = region, auth = auth)
  } else {
    det <- opas_station(station_id = station, auth = auth)
    stations_meta <- det$station
  }
  
  station_cols <- c(
    "station_id", "lat_wgs84", "lon_wgs84", "altitude",
    "area_classification", "typology_desc",
    "municipality_name", "province_name"
  )
  stations_meta <- stations_meta[
    , intersect(station_cols, names(stations_meta)),
    drop = FALSE
  ]
  
  # --- Statistics loop ------------------------------------------------------
  
  results <- vector("list", n)
  
  for (i in seq_along(series_ids)) {
    sid <- series_ids[[i]]
    
    if (verbose) {
      rlang::inform(sprintf(
        "  Series %d (%d/%d).",
        sid, i, n
      ))
    }
    
    results[[i]] <- tryCatch(
      opas_get_series_stats(
        series_id = sid,
        year      = year,
        auth      = auth
      ),
      error = function(e) {
        rlang::warn(sprintf(
          "Series %d failed: %s. Skipping.",
          sid, conditionMessage(e)
        ))
        NULL
      }
    )
  }
  
  # --- Assemble -------------------------------------------------------------
  
  results <- Filter(Negate(is.null), results)
  results <- Filter(function(x) nrow(x) > 0L, results)
  
  if (length(results) == 0L) {
    rlang::warn(
      "No statistics retrieved for any series. Returning empty tibble."
    )
    return(tibble::tibble())
  }
  
  out <- dplyr::bind_rows(results)
  
  # --- Join station metadata ------------------------------------------------
  
  if ("station_id" %in% names(out) && nrow(stations_meta) > 0L) {
    out <- dplyr::left_join(out, stations_meta, by = "station_id")
  } else {
    rlang::warn(
      "`station_id` not found in statistics output; ",
      "station coordinates not joined."
    )
  }
  
  # --- Join parameter metadata ----------------------------------------------
  
  param_cols <- intersect(
    c("series_id", "parameter_name", "parameter_unit",
      "parameter_conv_curr", "parameter_conv_unit"),
    names(series_catalogue)
  )
  
  if (length(param_cols) > 1L) {
    param_meta <- series_catalogue[
      !duplicated(series_catalogue$series_id),
      param_cols,
      drop = FALSE
    ]
    out <- dplyr::left_join(out, param_meta, by = "series_id")
  }
  
  out
}