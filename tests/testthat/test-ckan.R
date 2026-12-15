test_that("ato_ckan_search hits the network when live tests enabled", {
  skip_on_cran()
  skip_if_offline()
  skip_if(Sys.getenv("ATO_LIVE_TESTS") != "true",
          "Live network tests disabled by default.")

  r <- ato:::ato_ckan_search(rows = 5L)
  expect_type(r, "list")
  expect_gt(length(r$results), 0L)
})

test_that("ato_catalog returns an ato_tbl with expected columns", {
  skip_on_cran()
  skip_if_offline()
  skip_if(Sys.getenv("ATO_LIVE_TESTS") != "true",
          "Live network tests disabled by default.")

  cat <- ato_catalog()
  expect_s3_class(cat, "ato_tbl")
  expect_true(all(c("id", "title", "licence") %in% names(cat)))
  expect_gt(nrow(cat), 20L)
})

test_that("ato_ckan_package reports a server error, not a missing package", {
  local_mocked_bindings(
    req_perform = function(req, ...) httr2::response(status_code = 503L),
    .package = "httr2"
  )
  expect_error(ato:::ato_ckan_package("some-id"), "HTTP 503")
})

test_that("ato_ckan_package reports a 404 as a missing package", {
  local_mocked_bindings(
    req_perform = function(req, ...) httr2::response(status_code = 404L),
    .package = "httr2"
  )
  expect_error(ato:::ato_ckan_package("some-id"), "Package not found")
})

# --- Outages are reported as outages (offline, mocked) -----------------

ckan_json_response <- function(names) {
  results <- lapply(names, function(n) list(name = n))
  body <- jsonlite::toJSON(
    list(success = TRUE,
         result = list(count = length(names), results = results)),
    auto_unbox = TRUE
  )
  httr2::response(
    status_code = 200L,
    headers = list(`Content-Type` = "application/json"),
    body = charToRaw(as.character(body))
  )
}

test_that("a server error is classed ato_unavailable, a 404 ato_not_found", {
  local_mocked_bindings(
    req_perform = function(req, ...) httr2::response(status_code = 503L),
    .package = "httr2"
  )
  expect_error(ato:::ato_ckan_package("some-id"), class = "ato_unavailable")
  expect_error(ato:::ato_ckan_search(q = "x"), "HTTP 503",
               class = "ato_unavailable")

  local_mocked_bindings(
    req_perform = function(req, ...) httr2::response(status_code = 404L),
    .package = "httr2"
  )
  expect_error(ato:::ato_ckan_package("some-id"), class = "ato_not_found")
})

test_that("a connection failure or timeout is classed ato_unavailable", {
  local_mocked_bindings(
    req_perform = function(req, ...) {
      stop(errorCondition("Failed to perform HTTP request.",
                          class = "httr2_failure"))
    },
    .package = "httr2"
  )
  expect_error(ato:::ato_ckan_search(q = "x"), "Could not reach data.gov.au",
               class = "ato_unavailable")
  expect_error(ato:::ato_ckan_package("some-id"), class = "ato_unavailable")
})

test_that("year = 'latest' reports an empty search as an outage", {
  local_mocked_bindings(
    req_perform = function(req, ...) ckan_json_response(character(0)),
    .package = "httr2"
  )
  err <- expect_error(ato:::ato_ts_package_id("latest"),
                      class = "ato_unavailable")
  # The way round an empty search index is an explicit year.
  expect_match(conditionMessage(err), "explicit")
  expect_match(conditionMessage(err), "2023-24")
})

test_that("year = 'latest' reports missing release slugs as a rename", {
  local_mocked_bindings(
    req_perform = function(req, ...) {
      ckan_json_response(c("taxation-statistics-overview", "corporate-transparency"))
    },
    .package = "httr2"
  )
  err <- expect_error(ato:::ato_ts_package_id("latest"),
                      "Could not find any Taxation Statistics packages")
  expect_false(inherits(err, "ato_unavailable"))
  expect_match(conditionMessage(err), "renamed")
})

test_that("year = 'latest' picks the newest release slug", {
  local_mocked_bindings(
    req_perform = function(req, ...) {
      ckan_json_response(c("taxation-statistics-2022-23",
                           "taxation-statistics-2023-24",
                           "taxation-statistics-overview"))
    },
    .package = "httr2"
  )
  expect_equal(ato:::ato_ts_package_id("latest"), "taxation-statistics-2023-24")
})

test_that("search fallbacks pass an outage through instead of 'not found'", {
  local_mocked_bindings(
    req_perform = function(req, ...) httr2::response(status_code = 504L),
    .package = "httr2"
  )
  expect_error(ato_tax_expenditures(), class = "ato_unavailable")
  expect_error(ato_compliance(), class = "ato_unavailable")
  expect_error(ato_vttc(), class = "ato_unavailable")
})
