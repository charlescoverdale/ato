# Values are from the ATO's own workbooks.

test_that("the tax transparency report keeps blanks apart from zeros", {
  local_ato_files()
  x <- quiet(ato_top_taxpayers("2023-24"))
  x <- x[x$name == "1 MENDS STREET PTY LTD", ]
  expect_equal(x$abn, "94600082111")
  expect_equal(x$total_income, 159074147)
  expect_true(is.na(x$tax_payable))
})

test_that("the year of an R&D report is read from the report", {
  # Two of the three files have the same name, with no year in it.
  local_ato_files()
  for (y in c("2021-22", "2022-23", "2023-24")) {
    expect_equal(unique(quiet(ato_rdti(y))$year), y)
  }
  expect_error(quiet(ato_rdti("2015-16")), "2015-16", class = "ato_no_table")
})

test_that("later reports correct earlier R&D claims", {
  local_ato_files()
  x <- quiet(ato_rdti("2021-22", amended = TRUE))
  x <- x[x$name == "AE CAPITAL PTY LTD", ]
  expect_equal(x$rd_expenditure[x$report == "2023-24"], 1702939)
  expect_equal(x$amended_rd_expenditure[x$report == "2023-24"], 1633545)
})

test_that("benchmarks have one row for each range, in both layouts", {
  local_ato_files()
  old <- quiet(ato_sme_benchmarks("2015-16"))
  new <- quiet(ato_sme_benchmarks("2022-23"))
  same <- c("year", "business_type", "ratio", "turnover", "turnover_range", "minimum", "maximum")
  expect_equal(names(new), same)
  expect_true(all(same %in% names(old)))
  coffee <- new[new$business_type == "Coffee shops" & new$ratio == "Cost of sales", ]
  expect_equal(coffee$minimum, c(0.35, 0.35, 0.33))
  expect_equal(coffee$maximum, c(0.43, 0.41, 0.39))
  expect_equal(coffee$turnover_range[1L], "$65,000 - $250,000")
  expect_true(all(old$minimum <= old$average & old$average <= old$maximum))
})

test_that("study loans add up to the ATO's total", {
  local_ato_files()
  x <- quiet(ato_help("help", "state"))
  x <- x[x$year == "2024-25", ]
  expect_equal(sum(x$debt[x$state != "Total"], na.rm = TRUE), x$debt[x$state == "Total"])
  expect_equal(x$debtors_no[x$state == "Total"], 2962650)
  expect_equal(quiet(ato_help("help"))$total_incurred_debt[1L], 125251399147)
})

test_that("related party dealings before the first release are in the latest", {
  local_ato_files()
  expect_equal(quiet(ato_irpd("2023-24"))$value[1L], 11127)
  expect_error(quiet(ato_irpd("2015-16")), "history = TRUE", class = "ato_not_found")
  x <- quiet(ato_irpd("2023-24", history = TRUE))
  expect_equal(range(x$year), c("2015-16", "2023-24"))
})

test_that("tax gaps are the latest published estimates", {
  local_ato_files()
  x <- quiet(ato_tax_gaps())
  all <- quiet(ato_tax_gaps("all", subsets = TRUE))
  expect_gt(nrow(all), nrow(x))
  expect_false(anyDuplicated(x[c("population", "tax", "year")]) > 0L)
})

test_that("functions that never returned data say so", {
  for (f in c("ato_state_tax", "ato_international", "ato_rba", "ato_compliance", "ato_division293", "ato_whm")) {
    expect_error(getExportedValue("ato", f)(), class = "ato_removed")
  }
})
