test_that("opas_series parses region response", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "series/06")
      
      list(
        series = list(
          list(
            series_id = 123L,
            series_name = "O3",
            station_id = 1167L,
            station_name = "Station",
            parameter_id = 34L,
            parameter_name = "O3",
            parameter_unit = "ppb",
            parameter_conv_curr = 2,
            conversion_unit = "µg/m³",
            region_istat_code = "06",
            region_name = "Friuli-Venezia Giulia"
          )
        )
      )
    },
    .package = "ropas"
  )
  
  out <- opas_series(region = "6")
  
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 1)
  expect_equal(out$series_id[[1]], 123L)
  expect_equal(out$parameter_conv_unit[[1]], "µg/m³")
})


test_that("opas_series parses station response", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "series/1167")
      
      list(
        series = list(
          list(
            series_id = 3041L,
            station_id = 1167L,
            station_name = "Ugovizza - via Stazione",
            parameter_id = 34L,
            parameter_name = "O3",
            parameter_unit = "ppb",
            parameter_conv_curr = 2,
            conversion_unit = "µg/m³"
          )
        )
      )
    },
    .package = "ropas"
  )
  
  out <- opas_series(station = 1167)
  
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 1)
  expect_equal(out$station_id[[1]], 1167L)
  expect_equal(out$parameter_conv_unit[[1]], "µg/m³")
})


test_that("opas_series returns empty tibble when API returns empty series", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      list(series = list())
    },
    .package = "ropas"
  )
  
  out <- opas_series(region = "06")
  
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 0)
})


# Additional contract test for opas_series() conversion_history fix

test_that("opas_series returns one row per series with conversion_history as list-column", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      list(
        series = list(
          list(
            series_id           = 123L,
            series_name         = "O3",
            station_id          = 1167L,
            station_name        = "Udine",
            parameter_id        = 34L,
            parameter_name      = "O3",
            parameter_unit      = "ppb",
            parameter_conv_curr = 2,
            parameter_conv_history = list(
              list(index = 1L, value = 1.9125,
                   date_from = "-infinity",
                   date_to   = "2024-03-31T23:59:59"),
              list(index = 2L, value = 2,
                   date_from = "2024-04-01T00:00:00",
                   date_to   = "infinity")
            ),
            conversion_unit     = "µg/m³",
            region_istat_code   = "06",
            region_name         = "Friuli-Venezia Giulia"
          )
        )
      )
    },
    .package = "ropas"
  )
  
  out <- opas_series(region = "06")
  
  # One row per series, not one row per interval
  expect_equal(nrow(out), 1L)
  
  # conversion_history is a list-column
  expect_type(out$parameter_conv_history, "list")
  
  # Each element is a tibble with the full history
  h <- out$parameter_conv_history[[1]]
  expect_s3_class(h, "data.frame")
  expect_equal(nrow(h), 2L)
  expect_equal(h$value, c(1.9125, 2))
})


test_that("opas_series handles series with NULL conversion_history", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      list(
        series = list(
          list(
            series_id              = 999L,
            series_name            = "Pressione",
            station_id             = 1167L,
            parameter_conv_curr    = 1,
            parameter_conv_history = NULL,
            conversion_unit        = "hPa"
          )
        )
      )
    },
    .package = "ropas"
  )
  
  out <- opas_series(region = "06")
  expect_equal(nrow(out), 1L)
  
  # When all history entries are NULL, the column may be absent or contain NULL.
  if ("parameter_conv_history" %in% names(out)) {
    expect_null(out$parameter_conv_history[[1]])
  } else {
    succeed("parameter_conv_history column absent when all entries are NULL")
  }
})


# Additional series.R coverage tests

test_that("opas_series aborts when API response missing series field", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(),
    .package = "ropas"
  )
  
  expect_error(
    opas_series(region = "06"),
    "missing `series` field"
  )
})


test_that("opas_series interactive branch is not testable via mock", {
  # The interactive() + readline() branch cannot be reliably mocked with
  # local_mocked_bindings because ropas resolves interactive() from the base
  # namespace at call time, not from the ropas namespace. The non-interactive
  # branch (warn + proceed) is already covered by the full-catalogue test.
  skip("interactive/readline branch not mockable without mockery")
})