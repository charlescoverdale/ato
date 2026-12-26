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
