# Prices and population. Neither needs the internet.

test_that("prices and population are the Bureau of Statistics'", {
  # Consumer Price Index, mean of the four quarters, 2011-12 = 100, and
  # estimated resident population at 30 June. The price index is the OECD's copy.
  before <- mean(c(92.68633, 92.68633, 92.77920, 93.24356))
  after <- mean(c(119.24770, 121.47670, 123.14840, 124.17000))
  expect_equal(ato_deflate(100, "2011-12", base = "2022-23"), 100 * after / before, tolerance = 1e-3)
  expect_equal(ato_deflate(1e6, "2022-23"), 1e6)
  expect_equal(ato_deflate(c(1, 2), c("2022-23", "2011-12"))[1L], 1)
  expect_equal(ato_per_capita(296.658e9, "2022-23"), 11127.457, tolerance = 1e-6)
  # The population grows, so the same total is less a head.
  expect_lt(diff(ato_per_capita(c(1e9, 1e9), 2022:2023)), 0)
})

test_that("a user's own series is used", {
  cpi <- data.frame(financial_year = c("2020-21", "2021-22"), cpi_all_groups_australia = c(50, 100))
  expect_equal(ato_deflate(3, "2020-21", base = "2021-22", cpi = cpi), 6)
  erp <- data.frame(financial_year = "2020-21", erp_june_australia_thousands = 2)
  expect_equal(ato_per_capita(4000, 2020, erp = erp), 2)
  expect_error(ato_deflate(1, "2020-21", "2021-22", cpi = cpi[1]), "`cpi` must be a data frame")
  expect_error(ato_deflate(1, "2020-21", "2021-22", cpi = rbind(cpi, cpi)), "more than once")
  cpi$cpi_all_groups_australia[1] <- 0
  expect_error(ato_deflate(1, "2020-21", "2021-22", cpi = cpi), "above zero")
})

test_that("a year without a price index or population is NA, with a warning", {
  expect_warning(x <- ato_deflate(c(1, 1), c("2022-23", "1901-02")), "1901-02")
  expect_equal(x, c(1, NA))
  expect_warning(ato_per_capita(1, "1901-02"), "population")
  expect_error(ato_deflate(1, "2022-23", base = "2090-91"), "base year")
  expect_error(ato_deflate(1, "2022-23", base = "latest"), "`base` must be")
  expect_error(ato_deflate(1:3, c("2022-23", "2021-22")), "one for each value")
  expect_error(ato_deflate("1", "2022-23"), "`x` must be numbers")
  expect_equal(ato_deflate(numeric(0), character(0)), numeric(0))
})
