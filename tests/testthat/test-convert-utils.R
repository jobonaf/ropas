# Tests for internal conversion helpers

test_that(".opas_apply_historical_factors applies correct factor by date", {
  history <- tibble::tibble(
    index     = c(1L, 2L),
    value     = c(1.9125, 1.913),
    date_from = c("-infinity", "2024-04-01T00:00:00"),
    date_to   = c("2024-03-31T23:59:59", "infinity")
  )

  # Before change: should use first factor
  dt_before <- as.POSIXct("2024-03-15 12:00:00", tz = "Etc/GMT-1")
  result <- ropas:::.opas_apply_historical_factors(
    value_raw = 10,
    datetime  = dt_before,
    history   = history
  )
  expect_equal(result, 10 * 1.9125)

  # After change: should use second factor
  dt_after <- as.POSIXct("2024-04-15 12:00:00", tz = "Etc/GMT-1")
  result <- ropas:::.opas_apply_historical_factors(
    value_raw = 10,
    datetime  = dt_after,
    history   = history
  )
  expect_equal(result, 10 * 1.913)
})


test_that(".opas_apply_historical_factors returns NA and warns for unmatched dates", {
  history <- tibble::tibble(
    index     = 1L,
    value     = 2,
    date_from = "2024-01-01T00:00:00",
    date_to   = "2024-12-31T23:59:59"
  )

  dt_outside <- as.POSIXct("2023-06-01 00:00:00", tz = "Etc/GMT-1")

  expect_warning(
    result <- ropas:::.opas_apply_historical_factors(
      value_raw = 10,
      datetime  = dt_outside,
      history   = history
    ),
    "matched no conversion interval"
  )
  expect_true(is.na(result))
})


test_that(".opas_apply_historical_factors handles -infinity and infinity sentinels", {
  history <- tibble::tibble(
    index     = 1L,
    value     = 2,
    date_from = "-infinity",
    date_to   = "infinity"
  )

  dt <- as.POSIXct("2020-06-01 00:00:00", tz = "Etc/GMT-1")
  result <- ropas:::.opas_apply_historical_factors(
    value_raw = 5,
    datetime  = dt,
    history   = history
  )
  expect_equal(result, 10)
})


test_that(".opas_apply_historical_factors preserves vector length", {
  history <- tibble::tibble(
    index     = 1L,
    value     = 2,
    date_from = "-infinity",
    date_to   = "infinity"
  )

  dt_vec <- as.POSIXct(
    c("2024-01-01 00:00:00", "2024-06-01 00:00:00", "2024-12-31 00:00:00"),
    tz = "Etc/GMT-1"
  )
  result <- ropas:::.opas_apply_historical_factors(
    value_raw = c(10, 20, 30),
    datetime  = dt_vec,
    history   = history
  )
  expect_length(result, 3L)
  expect_equal(result, c(20, 40, 60))
})


test_that(".opas_fetch_conversion_lookup calls opas_series per station", {
  calls <- character(0L)

  testthat::local_mocked_bindings(
    opas_series = function(station, ...) {
      calls <<- c(calls, as.character(station))
      tibble::tibble(
        series_id              = if (station == 1L) 101L else 202L,
        parameter_conv_curr    = 2,
        parameter_conv_unit    = "µg/m³",
        parameter_conv_history = list(tibble::tibble(
          index     = 1L,
          value     = 2,
          date_from = "-infinity",
          date_to   = "infinity"
        ))
      )
    },
    .package = "ropas"
  )

  data <- tibble::tibble(
    series_id  = c(101L, 202L),
    station_id = c(1L, 2L),
    value_raw  = c(10, 20)
  )

  lookup <- ropas:::.opas_fetch_conversion_lookup(data, auth = NULL)

  expect_setequal(calls, c("1", "2"))
  expect_equal(nrow(lookup), 2L)
  expect_true("parameter_conv_curr" %in% names(lookup))
  expect_true("parameter_conv_history" %in% names(lookup))
})


test_that(".opas_fetch_conversion_lookup makes one call per distinct station", {
  calls <- integer(0L)

  testthat::local_mocked_bindings(
    opas_series = function(station, ...) {
      calls <<- c(calls, station)
      tibble::tibble(
        series_id              = c(101L, 102L),
        parameter_conv_curr    = c(2, 2),
        parameter_conv_unit    = c("µg/m³", "µg/m³"),
        parameter_conv_history = list(
          tibble::tibble(index = 1L, value = 2,
                         date_from = "-infinity", date_to = "infinity"),
          tibble::tibble(index = 1L, value = 2,
                         date_from = "-infinity", date_to = "infinity")
        )
      )
    },
    .package = "ropas"
  )

  # Three rows but only one distinct station
  data <- tibble::tibble(
    series_id  = c(101L, 102L, 101L),
    station_id = c(1L, 1L, 1L),
    value_raw  = c(10, 20, 30)
  )

  ropas:::.opas_fetch_conversion_lookup(data, auth = NULL)
  expect_length(calls, 1L)
})
