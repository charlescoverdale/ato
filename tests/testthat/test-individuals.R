# Values are from the ATO's own workbooks for the release named.

test_that("selected items match the ATO's table", {
  local_ato_files()
  x <- quiet(ato_individuals("2023-24"))
  value <- function(item, unit = "$") x$value[x$item == item & x$unit %in% unit]
  expect_equal(value("Individuals", "no"), 16584287)
  expect_equal(value("Net tax"), 329513865188)
  expect_equal(value("Taxable individuals", "no") + value("Non-taxable individuals", "no"), 16584287)
  y <- quiet(ato_individuals("2023-24", history = TRUE))
  expect_gt(length(unique(y$year)), 2L)
  expect_equal(y$value[y$year == "2023-24"], x$value)
})

test_that("postcodes keep their leading zeros", {
  local_ato_files()
  darwin <- quiet(ato_individuals_postcode("2023-24", postcode = "0800"))
  expect_equal(nrow(darwin), 1L)
  expect_equal(darwin$state, "NT")
  expect_equal(quiet(ato_individuals_postcode("2023-24", postcode = 800))$net_tax, darwin$net_tax)
})

test_that("postcodes by taxable status add up to postcodes", {
  local_ato_files()
  whole <- quiet(ato_individuals_postcode("2023-24", postcode = "2000"))
  parts <- quiet(ato_individuals_postcode("2023-24", postcode = "2000", detail = TRUE))
  expect_equal(nrow(parts), 2L)
  expect_equal(sum(parts$individuals_no), whole$individuals_no)
  expect_equal(sum(parts$net_tax), whole$net_tax, tolerance = 1e-8)
})

test_that("a filter that finds nothing says so", {
  local_ato_files()
  expect_warning(x <- quiet(ato_individuals_postcode("2023-24", postcode = "9999")), "9999")
  expect_equal(nrow(x), 0L)
  expect_error(quiet(ato_individuals_state("2023-24", state = "Kent")))
})

test_that("people with a business have the same columns in every release", {
  local_ato_files()
  x <- suppressMessages(ato_industry(c("2011-12", "2013-14", "2023-24"), "individual"))
  expect_equal(names(x)[1:5], c("year", "sex", "state", "broad_industry", "individuals_no"))
  expect_equal(unique(x$year), c("2011-12", "2013-14", "2023-24"))
  expect_false(anyNA(x$individuals_no))
  expect_false(anyNA(x$net_tax))
  expect_true(all(grepl("^[A-Z]\\. [A-Z]", x$broad_industry)))
})
