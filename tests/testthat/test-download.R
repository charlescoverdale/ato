# Downloads, with a stand-in for the site.

book_reply <- function() file_reply(list.files(test_path("fixtures"), "\\.xlsx$", full.names = TRUE)[1L])
page_reply <- function() httr2::response(200L, body = charToRaw("<!DOCTYPE html><html><body>Down for maintenance</body></html>"))
one_file <- function(modified = "2026-01-01T00:00:00") {
  json_reply(list(success = TRUE, result = list(
    name = "a-set", title = "A set", license_title = "Creative Commons Attribution 3.0 Australia",
    resources = list(list(name = "Table", url = "https://data.gov.au/x/download/table.xlsx", last_modified = modified))
  )))
}

test_that("a file is downloaded once", {
  local_empty_cache()
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    if (grepl("package_show", req$url)) one_file() else book_reply()
  })
  first <- quiet(ato_download("a-set", parse = "none"))
  again <- quiet(ato_download("a-set", parse = "none"))
  expect_identical(first, again)
  expect_length(asked, 2L)
})

test_that("a file that the ATO has changed is downloaded again, and an outage does not lose the old copy", {
  local_empty_cache()
  changed <- "2020-01-01T00:00:00"
  up <- TRUE
  n <- 0L
  httr2::local_mocked_responses(function(req) {
    if (grepl("package_show", req$url)) return(one_file(changed))
    n <<- n + 1L
    if (up) book_reply() else httr2::response(403L)
  })
  path <- quiet(ato_download("a-set", parse = "none"))
  whole <- ato_sha256(path)
  changed <- format(Sys.time() + 60, "%Y-%m-%dT%H:%M:%S", tz = "UTC")
  .ato_env$datasets <- list()
  quiet(ato_download("a-set", parse = "none"))
  expect_equal(n, 2L)
  up <- FALSE
  .ato_env$datasets <- list()
  expect_warning(path <- quiet(ato_download("a-set", parse = "none")), "Using the old copy")
  expect_equal(ato_sha256(path), whole)
})

test_that("saved files can be read while the site is down", {
  local_empty_cache()
  up <- TRUE
  httr2::local_mocked_responses(function(req) {
    if (!up) return(httr2::response(403L))
    if (grepl("package_show", req$url)) one_file() else book_reply()
  })
  path <- quiet(ato_download("a-set", parse = "none"))
  up <- FALSE
  .ato_env$datasets <- list()
  expect_warning(again <- quiet(ato_download("a-set", parse = "none")), "Using the list of files saved")
  expect_identical(again, path)
})

test_that("a file that is missing and a site that is down are different errors", {
  local_empty_cache()
  code <- 404L
  httr2::local_mocked_responses(function(req) httr2::response(code))
  expect_error(ato_meta("a-set"), "no dataset", class = "ato_not_found")
  code <- 403L
  expect_error(ato_meta("a-set"), "HTTP 403", class = "ato_unavailable")
  expect_error(ato_meta("a-set"), class = "ato_download_error")
})

test_that("a web page, a cut-off file and an empty reply are never saved as data", {
  dir <- local_empty_cache()
  reply <- NULL
  httr2::local_mocked_responses(function(req) if (grepl("package_show", req$url)) one_file() else reply)
  whole <- httr2::resp_body_raw(book_reply())
  replies <- list(page_reply(), httr2::response(200L, body = whole[1:2000]), httr2::response(200L))
  said <- c("a web page", "cut short", "empty reply")
  for (i in 1:3) {
    reply <- replies[[i]]
    expect_error(quiet(ato_download("a-set")), said[i], class = "ato_unavailable")
  }
  # Only the list of files is there.
  expect_length(list.files(dir), 1L)
})

test_that("a long wait asked for by the site is reported, not slept through", {
  local_empty_cache()
  httr2::local_mocked_responses(function(req) httr2::response(429L, headers = "Retry-After: 3600"))
  time <- system.time(expect_error(ato_meta("a-set"), "HTTP 429", class = "ato_unavailable"))[["elapsed"]]
  expect_lt(time, 10)
})

test_that("a damaged list of files is not taken for an empty dataset", {
  dir <- local_empty_cache()
  up <- TRUE
  httr2::local_mocked_responses(function(req) if (up) one_file() else httr2::response(403L))
  ato_meta("a-set")
  writeLines("{\"success\": tr", list.files(dir, full.names = TRUE))
  up <- FALSE
  .ato_env$datasets <- list()
  expect_error(ato_meta("a-set"), "damaged", class = "ato_unavailable")
})

test_that("the Internet Archive's copy of a dataset's page is read", {
  local_empty_cache()
  local_options_free(list(ato.base_url = "https://web.archive.org/web/2026id_/https://data.gov.au"))
  page <- paste0(
    "<!DOCTYPE html><html><head><title>Taxation Statistics 2023-24 - Dataset - data.gov.au</title></head><ul>",
    "<li class=\"resource-item\"><a class=\"heading\" title=\"Company &amp; Table 1\"></a>",
    "<a href=\"/data/dataset/ab-c/resource/de-f/download/ts24company01.xlsx\"></a></li>",
    "<li class=\"resource-item\"><p>No file</p></li></ul></html>"
  )
  httr2::local_mocked_responses(function(req) httr2::response(200L, body = charToRaw(page)))
  x <- ato_meta("taxation-statistics-2023-24")
  expect_equal(x$title, "Taxation Statistics 2023-24")
  expect_equal(x$files$name, "Company & Table 1")
  expect_equal(x$resource_urls, "https://web.archive.org/web/2026id_/https://data.gov.au/data/dataset/ab-c/resource/de-f/download/ts24company01.xlsx")
  expect_error(ato_catalog(), "cannot be searched")
})

test_that("the catalogue is read to its end", {
  local_empty_cache()
  sets <- lapply(1:130, function(i) list(name = sprintf("set-%03d", i), title = "A set", notes = NULL, resources = list()))
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    start <- as.integer(sub(".*start=([0-9]+).*", "\\1", req$url))
    json_reply(list(success = TRUE, result = list(count = 130L, results = sets[seq_len(130L) > start & seq_len(130L) <= start + 100L])))
  })
  x <- ato_catalog("tax & super")
  expect_equal(nrow(x), 130L)
  expect_false(anyDuplicated(x$id) > 0L)
  expect_match(asked, "organization:australiantaxationoffice", all = TRUE)
  expect_match(asked[1L], "q=tax%20%26%20super", fixed = TRUE)
})

test_that("arguments are checked before anything is asked for", {
  local_empty_cache()
  httr2::local_mocked_responses(function(req) stop("nothing should be asked for"))
  expect_error(ato_catalog(""), "words to search for")
  expect_error(ato_meta(NA), "name of a dataset")
  expect_error(ato_meta("https://example.com/file.csv"), "not the address")
  expect_error(ato_download("a-set", pattern = c("a", "b")), "one regular expression")
  local_options_free(list(ato.base_url = 3))
  expect_error(ato_meta("a-set"), "one web address")
})
