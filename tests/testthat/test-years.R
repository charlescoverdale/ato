test_that("years are income years, and nothing else", {
  expect_equal(ato_year(c("2023-24", "2022/23", "2021-2022", " 1999-00 ", "1999-2000")), c("2023-24", "2022-23", "2021-22", "1999-00"))
  expect_equal(ato_year(2023), "2023-24")
  expect_equal(ato_year("Latest"), "latest")
  for (bad in list("2022-24", "2023-23", "23-24", "next", NA, NULL, TRUE, c("latest", "2023-24"), 1023)) {
    expect_error(ato_year(bad), "income year")
  }
})

test_that("a release that does not exist is said not to exist", {
  local_ato_files()
  expect_error(ato_companies("2035-36"), "no 2035-36 release", class = "ato_not_found")
})

test_that("the table's own title says which year it is for", {
  # The industry tables of the release for 2023-24 are for 2024-25. Their
  # totals are those of 2024-25 in the ATO's overview.
  local_ato_files()
  expect_equal(unique(quiet(ato_gst("2024-25", "industry"))$year), "2024-25")
  expect_equal(unique(quiet(ato_fbt("2024-25", "industry"))$year), "2024-25")
})

test_that("a column has one name however the ATO words its heading", {
  local_ato_files()
  heads <- function(x) names(as.data.frame(x))
  # "Resident status" in 2014-15, "Residency status" later.
  expect_true("residency_status" %in% heads(quiet(ato_companies("2014-15", "taxable_status"))))
  # "Returns no." from 2017-18 to 2019-20, "Companies no." in other years.
  x <- quiet(ato_companies("2017-18", "net_tax"))
  expect_true("companies_no" %in% heads(x))
  expect_false("returns_no" %in% heads(x))
  # "Value of claims $"
  expect_equal(heads(quiet(ato_fuel_tax_credits("2017-18"))),
               c("year", "broad_industry", "fine_industry", "claims_no", "claims"))
  # The ATO's file says "Busiess status".
  expect_true("business_status" %in% heads(quiet(ato_gst("2017-18", "ratios"))))
  expect_true("withholder_type" %in% heads(quiet(ato_payg("2017-18"))))
  # "Total employees no.", "Total remuneration $"
  expect_equal(heads(quiet(ato_charities("2017-18", "employees")))[4:5], c("employees_no", "remuneration"))
  # "Number of FBT returns", then a table with no heading over the ranges.
  for (year in c("2013-14", "2019-20")) {
    expect_equal(heads(quiet(ato_fbt(year, "size")))[1:3], c("year", "fbt_payable_range", "returns_no"))
  }
})

test_that("a table with pay ranges across the top is not taken for one down the side", {
  local_ato_files()
  expect_error(quiet(ato_charities("2011-12", "employees")), class = "ato_no_table")
})
