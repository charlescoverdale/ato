# The five table functions. Values are from the ATO's own workbooks for the
# release named. files.csv.gz lists the files of every release on data.gov.au
# from 2011-12 to 2023-24.

test_that("each table is found, once, in every release that has it", {
  files <- all_files()
  files$file <- basename(files$url)
  files <- files[grepl("^taxation-statistics-", files$dataset), ]
  years <- sub("taxation-statistics-", "", unique(files$dataset))
  expect_equal(years[order(years)], year_label(2011:2023))
  found <- vapply(years, function(y) {
    release <- files[files$dataset == paste0("taxation-statistics-", y), ]
    vapply(names(TABLES), function(t) length(find_table(release, t)), 0L)
  }, integer(length(TABLES)))
  expect_true(all(found <= 1L))
  # The tables that not every release has.
  lacks <- rowSums(found == 0L) > 0L
  expect_equal(rownames(found)[lacks], c("postcode_alone", "industry_by_year", "size", "international"))
  missing <- function(table) years[found[table, ] == 0L]
  expect_equal(max(missing("industry_by_year")), "2016-17")
  expect_equal(max(missing("size")), "2021-22")
  expect_equal(max(missing("international")), "2012-13")
  expect_equal(setdiff(years, missing("postcode_alone")), "2011-12")
  # The ATO renumbers them.
  file <- function(y, t) {
    release <- files[files$dataset == paste0("taxation-statistics-", y), ]
    release$file[find_table(release, t)]
  }
  expect_match(file("2011-12", "occupation"), "individual13")
  expect_match(file("2023-24", "occupation"), "individual14occupation")
  expect_match(file("2015-16", "ratios"), "company05")
  expect_match(file("2023-24", "ratios"), "company06")
})

test_that("headline figures for people match the ATO's", {
  local_ato_files()
  x <- quiet(ato_individuals("2023-24"))
  expect_equal(names(x), c("year", "section", "item", "unit", "value", "row"))
  value <- function(item, unit = "$") x$value[x$item == item & x$unit %in% unit]
  expect_equal(value("Individuals", "no"), 16584287)
  expect_equal(value("Net tax"), 329513865188)
  expect_equal(value("Taxable individuals", "no") + value("Non-taxable individuals", "no"), 16584287)
  y <- quiet(ato_individuals("2023-24", history = TRUE))
  expect_gt(length(unique(y$year)), 2L)
  expect_equal(y$value[y$year == "2023-24"], x$value)
})

test_that("postcodes keep their zeros, and the two tables of them agree", {
  local_ato_files()
  darwin <- quiet(ato_individuals_postcode("2023-24", postcode = "0800"))
  expect_equal(nrow(darwin), 1L)
  expect_equal(darwin$state, "NT")
  expect_equal(quiet(ato_individuals_postcode("2023-24", postcode = 800)), darwin)
  whole <- quiet(ato_individuals_postcode("2023-24", postcode = "2000", state = "New South Wales"))
  parts <- quiet(ato_individuals_postcode("2023-24", postcode = "2000", detail = TRUE))
  expect_equal(parts$taxable_status, c("Non-taxable", "Taxable"))
  expect_equal(sum(parts$individuals_no), whole$individuals_no)
  expect_equal(sum(parts$net_tax), whole$net_tax, tolerance = 1e-8)
  # In this release the table is a workbook of its own.
  expect_equal(quiet(ato_individuals_postcode("2011-12", postcode = "0800"))$state, "NT")
})

test_that("sheets are found where the ATO names them in words", {
  # Only the workbook for 2012-13 does.
  local_ato_files()
  x <- quiet(ato_individuals_postcode("2012-13", postcode = "0800"))
  expect_equal(x$individuals_no, 4785)
  expect_equal(x$net_tax, 59605022)
  parts <- quiet(ato_individuals_postcode("2012-13", postcode = "0800", detail = TRUE))
  expect_equal(sort(parts$taxable_status), c("Non-taxable", "Taxable"))
  # The ATO rounded the counts in this release to the nearest 5.
  expect_equal(sum(parts$individuals_no), x$individuals_no, tolerance = 0.002)
  expect_equal(sum(parts$net_tax), x$net_tax, tolerance = 1e-6)
})

test_that("a second table under an unknown name is not said to be missing", {
  local_ato_files()
  local_mocked_bindings(pick_sheet = function(...) NA_character_)
  expect_error(quiet(ato_individuals_postcode("2023-24")), "sheets whose names this package does not know", class = "ato_layout")
})

test_that("people abroad are counted once", {
  # The ATO's sheet for 2014-15 has them twice, as "NA" and by name.
  local_ato_files()
  x <- quiet(ato_individuals_postcode("2014-15"))
  x <- x[x$state == "Overseas or unknown", ]
  expect_equal(x$individuals_no, 105002)
  expect_equal(x$net_tax, 686926831)
  expect_false("NA" %in% quiet(ato_individuals_postcode("2014-15", detail = TRUE))$state)
})

test_that("a filter that finds nothing gives no rows, the same columns and a warning", {
  local_ato_files()
  all <- quiet(ato_individuals_postcode("2023-24"))
  expect_warning(x <- quiet(ato_individuals_postcode("2023-24", postcode = "9999")), "9999")
  # Within the state, where one is given: the table has 2000, in New South Wales
  expect_warning(quiet(ato_individuals_postcode("2023-24", state = "NT", postcode = c("0800", "2000"))),
                 "No row in NT has .postcode. .2000. in 2023-24")
  # One that is there does not hide one that is not
  expect_warning(y <- quiet(ato_individuals_postcode("2023-24", postcode = c("2000", "9999"))), "No row has .postcode. .9999. in 2023-24")
  expect_equal(unique(y$postcode), "2000")
  expect_equal(nrow(x), 0L)
  expect_equal(vapply(x, class, ""), vapply(all, class, ""))
})

test_that("occupations can be picked by name and sex", {
  local_ato_files()
  x <- quiet(ato_individuals_occupation("2023-24", "ECONOMIST"))
  expect_equal(names(x)[1:4], c("year", "occupation", "sex", "tax_bracket"))
  expect_match(x$occupation, "Economist", all = TRUE)
  women <- quiet(ato_individuals_occupation("2023-24", "economist", sex = "Female"))
  expect_equal(women, x[x$sex == "Female", ], ignore_attr = TRUE)
})

test_that("each label gives the table of companies it names", {
  local_ato_files()
  x <- quiet(ato_companies("2023-24", "sub_industry"))
  expect_true("01110" %in% x$industry_code)
  x <- quiet(ato_companies("2023-24", "industry_by_year"))
  expect_equal(unique(x$year), "2023-24")
  expect_equal(x$companies_no[1:2], c(990, 1068))
  x <- quiet(ato_companies("2023-24", industry = "coal mining"))
  expect_match(x$fine_industry, "Coal Mining", all = TRUE)
  expect_error(quiet(ato_companies("2015-16", "size")), "no table of companies by size", class = "ato_no_table")
  # Rows of totals in the file for 2013-14 are left out.
  x <- quiet(ato_companies("2013-14"))
  expect_false(any(grepl("total", c(x$broad_industry, x$fine_industry), ignore.case = TRUE)))
  # "Resident status" and "Returns no." in some years.
  expect_true("residency_status" %in% names(quiet(ato_companies("2014-15", "taxable_status"))))
  x <- names(quiet(ato_companies("2017-18", "net_tax")))
  expect_equal(c("companies_no", "returns_no") %in% x, c(TRUE, FALSE))
})

test_that("several years are stacked, and what a year lacks is NA", {
  local_ato_files()
  x <- quiet(ato_companies(c("2023-24", "2013-14", "2023-24")))
  expect_equal(unique(x$year), c("2013-14", "2023-24"))
  expect_false(anyNA(x$companies_no))
  expect_false(anyNA(x$net_tax))
  expect_length(attr(x, "source"), 2L)
  expect_message(x <- stack_years(list(data.frame(year = "a", n = 1), data.frame(year = "b", n = 2, new = 3))), "1 column is not in.*new")
  expect_equal(x, data.frame(year = c("a", "b"), n = c(1, 2), new = c(NA, 3)), ignore_attr = "source")
})

test_that("the message on stacked years names the columns, and says that names change", {
  old <- data.frame(year = "2016-17", postcode = "2000", rent_gross_rent = 1)
  new <- data.frame(year = "2023-24", postcode = "2000", gross_rent = 2)
  expect_message(stack_years(list(old, new)), "rent_gross_rent.*gross_rent.*one column under each name")
  wide <- stats::setNames(data.frame("a", 1, 2, 3, 4, 5, 6, 7), c("year", letters[1:7]))
  expect_message(stack_years(list(data.frame(year = "b"), wide)), "7 columns are not.*and 2 more")
})

test_that("the tax transparency report keeps blanks apart from zeros", {
  local_ato_files()
  x <- quiet(ato_top_taxpayers("2023-24"))
  expect_equal(names(x), c("name", "abn", "total_income", "taxable_income", "tax_payable", "year"))
  one <- x[x$name == "1 MENDS STREET PTY LTD", ]
  expect_equal(one$abn, "94600082111")
  expect_equal(one$total_income, 159074147)
  expect_true(is.na(one$tax_payable))
  expect_error(ato_top_taxpayers("2012-13"), "run from 2013-14", class = "ato_no_table")
})

test_that("petroleum tax is read apart from income tax where one sheet has both", {
  local_ato_files()
  x <- quiet(ato_top_taxpayers("2015-16", "prrt"))
  expect_equal(names(x), c("name", "abn", "prrt_payable", "year"))
  expect_true(all(x$prrt_payable > 0))
  y <- quiet(ato_top_taxpayers("2015-16"))
  expect_true(all(y$total_income >= 1e8))
})

test_that("arguments are checked, with the name of the argument", {
  local_empty_cache()
  httr2::local_mocked_responses(function(req) stop("nothing should be asked for"))
  for (bad in list("2022-24", "2023-23", "23-24", "next", NA, NULL, TRUE, character(), c("latest", "2023-24"), 1023, 2023.5, list(1))) {
    expect_error(ato_individuals(bad), "`year` must be income years")
  }
  expect_error(ato_individuals("2023-24", history = NA), "`history` must be TRUE or FALSE")
  expect_error(ato_individuals(c("2022-23", "2023-24"), history = TRUE), "give one `year`")
  expect_error(ato_individuals_postcode("2023-24", state = "Kent"), "`state` must be among")
  expect_error(ato_individuals_postcode("2023-24", state = character()), "`state` must be among")
  expect_error(ato_individuals_postcode("2023-24", postcode = "20000"), "`postcode` must be")
  expect_error(ato_individuals_occupation("2023-24", occupation = ""), "`occupation` must be text")
  expect_error(ato_individuals_occupation("2023-24", sex = "f"), "`sex` must be one of")
  expect_error(ato_companies("2023-24", "expenses"), "`table` must be one of")
  expect_error(ato_companies("2023-24", c("industry", "size")), "`table` must be one of")
  expect_error(ato_companies("2023-24", "snapshot", industry = "coal"), "only for tables by industry")
  expect_error(ato_companies("2023-24", history = TRUE), "covers one year")
  expect_error(ato_top_taxpayers("2023-24", "all"), "`sheet` must be one of")
})

test_that("years are read however they are written, and a release that is not there is said not to be", {
  expect_equal(check_year(c("2023-24", "2022/23", "2021-2022", " 1999-00 ", "1999-2000", "2023")),
               c("2023-24", "2022-23", "2021-22", "1999-00", "1999-00", "2023-24"))
  expect_equal(check_year(2023), "2023-24")
  expect_equal(check_year("Latest"), "latest")
  local_ato_files()
  expect_error(ato_companies("2035-36"), "no 2035-36 release", class = "ato_not_found")
})

test_that("the newest release is found, and an outage on the way is mentioned", {
  local_empty_cache()
  now <- as.integer(format(Sys.Date(), "%Y")) - 2L
  newest <- 404L
  httr2::local_mocked_responses(function(req) {
    if (grepl(year_label(now), req$url)) return(httr2::response(newest))
    if (grepl(year_label(now - 1L), req$url)) return(dataset_reply("taxation-statistics-2023-24"))
    httr2::response(404L)
  })
  expect_equal(taxstats_release("latest")$year, year_label(now - 1L))
  new_session()
  newest <- 403L
  expect_warning(x <- taxstats_release("latest"), paste("a release for", year_label(now)), class = "ato_old_copy")
  expect_equal(x$year, year_label(now - 1L))
  local_empty_cache()
  httr2::local_mocked_responses(function(req) httr2::response(503L))
  expect_error(taxstats_release("latest"), class = "ato_unavailable")
  new_session()
  httr2::local_mocked_responses(function(req) httr2::response(404L))
  expect_error(taxstats_release("latest"), "no recent release", class = "ato_not_found")
})
