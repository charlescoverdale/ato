# Reading the ATO's sheets.

test_that("figures are read as numbers, and only what stands for no figure is NA", {
  x <- as_number(c("1,234", "$5", "12.5%", "na", "<5", NA, "-3"))
  expect_equal(as.numeric(x), c(1234, 5, 0.125, NA, NA, NA, -3))
  expect_length(attr(x, "bad"), 0L)
  expect_equal(attr(as_number(c("1", "see note")), "bad"), "see note")
})

test_that("income years are read however the ATO writes them", {
  expect_equal(income_year(c("2023-24", "2023\u201324", "2023 - 24", "1999\u20132000", "1987\u2013882", "2023-24 estimate")),
               c("2023-24", "2023-24", "2023-24", "1999-00", "1987-88", "2023-24"))
  expect_true(all(is.na(income_year(c("2023-25", "Total", "2023", NA)))))
})

test_that("footnote numbers go, and numbers that belong to a name stay", {
  expect_equal(strip_notes(c("Net rent2,3", "Statistical Area Level 4 (SA4)", "SA4", "COVID-19", "Taxable status1")),
               c("Net rent", "Statistical Area Level 4 (SA4)", "SA4", "COVID-19", "Taxable status"))
  expect_equal(column_names(c("Net tax2 no.", "Net tax2 $", "GST records no.3", "Share of tax %", "Debt $m")),
               c("net_tax_no", "net_tax", "gst_records_no", "share_of_tax_pct", "debt_million"))
})

test_that("an industry has one name in every release", {
  expect_equal(
    tidy_industry(c("a. Agriculture, forestry and fishing", "A.Agriculture, Forestry and Fishing", "Mining",
                    "L. Rental Hiring and Real Estate Services", "D. Electricity, Gas and Waste Services", "z. Other2",
                    "U. OTHER", "X.Other individuals", "Australian Government Departments")),
    c("A. Agriculture, Forestry and Fishing", "A. Agriculture, Forestry and Fishing", "B. Mining",
      "L. Rental, Hiring and Real Estate Services", "D. Electricity, Gas, Water and Waste Services", "Z. Other",
      "U. Other", "X. Other individuals", "Australian Government Departments")
  )
  expect_length(ANZSIC_DIVISIONS, 19L)
})

test_that("rows of totals are told from industries", {
  expect_equal(is_industry_total(c("B. Mining Total", "Grand Total", "B. Mining", "All Industries", "S. Other Services"),
                                 c(NA, NA, "Coal Mining", NA, "TOTAL")),
               c(TRUE, TRUE, FALSE, FALSE, TRUE))
})

test_that("text in a column of figures is an error, not a missing value", {
  path <- sheet_file(list(c("Table 1: Something, 2023\u201324 income year", NA, NA), c("Broad industry", "Companies no.", "Net tax $"),
                          c("A. Agriculture, Forestry and Fishing", "10", "100"), c("B. Mining", "20", "see note")))
  expect_error(read_wide(list(path = path, title = "a table"), "1"), "see note")
})

test_that("the 2012-13 way of naming totals is known too", {
  expect_equal(is_industry_total(rep("B. Mining", 3), c("Coal Mining", "Total Mining", "Exploration")), c(FALSE, TRUE, FALSE))
})

test_that("a sheet is picked by its letter, whatever its number", {
  path <- tempfile(fileext = ".xlsx")
  on.exit(unlink(path))
  one <- data.frame(a = 1)
  writexl::write_xlsx(list(Notes = one, "Company Table 6A" = one, "Company Table 6B " = one), path)
  expect_equal(pick_sheet(path, "A"), "Company Table 6A")
  expect_equal(pick_sheet(path, "B"), "Company Table 6B ")
  writexl::write_xlsx(list(Notes = one, "Company Table 4" = one), path)
  expect_equal(pick_sheet(path, "A"), "Company Table 4")
  expect_true(is.na(pick_sheet(path, "B")))
})

test_that("sums leave out what the ATO holds back, and say so", {
  x <- data.frame(state = c("ACT", "ACT", "NT"), people_no = c(10, NA, NA))
  expect_message(y <- add_up(x, "state"), "2 of the 3 rows")
  expect_equal(y$people_no, c(10, NA))
})

test_that("percentiles are numbers, so that they sort and compare", {
  path <- sheet_file(list(c("Table 16A: Percentiles, 2023\u201324 income year", NA, NA), c("Percentile", "Sex", "Individuals no."),
                          c("2", "Male", "10"), c("20", "Male", "10"), c("100", "Male", "10")))
  x <- read_wide(list(path = path, title = "a table"), "1")
  expect_equal(sum(x$percentile >= 100), 1L)
})

test_that("an industry group has the same name in every year", {
  expect_equal(tidy_group(c("Mushroom and Vegetable Growing", "012 Mushroom and Vegetable Growing", "Other2", "OTHER",
                            "Rail Freight and Passenger Transport", "Superannuation Funds")),
               c("012 Mushroom and Vegetable Growing", "012 Mushroom and Vegetable Growing", "Other", "Other",
                 "Rail Freight and Passenger Transport", "633 Superannuation Funds"))
})

test_that("every business activity is placed in its industry", {
  # 2015-16 has only the code, 2020-21 the group without its number
  path <- sheet_file(list(c("Table 6B: Companies", NA, NA), c("Industry code", "Business description", "Companies no."),
                          c("1110", "Nursery Production", "5"), c("60600", "Mining of something", "6"),
                          c("Other", "Business other than those mentioned above", "7")))
  x <- read_wide(list(path = path, title = "a table"), "1")
  expect_equal(x$industry_code, c("01110", "60600", NA))
  expect_equal(x$broad_industry[c(1, 3)], c("A. Agriculture, Forestry and Fishing", "Z. Other"))
  expect_equal(x$fine_industry[c(1, 3)], c("011 Nursery and Floriculture Production", "Other"))

  path <- sheet_file(list(c("Table 4B: Companies", NA, NA, NA), c("Industry code", "Fine industry", "Business description", "Companies no."),
                          c("8010", "Metal Ore Mining", "Iron Ore Mining", "5"),
                          c(NA, "Metal Ore Mining", "Bauxite and Copper Ore Mining", "6"),
                          c(NA, "Other2", "Other2", "7")))
  x <- read_wide(list(path = path, title = "a table"), "1")
  expect_equal(x$broad_industry, c("B. Mining", "B. Mining", "Z. Other"))
  expect_equal(x$fine_industry, c("080 Metal Ore Mining", "080 Metal Ore Mining", "Other"))
  expect_equal(x$business_description[3], "Other")
})
