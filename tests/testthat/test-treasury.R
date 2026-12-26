test_that("tax expenditures are the Treasury's, and its marks are not zeros", {
  local_empty_cache()
  httr2::local_mocked_responses(function(req) {
    if (grepl("/publication/p2026-831375$", req$url)) {
      return(httr2::response(200L, body = charToRaw("<!DOCTYPE html><a href=\"/sites/default/files/2026-12/p2026-831375-chart-data.xlsx\">Data</a>")))
    }
    expect_equal(req$url, "https://treasury.gov.au/sites/default/files/2026-12/p2026-831375-chart-data.xlsx")
    file_reply(test_path("fixtures", "teis-2026-27.xlsx"))
  })
  x <- quiet(ato_tax_expenditures("2026-27"))
  # The two largest superannuation concessions, as in the statement's text.
  expect_equal(x$revenue_forgone_million[x$code == "C4" & x$year == "2026-27"], 38950)
  expect_equal(x$revenue_forgone_million[x$code == "C2" & x$year == "2026-27"], 33150)
  unknown <- x[x$code == "A3" & x$year == "2022-23", ]
  expect_true(is.na(unknown$revenue_forgone_million))
  expect_equal(unknown$status, "unquantifiable")
  nil <- x[x$code == "A5" & x$year == "2025-26", ]
  expect_equal(nil$revenue_forgone_million, 0)
  expect_equal(nil$status, "nil")
  expect_equal(attr(x, "ato_publisher"), "The Treasury")
})

test_that("a statement that the package does not know is an error", {
  local_empty_cache()
  expect_error(ato_tax_expenditures("1999-00"), "no Tax Expenditures", class = "ato_no_table")
})
