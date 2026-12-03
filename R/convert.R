#' Collect conversion factor lookup from series catalogue
#'
#' Internal helper shared by \code{\link{opas_convert}} and
#' \code{\link{opas_convert_historical}}. For each distinct
#' \code{station_id} in \code{data}, retrieves the series catalogue once
#' and builds a lookup table of conversion metadata keyed by
#' \code{series_id}.
#'
#' @param data Tibble returned by \code{\link{opas_get_data}} or a sync
#'   function. Must contain \code{series_id} and \code{station_id}.
#' @param auth Optional auth object from \code{\link{opas_auth}}.
#'
#' @return A tibble with one row per unique \code{series_id} found in
#'   \code{data}, and columns \code{series_id},
#'   \code{parameter_conv_curr}, \code{parameter_conv_unit},
#'   \code{parameter_conv_history}.
#'
#' @noRd
.opas_fetch_conversion_lookup <- function(data, auth) {
  
  station_ids <- unique(data$station_id)
  station_ids <- station_ids[!is.na(station_ids)]
  
  catalogues <- lapply(station_ids, function(sid) {
    opas_series(station = sid, auth = auth)
  })
  
  catalogue <- dplyr::bind_rows(catalogues)
  
  # Deduplicate: after the conversion_history fix, series may still appear
  # more than once if a station returns overlapping entries. Keep one row
  # per series_id — conversion metadata is identical across duplicates.
  catalogue <- catalogue[!duplicated(catalogue$series_id), ]
  
  catalogue[, c(
    "series_id",
    "parameter_conv_curr",
    "parameter_conv_unit",
    "parameter_conv_history"
  )]
}


#' Apply historical conversion factors to a vector of raw values
#'
#' Internal helper used by \code{\link{opas_convert_historical}}.
#' Matches each datetime to the correct conversion interval and multiplies
#' \code{value_raw} by the corresponding factor.
#'
#' @param value_raw Numeric vector of raw measurements.
#' @param datetime POSIXct vector of measurement timestamps.
#' @param history Tibble with columns \code{index}, \code{value},
#'   \code{date_from}, \code{date_to} (as returned by
#'   \code{parameter_conv_history[[i]]} after \code{opas_series()}).
#'
#' @return Numeric vector of converted values, same length as
#'   \code{value_raw}. \code{NA_real_} where no interval matches.
#'
#' @noRd
.opas_apply_historical_factors <- function(value_raw, datetime, history) {
  
  # Normalise interval bounds: "-infinity" / "infinity" become sentinels.
  date_from <- ifelse(
    history$date_from == "-infinity",
    "1900-01-01",
    substr(history$date_from, 1L, 10L)
  )
  date_to <- ifelse(
    history$date_to == "infinity",
    "2999-12-31",
    substr(history$date_to, 1L, 10L)
  )
  date_from <- as.Date(date_from)
  date_to   <- as.Date(date_to)
  
  # Use OPAS operational timezone to extract dates from timestamps.
  date_vec <- as.Date(datetime, tz = "Etc/GMT-1")
  
  # For each observation date, find the matching interval (O(n x m),
  # acceptable because history typically has < 10 rows).
  no_match   <- integer(0L)
  multi_match <- integer(0L)
  
  factors <- vapply(seq_along(date_vec), function(i) {
    d   <- date_vec[[i]]
    idx <- which(d >= date_from & d <= date_to)
    if (length(idx) == 0L) {
      no_match <<- c(no_match, i)
      return(NA_real_)
    }
    if (length(idx) > 1L) {
      multi_match <<- c(multi_match, i)
    }
    history$value[[idx[[1L]]]]
  }, numeric(1L))
  
  if (length(no_match) > 0L) {
    rlang::warn(sprintf(
      "%d observation(s) matched no conversion interval and were set to NA.",
      length(no_match)
    ))
  }
  if (length(multi_match) > 0L) {
    rlang::warn(sprintf(
      paste0(
        "%d observation(s) matched multiple conversion intervals; ",
        "the first interval was used."
      ),
      length(multi_match)
    ))
  }
  
  value_raw * factors
}


#' Convert raw OPAS measurements to reporting units
#'
#' Applies the current conversion factor to the \code{value_raw} column of
#' a tibble returned by \code{\link{opas_get_data}} or a sync function.
#'
#' Conversion factors and reporting units are retrieved automatically from
#' the OPAS series catalogue using the \code{station_id} values present in
#' \code{data}. One catalogue call is made per distinct station; series from
#' the same station share a single call.
#'
#' \strong{Important:} this function uses the current conversion factor
#' (\code{parameter_conv_curr}), which is the factor in use at the time of
#' the API call. It is safe when the requested period does not span a
#' conversion factor change. For long historical series, use
#' \code{\link{opas_convert_historical}} instead.
#'
#' @param data Tibble returned by \code{\link{opas_get_data}} or a sync
#'   function (\code{\link{opas_sync_series}}, etc.). Must contain columns
#'   \code{value_raw}, \code{series_id}, and \code{station_id}.
#' @param auth Optional object returned by \code{\link{opas_auth}}.
#'   If supplied, it is used instead of the package-global authentication
#'   state. Useful for process-based parallel workflows.
#' @param keep_raw Logical. If \code{TRUE} (default), \code{value_raw} is
#'   kept alongside \code{value}. If \code{FALSE}, \code{value_raw} is
#'   removed.
#' @param verbose Logical. If \code{TRUE}, emits a message for each
#'   station catalogue retrieved.
#'
#' @return The input tibble with two additional columns:
#'   \describe{
#'     \item{value}{\code{value_raw} multiplied by the current conversion
#'       factor. Placed immediately after \code{value_raw} when
#'       \code{keep_raw = TRUE}.}
#'     \item{parameter_unit_conv}{Reporting unit after conversion,
#'       e.g. \code{"µg/m³"}. Added when available from the catalogue.}
#'   }
#'   If \code{keep_raw = FALSE}, \code{value_raw} is removed and
#'   \code{value} takes its position.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' data <- opas_get_data(12900, last_hours = 48)
#' data_conv <- opas_convert(data)
#'
#' # Explicit auth for parallel workflows
#' auth <- opas_auth("user@arpa.fvg.it", "my_password")
#' data_conv <- opas_convert(data, auth = auth)
#'
#' # Drop raw values
#' data_conv <- opas_convert(data, keep_raw = FALSE)
#' }
opas_convert <- function(data,
                         auth     = NULL,
                         keep_raw = TRUE,
                         verbose  = FALSE) {
  
  # --- Input validation -----------------------------------------------------
  
  if (!is.data.frame(data)) {
    rlang::abort("`data` must be a data frame or tibble.")
  }
  
  missing_cols <- setdiff(c("value_raw", "series_id", "station_id"),
                          names(data))
  if (length(missing_cols) > 0L) {
    rlang::abort(sprintf(
      "`data` is missing required column(s): %s.",
      paste(missing_cols, collapse = ", ")
    ))
  }
  
  # --- Fetch conversion lookup ----------------------------------------------
  
  station_ids <- unique(data$station_id[!is.na(data$station_id)])
  
  if (verbose) {
    rlang::inform(sprintf(
      "Fetching conversion factors: %d station catalogue(s) to retrieve.",
      length(station_ids)
    ))
  }
  
  lookup <- .opas_fetch_conversion_lookup(data, auth = auth)
  
  # --- Validate lookup ------------------------------------------------------
  
  series_in_data   <- unique(data$series_id[!is.na(data$series_id)])
  series_in_lookup <- lookup$series_id
  
  missing_series <- setdiff(series_in_data, series_in_lookup)
  if (length(missing_series) > 0L) {
    rlang::abort(sprintf(
      paste0(
        "Conversion factor not found for series_id: %s. ",
        "Cannot perform partial conversion. ",
        "Check that all series are available in the OPAS catalogue."
      ),
      paste(missing_series, collapse = ", ")
    ))
  }
  
  bad_factors <- lookup[
    is.na(lookup$parameter_conv_curr) |
      !is.finite(lookup$parameter_conv_curr) |
      lookup$parameter_conv_curr == 0,
  ]
  if (nrow(bad_factors) > 0L) {
    rlang::abort(sprintf(
      paste0(
        "Invalid conversion factor (NA, non-finite, or zero) for ",
        "series_id: %s."
      ),
      paste(bad_factors$series_id, collapse = ", ")
    ))
  }
  
  # --- Apply conversion -----------------------------------------------------
  
  data <- dplyr::left_join(
    data,
    lookup[, c("series_id", "parameter_conv_curr", "parameter_conv_unit")],
    by = "series_id"
  )
  
  data$value <- data$value_raw * data$parameter_conv_curr
  
  # Add reporting unit column if available.
  if ("parameter_conv_unit" %in% names(data)) {
    data$parameter_unit_conv <- data$parameter_conv_unit
    data$parameter_conv_unit <- NULL
  }
  
  # Remove the intermediate factor column (already used; not needed in output).
  data$parameter_conv_curr <- NULL
  
  # --- Column order ---------------------------------------------------------
  
  if (keep_raw) {
    data <- dplyr::relocate(data, "value", .after = "value_raw")
  } else {
    raw_pos  <- which(names(data) == "value_raw")
    data     <- dplyr::relocate(data, "value", .before = "value_raw")
    data$value_raw <- NULL
  }
  
  # --- Inform ---------------------------------------------------------------
  
  n_factors <- length(unique(
    lookup$parameter_conv_curr[lookup$series_id %in% series_in_data]
  ))
  unit_info <- if ("parameter_unit_conv" %in% names(data)) {
    unique(data$parameter_unit_conv[!is.na(data$parameter_unit_conv)])
  } else {
    character(0L)
  }
  
  rlang::inform(sprintf(
    "Conversion applied: %d distinct factor(s)%s.",
    n_factors,
    if (length(unit_info) > 0L) {
      sprintf(", reporting unit(s): %s", paste(unit_info, collapse = ", "))
    } else {
      ""
    }
  ))
  
  data
}


#' Convert raw OPAS measurements using historical conversion factors
#'
#' Applies the correct conversion factor for each observation timestamp,
#' using the full conversion history retrieved from the OPAS series
#' catalogue. Use this function when the requested period may span one or
#' more conversion factor changes.
#'
#' For short or recent periods where no factor change is expected, the
#' simpler \code{\link{opas_convert}} is sufficient.
#'
#' @param data Tibble returned by \code{\link{opas_get_data}} or a sync
#'   function. Must contain columns \code{value_raw}, \code{datetime}
#'   (POSIXct), \code{series_id}, and \code{station_id}.
#' @param auth Optional object returned by \code{\link{opas_auth}}.
#'   If supplied, it is used instead of the package-global authentication
#'   state. Useful for process-based parallel workflows.
#' @param keep_raw Logical. If \code{TRUE} (default), \code{value_raw} is
#'   kept alongside \code{value}. If \code{FALSE}, \code{value_raw} is
#'   removed.
#' @param verbose Logical. If \code{TRUE}, emits a message for each
#'   station catalogue retrieved and each series processed.
#'
#' @return The input tibble with two additional columns:
#'   \describe{
#'     \item{value}{\code{value_raw} multiplied by the historically
#'       correct conversion factor for each observation. \code{NA} where
#'       no interval matched the observation date.}
#'     \item{parameter_unit_conv}{Reporting unit after conversion,
#'       added when available from the catalogue.}
#'   }
#'   A warning is emitted if any observations fall outside all known
#'   conversion intervals, or if intervals overlap.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' data <- opas_get_data(
#'   12900,
#'   start = "2023-01-01T00:00:00",
#'   end   = "2025-12-31T23:59:59"
#' )
#' data_conv <- opas_convert_historical(data)
#'
#' # Check how many distinct factors were applied
#' unique(data_conv$value / data_conv$value_raw)
#' }
opas_convert_historical <- function(data,
                                    auth     = NULL,
                                    keep_raw = TRUE,
                                    verbose  = FALSE) {
  
  # --- Input validation -----------------------------------------------------
  
  if (!is.data.frame(data)) {
    rlang::abort("`data` must be a data frame or tibble.")
  }
  
  missing_cols <- setdiff(
    c("value_raw", "datetime", "series_id", "station_id"),
    names(data)
  )
  if (length(missing_cols) > 0L) {
    rlang::abort(sprintf(
      "`data` is missing required column(s): %s.",
      paste(missing_cols, collapse = ", ")
    ))
  }
  
  if (!inherits(data$datetime, c("POSIXct", "POSIXt"))) {
    rlang::abort("`data$datetime` must be of class POSIXct.")
  }
  
  # --- Fetch conversion lookup (includes history) ---------------------------
  
  station_ids <- unique(data$station_id[!is.na(data$station_id)])
  
  if (verbose) {
    rlang::inform(sprintf(
      "Fetching conversion history: %d station catalogue(s) to retrieve.",
      length(station_ids)
    ))
  }
  
  lookup <- .opas_fetch_conversion_lookup(data, auth = auth)
  
  # --- Validate lookup ------------------------------------------------------
  
  series_in_data   <- unique(data$series_id[!is.na(data$series_id)])
  missing_series   <- setdiff(series_in_data, lookup$series_id)
  
  if (length(missing_series) > 0L) {
    rlang::abort(sprintf(
      paste0(
        "Conversion history not found for series_id: %s. ",
        "Cannot perform partial conversion."
      ),
      paste(missing_series, collapse = ", ")
    ))
  }
  
  no_history <- lookup$series_id[
    vapply(lookup$parameter_conv_history, is.null, logical(1L))
  ]
  if (length(no_history) > 0L) {
    rlang::abort(sprintf(
      "No conversion history available for series_id: %s.",
      paste(no_history, collapse = ", ")
    ))
  }
  
  # --- Apply historical factors per series ----------------------------------
  
  data$value <- NA_real_
  
  for (sid in series_in_data) {
    if (verbose) {
      rlang::inform(sprintf("Applying historical factors for series %s.", sid))
    }
    
    rows    <- !is.na(data$series_id) & data$series_id == sid
    history <- lookup$parameter_conv_history[lookup$series_id == sid][[1L]]
    
    data$value[rows] <- .opas_apply_historical_factors(
      value_raw = data$value_raw[rows],
      datetime  = data$datetime[rows],
      history   = history
    )
  }
  
  # --- Add reporting unit ---------------------------------------------------
  
  # Use the unit from the current factor as the reporting unit label;
  # historical changes affect the factor value, not the target unit.
  if ("parameter_conv_unit" %in% names(lookup)) {
    unit_lookup <- lookup[, c("series_id", "parameter_conv_unit")]
    data <- dplyr::left_join(data, unit_lookup, by = "series_id")
    data$parameter_unit_conv <- data$parameter_conv_unit
    data$parameter_conv_unit <- NULL
  }
  
  # --- Inform ---------------------------------------------------------------
  # Compute before optionally removing value_raw.
  
  n_applied <- length(unique(round(
    data$value[!is.na(data$value) & !is.na(data$value_raw) & data$value_raw != 0] /
      data$value_raw[!is.na(data$value) & !is.na(data$value_raw) & data$value_raw != 0],
    digits = 10
  )))
  
  rlang::inform(sprintf(
    "Historical conversion applied across %d series: %d distinct factor(s) used.",
    length(series_in_data),
    n_applied
  ))
  
  # --- Column order ---------------------------------------------------------
  
  if (keep_raw) {
    data <- dplyr::relocate(data, "value", .after = "value_raw")
  } else {
    data <- dplyr::relocate(data, "value", .before = "value_raw")
    data$value_raw <- NULL
  }
  
  data
}