test_that("each label gives the table it names", {
  local_ato_files()
  x <- quiet(ato_companies("2023-24", "sub_industry"))
  expect_true(all(c("industry_code", "business_description") %in% names(x)))
  expect_true("01110" %in% x$industry_code)
  x <- quiet(ato_companies("2023-24", "industry_by_year"))
  expect_equal(unique(x$year), "2023-24")
  expect_equal(x$companies_no[1:2], c(990, 1068))
  for (gone in c("key_items_by_size", "industry_by_size", "source", "expenses")) {
    expect_error(ato_companies("2023-24", gone), "no table of companies called", class = "ato_no_table")
  }
})

test_that("rows of totals are left out", {
  # The ATO's file for 2013-14 has a total for each division and one for all.
  local_ato_files()
  x <- quiet(ato_companies("2013-14"))
  expect_false(any(grepl("total", c(x$broad_industry, x$fine_industry), ignore.case = TRUE)))
  expect_equal(names(x)[1:4], c("year", "broad_industry", "fine_industry", "companies_no"))
})

test_that("columns that a year lacks are NA, and none is dropped", {
  local_ato_files()
  x <- suppressMessages(ato_companies(c("2013-14", "2023-24")))
  expect_false(anyNA(x$companies_no))
  expect_false(anyNA(x$net_tax))
  expect_length(attr(x, "ato_source"), 2L)
  expect_true(all(c("2013-14", "2023-24") %in% x$year))
})

test_that("industries can be picked by name", {
  local_ato_files()
  x <- quiet(ato_companies("2023-24", industry = "coal mining"))
  expect_match(x$fine_industry, "Coal Mining", all = TRUE)
  expect_error(quiet(ato_companies("2023-24", "snapshot", industry = "coal")), "by industry")
})

test_that("companies and people can be told apart", {
  local_ato_files()
  x <- quiet(ato_industry("2023-24", "all"))
  expect_setequal(unique(x$entity), c("Companies", "Individuals"))
  expect_false(anyDuplicated(x[c("entity", "broad_industry")]) > 0L)
})
