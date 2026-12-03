# Contract tests for metadata functions not yet covered

# --- Shared mock builders ---------------------------------------------------

make_parameter_list <- function(id = 34L, name = "O3",
                                unit = "ppb", factor = 2,
                                conv_unit = "µg/m³",
                                n_history = 1L) {
  history <- lapply(seq_len(n_history), function(i) {
    list(
      index     = i,
      value     = factor,
      date_from = if (i == 1L) "-infinity" else "2024-04-01T00:00:00",
      date_to   = if (i == n_history) "infinity" else "2024-03-31T23:59:59"
    )
  })
  list(
    id                     = id,
    name                   = name,
    unit                   = unit,
    conversion_factor_curr = factor,
    conversion_history     = history,
    conversion_unit        = conv_unit,
    decimals               = 2L,
    active                 = TRUE,
    note                   = NULL,
    type_desc              = "Chimici",
    treatment              = "avg"
  )
}

make_station_raw <- function(station_id = 1167L,
                             station_name = "Udine",
                             n_params = 2L) {
  params <- lapply(seq_len(n_params), function(i) {
    list(
      series_id              = 3000L + i,
      series_name            = c("O3", "NO2")[i],
      id                     = c(34L, 32L)[i],
      name                   = c("O3", "NO2")[i],
      unit                   = "ppb",
      conversion_factor_curr = 2,
      conversion_history     = list(
        list(index = 1L, value = 2,
             date_from = "-infinity", date_to = "infinity")
      ),
      conversion_unit        = "µg/m³",
      decimals               = 2L,
      active                 = TRUE,
      note                   = NULL
    )
  })
  list(
    id         = station_id,
    name       = station_name,
    parameters = params
  )
}


# --- opas_station() ---------------------------------------------------------

test_that("opas_station returns list with station and parameters tibbles", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "stations/1167")
      list(station = make_station_raw())
    },
    .package = "ropas"
  )
  
  out <- opas_station(1167)
  
  expect_type(out, "list")
  expect_named(out, c("station", "parameters"))
  expect_s3_class(out$station, "tbl_df")
  expect_s3_class(out$parameters, "tbl_df")
  expect_equal(nrow(out$station), 1L)
  expect_equal(out$station$station_id[[1]], 1167L)
  expect_equal(out$station$station_name[[1]], "Udine")
})


test_that("opas_station renames parameter columns correctly", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(station = make_station_raw()),
    .package = "ropas"
  )
  
  out <- opas_station(1167)
  params <- out$parameters
  
  expect_true("parameter_id" %in% names(params))
  expect_true("parameter_name" %in% names(params))
  expect_true("parameter_unit" %in% names(params))
  expect_true("parameter_conv_curr" %in% names(params))
  expect_true("parameter_conv_unit" %in% names(params))
  expect_equal(nrow(params), 2L)
})


test_that("opas_station conversion_history is a list-column of tibbles", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(station = make_station_raw()),
    .package = "ropas"
  )
  
  out <- opas_station(1167)
  h <- out$parameters$conversion_history[[1]]
  
  expect_s3_class(h, "data.frame")
  expect_true("value" %in% names(h))
  expect_true("date_from" %in% names(h))
})


test_that("opas_station returns empty parameters tibble when none present", {
  raw <- make_station_raw()
  raw$parameters <- NULL
  
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(station = raw),
    .package = "ropas"
  )
  
  out <- opas_station(1167)
  expect_equal(nrow(out$parameters), 0L)
})


test_that("opas_station aborts on missing station field", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(),
    .package = "ropas"
  )
  
  expect_error(opas_station(1167), "missing `station` field")
})


# --- opas_parameters() ------------------------------------------------------

test_that("opas_parameters returns tibble with one row per parameter", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "parameters")
      list(parameters = list(
        make_parameter_list(id = 34L, name = "O3"),
        make_parameter_list(id = 32L, name = "NO2")
      ))
    },
    .package = "ropas"
  )
  
  out <- opas_parameters()
  
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 2L)
  expect_true("parameter_id" %in% names(out))
  expect_true("parameter_name" %in% names(out))
  expect_true("parameter_conv_curr" %in% names(out))
  expect_true("parameter_conv_unit" %in% names(out))
})


test_that("opas_parameters conversion_history is a list-column of tibbles", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      list(parameters = list(
        make_parameter_list(id = 34L, n_history = 2L)
      ))
    },
    .package = "ropas"
  )
  
  out <- opas_parameters()
  expect_equal(nrow(out), 1L)
  
  h <- out$conversion_history[[1]]
  expect_s3_class(h, "data.frame")
  expect_equal(nrow(h), 2L)
})


test_that("opas_parameters aborts on missing parameters field", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(),
    .package = "ropas"
  )
  
  expect_error(opas_parameters(), "missing `parameters` field")
})


# --- opas_parameter() -------------------------------------------------------

test_that("opas_parameter returns one-row tibble with renamed columns", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "parameters/34")
      list(parameter = make_parameter_list(id = 34L, name = "O3"))
    },
    .package = "ropas"
  )
  
  out <- opas_parameter(34)
  
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 1L)
  expect_equal(out$parameter_id[[1]], 34L)
  expect_equal(out$parameter_name[[1]], "O3")
  expect_equal(out$parameter_conv_curr[[1]], 2)
  expect_equal(out$parameter_conv_unit[[1]], "µg/m³")
})


test_that("opas_parameter conversion_history is a list-column of tibbles", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      list(parameter = make_parameter_list(id = 34L, n_history = 2L))
    },
    .package = "ropas"
  )
  
  out <- opas_parameter(34)
  h <- out$conversion_history[[1]]
  
  expect_s3_class(h, "data.frame")
  expect_equal(nrow(h), 2L)
})


test_that("opas_parameter aborts on missing parameter field", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(),
    .package = "ropas"
  )
  
  expect_error(opas_parameter(34), "missing `parameter` field")
})


# --- opas_parameter_types() -------------------------------------------------

test_that("opas_parameter_types returns tibble with one row per type", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "parameters-type")
      list(parameters_type = list(
        list(id = 1L, name = "Chimici"),
        list(id = 2L, name = "Meteo")
      ))
    },
    .package = "ropas"
  )
  
  out <- opas_parameter_types()
  
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 2L)
  expect_true("name" %in% names(out))
})


test_that("opas_parameter_types aborts on missing parameters_type field", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(),
    .package = "ropas"
  )
  
  expect_error(opas_parameter_types(), "missing `parameters_type` field")
})


# --- opas_campaigns() datetime path ----------------------------------------

test_that("opas_campaigns uses correct path with at argument", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_match(path, "campaigns/1167/2024-06-01T00:00:00")
      list(allocations = list())
    },
    .package = "ropas"
  )
  
  expect_warning(
    opas_campaigns(1167, at = "2024-06-01T00:00:00"),
    "no campaign allocations"
  )
})


test_that("opas_campaigns accepts POSIXct at argument", {
  at_posix <- as.POSIXct("2024-06-01 00:00:00", tz = "Etc/GMT-1")
  
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_match(path, "campaigns/1167/2024-06-01T00:00:00")
      list(allocations = list())
    },
    .package = "ropas"
  )
  
  expect_warning(
    opas_campaigns(1167, at = at_posix),
    "no campaign allocations"
  )
})


# --- opas_station_parameters() ----------------------------------------------

test_that("opas_station_parameters returns list with station and parameters", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "stations-parameters/1167/34")
      list(station = make_station_raw(n_params = 1L))
    },
    .package = "ropas"
  )
  
  out <- opas_station_parameters(1167, 34)
  
  expect_type(out, "list")
  expect_named(out, c("station", "parameters"))
  expect_equal(out$station$station_id[[1]], 1167L)
  expect_equal(nrow(out$parameters), 1L)
})


test_that("opas_station_parameters conversion_history is list-column of tibbles", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      list(station = make_station_raw(n_params = 1L))
    },
    .package = "ropas"
  )
  
  out <- opas_station_parameters(1167, 34)
  h <- out$parameters$conversion_history[[1]]
  
  expect_s3_class(h, "data.frame")
  expect_true("value" %in% names(h))
})


test_that("opas_station_parameters returns empty parameters tibble when none", {
  raw <- make_station_raw(n_params = 1L)
  raw$parameters <- NULL
  
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) list(station = raw),
    .package = "ropas"
  )
  
  out <- opas_station_parameters(1167, 34)
  expect_equal(nrow(out$parameters), 0L)
})


# --- opas_sites() -----------------------------------------------------------

test_that("opas_sites returns tibble with renamed id and name columns", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "sites")
      list(sites = list(
        list(id = 1L, name = "Udine centro",
             wgs84_lat = 46.07, wgs84_lon = 13.24,
             altitude = 94L, municipality_name = "Udine",
             province_name = "UD", region_name = "FVG",
             network_names = list("ARPA FVG"), note = NULL)
      ))
    },
    .package = "ropas"
  )
  
  out <- opas_sites()
  
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 1L)
  expect_true("site_id" %in% names(out))
  expect_true("site_name" %in% names(out))
  expect_false("id" %in% names(out))
  expect_false("name" %in% names(out))
  expect_equal(out$site_id[[1]], 1L)
  expect_equal(out$site_name[[1]], "Udine centro")
})


# --- opas_series() full catalogue path -------------------------------------

test_that("opas_series warns and proceeds without filter in non-interactive session", {
  testthat::local_mocked_bindings(
    opas_request = function(path, ...) {
      expect_equal(path, "series")
      list(series = list(
        list(
          series_id              = 123L,
          station_id             = 1167L,
          parameter_conv_curr    = 2,
          parameter_conv_history = list(
            list(index = 1L, value = 2,
                 date_from = "-infinity", date_to = "infinity")
          ),
          conversion_unit        = "µg/m³"
        )
      ))
    },
    .package = "ropas"
  )
  
  expect_warning(
    out <- opas_series(),
    "full series catalogue"
  )
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), 1L)
})