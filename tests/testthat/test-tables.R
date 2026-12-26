# Finding a table among the files of a release. files.csv.gz lists the files of
# every release on data.gov.au from 2011-12 whose page could be had.

test_that("each table is found, once, in every release that has it", {
  files <- all_files()
  files <- files[grepl("^taxation-statistics-", files$dataset) & grepl("\\.xlsx?$", files$url), ]
  years <- sub("taxation-statistics-", "", unique(files$dataset))
  years <- years[years >= "2011-12"]
  found <- vapply(years, function(y) {
    keys <- table_key(files$url[files$dataset == paste0("taxation-statistics-", y)])
    vapply(TAXSTATS_TABLES, function(p) sum(grepl(p, keys, perl = TRUE)), 0L)
  }, integer(length(TAXSTATS_TABLES)))
  expect_gte(length(years), 11L)
  expect_true(all(found <= 1L))

  # The tables that not every release has.
  missing <- function(table) years[found[table, ] == 0L]
  expect_equal(rownames(found)[rowSums(found == 0L) > 0L],
               c("companies_industry_by_year", "companies_size", "companies_international", "gst_net", "gst_industry", "gst_ratios"))
  expect_equal(max(missing("companies_industry_by_year")), "2016-17")
  expect_equal(max(missing("companies_size")), "2020-21")
  expect_equal(max(missing("companies_international")), "2012-13")
  expect_equal(max(missing("gst_industry")), "2013-14")
})

test_that("tables are not mixed up when the ATO renumbers them", {
  file <- function(release, table) {
    files <- all_files()
    url <- files$url[files$dataset == paste0("taxation-statistics-", release)]
    basename(url[grepl(TAXSTATS_TABLES[[table]], table_key(url), perl = TRUE) & grepl("xlsx?$", url)])
  }
  expect_match(file("2011-12", "individuals_occupation"), "individual13")
  expect_match(file("2023-24", "individuals_occupation"), "individual14occupation")
  expect_match(file("2015-16", "companies_ratios"), "company05")
  expect_match(file("2023-24", "companies_ratios"), "company06")
  expect_match(file("2015-16", "prrt"), "gst04prrt")
  expect_match(file("2023-24", "gst_industry"), "gst04byindustry")
  expect_match(file("2012-13", "payg_withholding"), "paygitw")
})

test_that("a table that a release lacks is an error that says so", {
  local_ato_files()
  expect_error(ato_companies("2015-16", "size"), "no table of companies by size", class = "ato_no_table")
})
