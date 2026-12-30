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
                    "L. Rental Hiring and Real Estate Services", "D. Electricity, Gas and Waste Services", "z. Other2", "U. OTHER")),
    c("A. Agriculture, Forestry and Fishing", "A. Agriculture, Forestry and Fishing", "B. Mining",
      "L. Rental, Hiring and Real Estate Services", "D. Electricity, Gas, Water and Waste Services", "Z. Other", "U. Other")
  )
  expect_equal(tidy_group(c("Mushroom and Vegetable Growing", "012 Mushroom and Vegetable Growing", "Other2", "OTHER",
                            "Rail Freight and Passenger Transport", "Superannuation Funds")),
               c("012 Mushroom and Vegetable Growing", "012 Mushroom and Vegetable Growing", "Other", "Other",
                 "Rail Freight and Passenger Transport", "633 Superannuation Funds"))
  # Every group is in one of the 19 divisions.
  expect_true(all(industry_groups()$division %in% names(ANZSIC_DIVISIONS)))
  expect_false(anyDuplicated(industry_groups()$group) > 0L)
})

test_that("rows of totals are told from industries", {
  expect_equal(is_industry_total(c("B. Mining Total", "Grand Total", "B. Mining", "S. Other Services", "B. Mining"),
                                 c(NA, NA, "Coal Mining", "TOTAL", "Total Mining")),
               c(TRUE, TRUE, FALSE, TRUE, TRUE))
})

test_that("every business activity is placed in its industry", {
  # 2015-16 has only the code, 2020-21 the group without its number
  x <- read_wide(cells(c("Table 6B: Companies", NA, NA), c("Industry code", "Business description", "Companies no."),
                       c("1110", "Nursery Production", "5"), c("60600", "Mining of something", "6"),
                       c("Other", "Business other than those mentioned above", "7")), "1", "a table")
  expect_equal(x$industry_code, c("01110", "60600", NA))
  expect_equal(x$broad_industry[c(1, 3)], c("A. Agriculture, Forestry and Fishing", "Z. Other"))
  expect_equal(x$fine_industry[c(1, 3)], c("011 Nursery and Floriculture Production", "Other"))
  x <- read_wide(cells(c("Table 4B: Companies", NA, NA, NA), c("Industry code", "Fine industry", "Business description", "Companies no."),
                       c("8010", "Metal Ore Mining", "Iron Ore Mining", "5"),
                       c(NA, "Metal Ore Mining", "Bauxite and Copper Ore Mining", "6"),
                       c(NA, "Other2", "Other2", "7")), "1", "a table")
  expect_equal(x$broad_industry, c("B. Mining", "B. Mining", "Z. Other"))
  expect_equal(x$fine_industry, c("080 Metal Ore Mining", "080 Metal Ore Mining", "Other"))
  expect_equal(x$business_description[3], "Other")
  # Two rail groups in one row (2018-19), and "Other" without its letter (2021-22)
  rail <- "Rail Freight and Passenger Transport"
  x <- read_wide(cells(c("Table 4B: Companies", NA, NA, NA), c("Industry code", "Fine industry", "Business description", "Companies no."),
                       c(NA, rail, rail, "55")), "1", "a table")
  expect_equal(x$broad_industry, "I. Transport, Postal and Warehousing")
  x <- read_wide(cells(c("Table 4B: Companies", NA, NA, NA), c("Industry code", "Broad industry", "Fine industry", "Companies no."),
                       c(NA, "Other", "Other", "7")), "1", "a table")
  expect_equal(x$broad_industry, "Z. Other")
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

test_that("a layout that is not known is an error, not a wrong table", {
  title <- c("Table 1: Something, 2023\u201324 income year", NA, NA)
  expect_error(read_wide(cells(title, c("Broad industry", "Companies no.", "Net tax $"), c("B. Mining", "20", "see note")), "1", "a table"),
               "see note", class = "ato_layout")
  expect_error(read_wide(cells(title, c("Broad industry", "Companies no.", "Net tax $")), "1", "a table"), "no rows", class = "ato_layout")
  expect_error(read_wide(cells(title, title), "1", "a table"), "no row of column headings", class = "ato_layout")
  expect_error(read_by_year(cells(title, c("Item", "Unit", "Total")), "1", "a table"), "no row of income years", class = "ato_layout")
})

test_that("text among yearly figures is NA with a message, and missing units are a warning", {
  years <- c("Item", "Unit", "2022\u201323", "2023\u201324")
  expect_message(x <- read_by_year(cells(years, c("Company tax rate", "%", "30", "28.5% or 30.0%")), "1", "a table"), "28.5% or 30.0%")
  expect_equal(x$value, c(30, NA))
  expect_warning(x <- read_by_year(cells(years[-2], c("Dealings", "5", "6")), "1", "a table"), "counts and which are dollars")
  expect_equal(x$unit, c(NA_character_, NA_character_))
})

test_that("years held as a factor are read as text", {
  expect_identical(check_year(factor(c("2023-24", "2013-14"))), c("2023-24", "2013-14"))
})
