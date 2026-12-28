# The real files, against figures the ATO has published. They run once a week
# on GitHub, or with the environment variable LIVE_CHECKS set to "true".

test_that("the newest headline figures are for 2023-24 or later", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  x <- quiet(ato_individuals("latest"))
  expect_gte(unique(x$year), "2023-24")
  x <- quiet(ato_individuals("2023-24"))
  expect_equal(x$value[x$item == "Net tax" & x$unit == "$"], 329513865188)
})

test_that("people by postcode in 2023-24 add up to the ATO's total", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  x <- quiet(ato_individuals_postcode("2023-24"))
  expect_equal(sum(x$individuals_no), 16584287)
  expect_equal(sum(x$net_tax), 329513865188, tolerance = 1e-9)
})

test_that("people by occupation in 2023-24 add up to the ATO's total", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  x <- quiet(ato_individuals_occupation("2023-24"))
  expect_equal(sum(x$individuals_no), 16584287)
})

test_that("companies in 2023-24 add up to the ATO's totals", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  x <- quiet(ato_companies("2023-24"))
  expect_equal(sum(x$companies_no), 1317013)
  expect_equal(sum(x$net_tax), 144581584420, tolerance = 1e-9)
})

test_that("the report on large companies is there, up to 2024-25 at least", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  expect_equal(nrow(quiet(ato_top_taxpayers("2023-24"))), 4110L)
  expect_gte(unique(quiet(ato_top_taxpayers("latest"))$year), "2024-25")
})

test_that("any file can be downloaded", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  x <- quiet(ato_download("taxation-statistics-2023-24", "fund02", sheet = "2A"))
  expect_equal(x$value[x$item == "Self managed super funds" & x$year == "2023-24"], 524569)
})

test_that("the list of the ATO's datasets is there", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  expect_true("taxation-statistics-2023-24" %in% ato_catalog("taxation statistics")$id)
})
