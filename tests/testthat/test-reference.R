# The tables that come with the package, and what uses them.

test_that("every table says where it came from, and matches its digest", {
  for (name in c("anzsic", "anzsco", "postcode", "cpi", "erp", "budget")) {
    x <- ato_crosswalk(name)
    expect_gt(nrow(x), 0L)
    expect_match(attr(x, "ato_source"), "^https://")
    expect_false(is.na(attr(x, "ato_licence")))
  }
  sources <- bundled_read("sources.csv")
  digest <- vapply(sources$file, function(f) ato_sha256(bundled_path(f)), "")
  expect_equal(unname(digest), sources$sha256)
})

test_that("industries follow the Bureau of Statistics' divisions", {
  x <- ato_crosswalk("anzsic")
  expect_equal(unname(ANZSIC_DIVISIONS), unique(x$division_name))
})

test_that("postcodes keep their zeros and appear once", {
  x <- ato_crosswalk("postcode")
  expect_true(all(nchar(x$postcode) == 4L))
  expect_true("0800" %in% x$postcode)
  expect_false(anyDuplicated(x$postcode) > 0L)
})

test_that("prices and population are the Bureau's", {
  # Consumer Price Index, year to June quarter averages, 2011-12 = 100, and
  # estimated resident population at 30 June. Both checked against other
  # publishers' copies (the OECD's and the World Bank's).
  cpi <- ato_crosswalk("cpi")
  at <- function(y) cpi$cpi_all_groups_australia[cpi$financial_year == y]
  expect_equal(ato_deflate(100, "2011-12", base = "2022-23"), 100 * at("2022-23") / at("2011-12"))
  expect_equal(ato_deflate(1e6, "2022-23"), 1e6)
  expect_equal(ato_deflate(c(1, 2), c("2022-23", "2011-12"))[1L], 1)
  erp <- ato_crosswalk("erp")
  expect_equal(ato_per_capita(1e9, "2022-23"), 1e6 / erp$erp_june_australia_thousands[erp$financial_year == "2022-23"])
})

test_that("a year without a price index or population is NA, with a warning", {
  expect_warning(x <- ato_deflate(c(1, 1), c("2022-23", "1901-02")), "1901-02")
  expect_equal(x, c(1, NA))
  expect_warning(ato_per_capita(1, "1901-02"), "population")
  expect_error(ato_deflate(1, "2022-23", base = "2090-91"), "base year")
  expect_error(ato_deflate(1:3, c("2022-23", "2021-22")), "one for each value")
  expect_error(ato_deflate("1", "2022-23"), "numbers")
  expect_equal(ato_deflate(numeric(0), character(0)), numeric(0))
})

test_that("budget totals are those of the Final Budget Outcome", {
  x <- ato_crosswalk("budget")
  expect_false(anyNA(x$value_aud_billion))
  expect_false(anyDuplicated(x[c("financial_year", "measure")]) > 0L)
  # From the published PDF, table of cash receipts.
  expect_equal(x$value_aud_billion[x$financial_year == "2019-20" & x$measure == "company_tax_net"], 84.781)
})

test_that("totals are set beside the budget's, and a wide gap is pointed out", {
  one <- ato_crosswalk("budget")
  one <- one[one$financial_year == "2023-24" & one$measure == "company_tax_net", ]
  expect_silent(x <- ato_reconcile(one$value_aud_billion * 1e9, "2023-24", "company_tax_net"))
  expect_equal(x$pct_diff, 0)
  expect_warning(x <- ato_reconcile(one$value_aud_billion * 2e9, "2023-24", "company_tax_net"), "100 per cent above")
  expect_equal(x$diff_aud, one$value_aud_billion * 1e9)
  expect_error(ato_reconcile(1, "2023-24", "stamp_duty"), "must be one of")
  expect_error(ato_reconcile(data.frame(a = 1, b = 2), "2023-24", "company_tax_net"), "sum_column")
  expect_error(ato_reconcile(data.frame(a = NA_real_), "2023-24", "company_tax_net"), "no numbers")
})

test_that("old names of columns become the usual ones", {
  x <- data.frame(gender = "F", taxable_income = 1, taxable_income_no = 2, state_territory = "ACT", other = 3)
  expect_equal(names(ato_harmonise(x)), c("sex", "taxable_income_or_loss", "taxable_income_or_loss_no", "state", "other"))
  expect_warning(y <- ato_harmonise(data.frame(sex = 1, gender = 2)), "more than one column")
  expect_equal(names(y), c("sex", "gender"))
})

test_that("names go to those of the sample files and back", {
  x <- data.frame(salary_or_wages = 1, sex = "F", untouched = 2)
  y <- ato_to_taxstats(x)
  expect_equal(names(y), c("Sw_amt", "Gender", "untouched"))
  expect_equal(ato_to_taxstats(y, "from_taxstats"), x)
  map <- ato_schema_map()
  expect_false(anyDuplicated(map$ato_aggregate) + anyDuplicated(map$taxstats_microdata) > 0L)
  expect_error(ato_to_taxstats(data.frame(sex = 1, Gender = 2)), "already has a column")
})
