# Contract tests for opas_get_year() and opas_annual_stats()

# --- Shared mock builders ---------------------------------------------------

make_series_catalogue <- function(n = 3L) {
  all_parameter_id   <- c(34L, 7L, 29L)
  all_parameter_name <- c("O3", "PM10", "SO2")
  all_parameter_unit <- c("ppb", "µg/m³", "ppb")
  all_conv_curr      <- c(2, 1, 2.66)
  
  tibble::tibble(
    series_id           = seq_len(n) * 100L,
    station_id          = rep(1167L, n),
    station_name        = rep("Udine", n),
    parameter_id        = all_parameter_id[seq_len(n)],
    parameter_name      = all_parameter_name[seq_len(n)],
    parameter_unit      = all_parameter_unit[seq_len(n)],
    parameter_conv_curr = all_conv_curr[seq_len(n)],
    parameter_conv_unit = rep("µg/m³", n),
    series_active       = rep(TRUE, n)
  )
}

make_mock_measurements <- function(series_id, n_rows = 24L) {
  tibble::tibble(
    series_id           = series_id,
    station_id          = 1167L,
    station_name        = "Udine",
    parameter_name      = "O3",
    parameter_unit      = "ppb",
    datetime            = seq(
      as.POSIXct("2024-01-01 00:00:00", tz = "Etc/GMT-1"),
      by = "hour",
      length.out = n_rows
    ),
    value_raw           = runif(n_rows, 10, 60),
    post_validity_code  = rep(0L, n_rows)
  )
}

make_mock_stats <- function(series_id) {
  tibble::tibble(
    series_id        = series_id,
    station_id       = 1167L,
    stat_poll_type   = "Y",
    result_value     = 42,
    result_from      = as.Date("2024-01-01"),
    result_to        = as.Date("2024-12-31")
  )
}

make_mock_stations <- function() {
  tibble::tibble(
    station_id          = 1167L,
    station_name        = "Udine",
    lat_wgs84           = 46.07,
    lon_wgs84           = 13.24,
    altitude            = 94L,
    area_classification = "urban",
    typology_desc       = "background",
    municipality_name   = "Udine",
    province_name       = "UD"
  )
}


# --- opas_get_year() --------------------------------------------------------

test_that("opas_get_year returns tibble with measurements", {
  cat <- make_series_catalogue(n = 2L)
  
  testthat::local_mocked_bindings(
    opas_series = function(...) cat,
    opas_get_data = function(series_id, ...) make_mock_measurements(series_id),
    .package = "ropas"
  )
  
  out <- opas_get_year(2024, station = 1167)
  
  expect_s3_class(out, "tbl_df")
  expect_gt(nrow(out), 0L)
  expect_true("series_id" %in% names(out))
  expect_true("value_raw" %in% names(out))
  expect_true("datetime" %in% names(out))
})


test_that("opas_get_year returns empty tibble when catalogue is empty", {
  testthat::local_mocked_bindings(
    opas_series = function(...) tibble::tibble(),
    .package = "ropas"
  )
  
  expect_warning(
    out <- opas_get_year(2024, station = 1167),
    "No series found"
  )
  expect_equal(nrow(out), 0L)
})


test_that("opas_get_year skips failed series and continues", {
  cat <- make_series_catalogue(n = 2L)
  call_count <- 0L
  
  testthat::local_mocked_bindings(
    opas_series  = function(...) cat,
    opas_get_data = function(series_id, ...) {
      call_count <<- call_count + 1L
      if (series_id == cat$series_id[[1]]) {
        rlang::abort("Simulated error")
      }
      make_mock_measurements(series_id)
    },
    .package = "ropas"
  )
  
  expect_warning(
    out <- opas_get_year(2024, station = 1167),
    "failed"
  )
  expect_gt(nrow(out), 0L)
  expect_equal(call_count, 2L)
})


test_that("opas_get_year filters by valid_only", {
  cat <- make_series_catalogue(n = 1L)
  
  testthat::local_mocked_bindings(
    opas_series   = function(...) cat,
    opas_get_data = function(series_id, ...) {
      d <- make_mock_measurements(series_id, n_rows = 4L)
      d$post_validity_code <- c(0L, -4L, 0L, 1L)
      d
    },
    .package = "ropas"
  )
  
  out_all    <- opas_get_year(2024, station = 1167)
  out_valid  <- opas_get_year(2024, station = 1167, valid_only = TRUE)
  
  expect_equal(nrow(out_all), 4L)
  expect_equal(nrow(out_valid), 3L)
  expect_true(all(out_valid$post_validity_code >= 0L))
})


test_that("opas_get_year aborts when both region and station supplied", {
  expect_error(
    opas_get_year(2024, region = "06", station = 1167),
    "only one"
  )
})


test_that("opas_get_year aborts when neither region nor station supplied", {
  expect_error(
    opas_get_year(2024),
    "must be supplied"
  )
})


test_that("opas_get_year aborts for current year", {
  current_year <- as.integer(format(Sys.Date(), "%Y"))
  expect_error(
    opas_get_year(current_year, station = 1167),
    "completed years"
  )
})


# --- opas_annual_stats() ----------------------------------------------------

test_that("opas_annual_stats returns geocoded tibble", {
  cat <- make_series_catalogue(n = 2L)
  
  testthat::local_mocked_bindings(
    opas_series          = function(...) cat,
    opas_stations        = function(...) make_mock_stations(),
    opas_get_series_stats = function(series_id, ...) make_mock_stats(series_id),
    .package = "ropas"
  )
  
  out <- opas_annual_stats(2024, region = "06")
  
  expect_s3_class(out, "tbl_df")
  expect_gt(nrow(out), 0L)
  expect_true("lat_wgs84" %in% names(out))
  expect_true("lon_wgs84" %in% names(out))
  expect_true("parameter_name" %in% names(out))
})


test_that("opas_annual_stats filters by parameter_id", {
  cat <- make_series_catalogue(n = 3L)
  called_series <- integer(0L)
  
  testthat::local_mocked_bindings(
    opas_series           = function(...) cat,
    opas_stations         = function(...) make_mock_stations(),
    opas_get_series_stats = function(series_id, ...) {
      called_series <<- c(called_series, series_id)
      make_mock_stats(series_id)
    },
    .package = "ropas"
  )
  
  opas_annual_stats(2024, region = "06", parameter_id = 34L)
  
  # Only series with parameter_id == 34 (first one in catalogue)
  expect_equal(called_series, cat$series_id[cat$parameter_id == 34L])
})


test_that("opas_annual_stats skips failed series and continues", {
  cat <- make_series_catalogue(n = 2L)
  
  testthat::local_mocked_bindings(
    opas_series           = function(...) cat,
    opas_stations         = function(...) make_mock_stations(),
    opas_get_series_stats = function(series_id, ...) {
      if (series_id == cat$series_id[[1]]) rlang::abort("Simulated error")
      make_mock_stats(series_id)
    },
    .package = "ropas"
  )
  
  expect_warning(
    out <- opas_annual_stats(2024, region = "06"),
    "failed"
  )
  expect_gt(nrow(out), 0L)
})


test_that("opas_annual_stats returns empty tibble when catalogue is empty", {
  testthat::local_mocked_bindings(
    opas_series = function(...) tibble::tibble(),
    .package    = "ropas"
  )
  
  expect_warning(
    out <- opas_annual_stats(2024, region = "06"),
    "No series found"
  )
  expect_equal(nrow(out), 0L)
})


test_that("opas_annual_stats returns empty tibble when parameter_id not found", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_series_catalogue(n = 2L),
    .package    = "ropas"
  )
  
  expect_warning(
    out <- opas_annual_stats(2024, region = "06", parameter_id = 999L),
    "No series found for parameter_id"
  )
  expect_equal(nrow(out), 0L)
})


test_that("opas_annual_stats aborts when both region and station supplied", {
  expect_error(
    opas_annual_stats(2024, region = "06", station = 1167),
    "only one"
  )
})


test_that("opas_annual_stats aborts when neither region nor station supplied", {
  expect_error(
    opas_annual_stats(2024),
    "must be supplied"
  )
})


test_that("opas_annual_stats aborts for invalid parameter_id", {
  expect_error(
    opas_annual_stats(2024, region = "06", parameter_id = "abc"),
    "`parameter_id` must be numeric"
  )
})