# Contract tests for opas_convert() and opas_convert_historical()

# --- Shared mock data -------------------------------------------------------

make_mock_data <- function(series_id = 101L, station_id = 1L,
                            value_raw = c(10, 20, 30)) {
  tibble::tibble(
    series_id  = series_id,
    station_id = station_id,
    datetime   = as.POSIXct(
      c("2024-06-01 00:00:00", "2024-06-01 01:00:00", "2024-06-01 02:00:00"),
      tz = "Etc/GMT-1"
    ),
    value_raw  = value_raw
  )
}

make_mock_series <- function(series_id = 101L,
                              factor = 2,
                              unit = "µg/m³",
                              history = NULL) {
  if (is.null(history)) {
    history <- tibble::tibble(
      index     = 1L,
      value     = factor,
      date_from = "-infinity",
      date_to   = "infinity"
    )
  }
  tibble::tibble(
    series_id              = series_id,
    parameter_conv_curr    = factor,
    parameter_conv_unit    = unit,
    parameter_conv_history = list(history)
  )
}


# --- opas_convert() ---------------------------------------------------------

test_that("opas_convert adds value column and keeps value_raw by default", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(),
    .package = "ropas"
  )

  data <- make_mock_data()
  out  <- opas_convert(data)

  expect_true("value" %in% names(out))
  expect_true("value_raw" %in% names(out))
  expect_equal(out$value, out$value_raw * 2)
})


test_that("opas_convert removes value_raw when keep_raw = FALSE", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(),
    .package = "ropas"
  )

  out <- opas_convert(make_mock_data(), keep_raw = FALSE)

  expect_true("value" %in% names(out))
  expect_false("value_raw" %in% names(out))
})


test_that("opas_convert places value after value_raw when keep_raw = TRUE", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(),
    .package = "ropas"
  )

  out  <- opas_convert(make_mock_data())
  cols <- names(out)
  expect_equal(
    which(cols == "value"),
    which(cols == "value_raw") + 1L
  )
})


test_that("opas_convert adds parameter_unit_conv from catalogue", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(unit = "µg/m³"),
    .package = "ropas"
  )

  out <- opas_convert(make_mock_data())
  expect_true("parameter_unit_conv" %in% names(out))
  expect_equal(unique(out$parameter_unit_conv), "µg/m³")
})


test_that("opas_convert aborts when value_raw is missing", {
  data <- tibble::tibble(series_id = 1L, station_id = 1L, x = 1)
  expect_error(opas_convert(data), "value_raw")
})


test_that("opas_convert aborts when series_id is missing", {
  data <- tibble::tibble(station_id = 1L, value_raw = 1)
  expect_error(opas_convert(data), "series_id")
})


test_that("opas_convert aborts when station_id is missing", {
  data <- tibble::tibble(series_id = 1L, value_raw = 1)
  expect_error(opas_convert(data), "station_id")
})


test_that("opas_convert aborts when series not found in catalogue", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(series_id = 999L),
    .package = "ropas"
  )

  expect_error(
    opas_convert(make_mock_data(series_id = 101L)),
    "Conversion factor not found"
  )
})


test_that("opas_convert handles multiple series with different factors", {
  testthat::local_mocked_bindings(
    opas_series = function(station, ...) {
      if (station == 1L) make_mock_series(series_id = 101L, factor = 2)
      else make_mock_series(series_id = 202L, factor = 3)
    },
    .package = "ropas"
  )

  data <- tibble::tibble(
    series_id  = c(101L, 202L),
    station_id = c(1L,   2L),
    datetime   = as.POSIXct(c("2024-06-01 00:00:00", "2024-06-01 00:00:00"),
                             tz = "Etc/GMT-1"),
    value_raw  = c(10, 10)
  )

  out <- opas_convert(data)
  expect_equal(out$value[out$series_id == 101L], 20)
  expect_equal(out$value[out$series_id == 202L], 30)
})


# --- opas_convert_historical() ----------------------------------------------

test_that("opas_convert_historical applies correct factor per timestamp", {
  history <- tibble::tibble(
    index     = c(1L, 2L),
    value     = c(1.9125, 1.913),
    date_from = c("-infinity", "2024-04-01T00:00:00"),
    date_to   = c("2024-03-31T23:59:59", "infinity")
  )

  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(factor = 1.913,
                                                  history = history),
    .package = "ropas"
  )

  data <- tibble::tibble(
    series_id  = 101L,
    station_id = 1L,
    datetime   = as.POSIXct(
      c("2024-03-15 12:00:00", "2024-04-15 12:00:00"),
      tz = "Etc/GMT-1"
    ),
    value_raw  = c(10, 10)
  )

  out <- opas_convert_historical(data)

  expect_equal(out$value[[1]], 10 * 1.9125)
  expect_equal(out$value[[2]], 10 * 1.913)
})


test_that("opas_convert_historical adds value and keeps value_raw by default", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(),
    .package = "ropas"
  )

  out <- opas_convert_historical(make_mock_data())
  expect_true("value" %in% names(out))
  expect_true("value_raw" %in% names(out))
})


test_that("opas_convert_historical removes value_raw when keep_raw = FALSE", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(),
    .package = "ropas"
  )

  out <- opas_convert_historical(make_mock_data(), keep_raw = FALSE)
  expect_false("value_raw" %in% names(out))
})


test_that("opas_convert_historical aborts when datetime is missing", {
  data <- tibble::tibble(series_id = 1L, station_id = 1L, value_raw = 1)
  expect_error(opas_convert_historical(data), "datetime")
})


test_that("opas_convert_historical aborts when datetime is not POSIXct", {
  data <- tibble::tibble(
    series_id  = 1L,
    station_id = 1L,
    value_raw  = 1,
    datetime   = "2024-01-01"
  )
  expect_error(opas_convert_historical(data), "POSIXct")
})


test_that("opas_convert_historical aborts when series not found in catalogue", {
  testthat::local_mocked_bindings(
    opas_series = function(...) make_mock_series(series_id = 999L),
    .package = "ropas"
  )

  expect_error(
    opas_convert_historical(make_mock_data(series_id = 101L)),
    "Conversion history not found"
  )
})
