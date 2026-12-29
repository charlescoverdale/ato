# Downloads and the catalogue, with a stand-in for the sites.

a_book <- function() list.files(test_path("fixtures"), "\\.xlsx$", full.names = TRUE)[1L]
page_reply <- function() httr2::response(200L, body = charToRaw("<!DOCTYPE html><html><body>Down for maintenance</body></html>"))
one_file <- function(modified = "2026-01-01T00:00:00") {
  json_reply(list(success = TRUE, result = list(
    title = "A set", resources = list(list(name = "Table", url = "https://data.gov.au/x/download/table.xlsx", last_modified = modified))
  )))
}
archived <- function(req) grepl("^https://web.archive.org/", req$url)

test_that("a file is downloaded once", {
  local_empty_cache()
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    if (grepl("package_show", req$url)) one_file() else file_reply(a_book())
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
    if (up) file_reply(a_book()) else httr2::response(503L)
  })
  path <- quiet(ato_download("a-set", parse = "none"))
  whole <- tools::md5sum(path)
  changed <- format(Sys.time() + 60, "%Y-%m-%dT%H:%M:%S", tz = "UTC")
  new_session()
  quiet(ato_download("a-set", parse = "none"))
  expect_equal(n, 2L)
  up <- FALSE
  new_session()
  expect_warning(path <- quiet(ato_download("a-set", parse = "none")), paste("Using the copy of", day(Sys.time())), class = "ato_old_copy")
  expect_equal(tools::md5sum(path), whole)
})

test_that("while the site is down, saved files are used, and nothing waits for it twice", {
  local_empty_cache()
  up <- TRUE
  asked <- 0L
  httr2::local_mocked_responses(function(req) {
    asked <<- asked + 1L
    if (!up) return(httr2::response(503L))
    if (grepl("package_show", req$url)) one_file() else file_reply(a_book())
  })
  path <- quiet(ato_download("a-set", parse = "none"))
  up <- FALSE
  asked <- 0L
  .ato_env$datasets <- list()
  expect_warning(again <- quiet(ato_download("a-set", parse = "none")), "HTTP 503", class = "ato_old_copy")
  expect_identical(again, path)
  .ato_env$datasets <- list()
  expect_warning(quiet(ato_download("a-set", parse = "none")), class = "ato_old_copy")
  expect_equal(asked, 1L)
})

test_that("with the site down and nothing saved, the Internet Archive's copies are read", {
  # The first two files of the ATO's own page.
  dir <- local_empty_cache()
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    if (!archived(req)) return(httr2::response(503L))
    from <- sub("/web/[0-9]+id_/", "/web/20261218175811id_/", req$url)
    file_reply(if (grepl("/download/", req$url)) a_book() else test_path("fixtures", "page.html"), from)
  })
  said <- character()
  path <- withCallingHandlers(quiet(ato_download("taxation-statistics-2023-24", "index", parse = "none")), warning = function(w) {
    said <<- c(said, conditionMessage(w))
    invokeRestart("muffleWarning")
  })
  expect_length(said, 2L)
  expect_match(said, "Internet Archive's copy of 18 December 2026", all = TRUE)
  expect_equal(format(file.mtime(path), "%Y-%m-%d", tz = "UTC"), "2026-12-18")
  # data.gov.au was asked once and not again.
  expect_equal(sum(startsWith(asked, "https://data.gov.au")), 1L)
  expect_match(asked[2L], "id_/https://data.gov.au/data/dataset/taxation-statistics-2023-24$")
  x <- ato_catalog(dataset = "taxation-statistics-2023-24")
  expect_equal(names(x), c("name", "file", "modified", "url"))
  expect_equal(x$name[1L], "Detailed table Index")
  expect_equal(x$file[1L], "taxstats2024index.xlsx")
  expect_match(x$url, "^https://data.gov.au/data/dataset/.*/download/", all = TRUE)
  expect_error(ato_catalog(), "cannot stand in", class = "ato_unavailable")
})

test_that("an error page in the Internet Archive does not hide a good copy", {
  # Its newest copy of the page for 2022-23 is a "403" from data.gov.au.
  local_empty_cache()
  times <- "20260419124127\n20260420012500\n20260521205222\n"
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    if (!archived(req)) return(httr2::response(503L))
    if (grepl("/cdx/", req$url)) return(httr2::response(200L, body = charToRaw(times)))
    if (!grepl("20260521205222", req$url)) return(httr2::response(403L))
    file_reply(test_path("fixtures", "page.html"), req$url)
  })
  expect_warning(x <- ato_catalog(dataset = "taxation-statistics-2023-24"), "copy of 21 May 2026", class = "ato_old_copy")
  expect_gt(nrow(x), 0L)
  expect_match(asked[3L], "url=https%3A%2F%2Fdata.gov.au%2F.*filter=statuscode:200")
  # The newest good one first, and no more than needed.
  expect_length(asked, 4L)

  # Nothing good there, and an Archive that is itself down.
  times <- "\n"
  expect_error(ato_catalog(dataset = "a-set"), "no good copy", class = "ato_unavailable")
  new_session()
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    httr2::response(429L, headers = "Retry-After: 600")
  })
  expect_error(ato_catalog(dataset = "a-set"), "web.archive.org answered with an error", class = "ato_unavailable")
  expect_false(any(grepl("/cdx/", asked)))
})

test_that("a file that is missing and a site that is down are different errors", {
  local_empty_cache()
  code <- 404L
  httr2::local_mocked_responses(function(req) if (archived(req)) httr2::response(404L) else httr2::response(code))
  expect_error(ato_catalog(dataset = "a-set"), "no dataset \"a-set\"", class = "ato_not_found")
  code <- 503L
  expect_error(ato_catalog(dataset = "a-set"), "HTTP 503.*Archive has no good copy.*try again later", class = "ato_unavailable")
  new_session()
  httr2::local_mocked_responses(function(req) stop("Could not resolve host"))
  expect_error(ato_catalog(dataset = "a-set"), "connection to data.gov.au failed", class = "ato_download_error")
})

test_that("a web page, a cut-off file and an empty reply are never saved as data", {
  dir <- local_empty_cache()
  whole <- httr2::resp_body_raw(file_reply(a_book()))
  replies <- list(page_reply(), httr2::response(200L, body = whole[1:2000]), httr2::response(200L))
  said <- c("a web page", "damaged", "empty reply")
  for (i in 1:3) {
    new_session()
    httr2::local_mocked_responses(function(req) {
      if (archived(req)) httr2::response(404L) else if (grepl("package_show", req$url)) one_file() else replies[[i]]
    })
    expect_error(quiet(ato_download("a-set")), said[i], class = "ato_unavailable")
  }
  # Only the list of files is there.
  expect_length(list.files(dir), 1L)
})

test_that("a notice that the site is down is not taken for a dataset", {
  dir <- local_empty_cache()
  httr2::local_mocked_responses(function(req) page_reply())
  expect_error(ato_catalog(dataset = "a-set"), "a web page", class = "ato_unavailable")
  expect_error(ato_catalog(), "a web page", class = "ato_unavailable")
  expect_length(list.files(dir), 0L)
})

test_that("a damaged saved copy is not used", {
  dir <- local_empty_cache()
  httr2::local_mocked_responses(function(req) one_file())
  ato_catalog(dataset = "a-set")
  writeLines("{\"success\": tr", list.files(dir, full.names = TRUE))
  new_session()
  httr2::local_mocked_responses(function(req) if (archived(req)) httr2::response(404L) else httr2::response(503L))
  expect_error(ato_catalog(dataset = "a-set"), class = "ato_unavailable")
})

test_that("the list of datasets is complete and can be searched", {
  local_empty_cache()
  sets <- lapply(1:3, function(i) list(name = paste0("set-", i), title = c("Tax gaps", "Super tax", "Excise")[i], notes = NULL,
                                       license_title = "CC", metadata_modified = "2026-01-01T00:00:00.1", resources = list(1, 2)))
  count <- 3L
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    json_reply(list(success = TRUE, result = list(count = count, results = sets)))
  })
  x <- ato_catalog()
  expect_equal(names(x), c("id", "title", "notes", "licence", "n_resources", "modified"))
  expect_equal(x$id, paste0("set-", 1:3))
  expect_equal(x$n_resources, c(2L, 2L, 2L))
  expect_match(asked, "organization:australiantaxationoffice")
  expect_equal(ato_catalog("TAX super")$id, "set-2")
  expect_warning(none <- ato_catalog("zebra"), "zebra")
  expect_equal(nrow(none), 0L)
  expect_equal(vapply(none, class, ""), vapply(x, class, ""))
  # A list cut short is not taken for the whole.
  count <- 1200L
  local_empty_cache()
  expect_error(ato_catalog(), class = "ato_unavailable")
})

test_that("a pattern must pick out one file", {
  local_ato_files()
  expect_error(ato_download("taxation-statistics-2023-24", "company"), "Pick one with", fixed = TRUE)
  expect_error(ato_download("taxation-statistics-2023-24"), "could be meant")
  expect_error(ato_download("taxation-statistics-2023-24", "zebra"), "no file that matches", class = "ato_not_found")
  expect_message(x <- ato_download("taxation-statistics-2023-24", "company04"), "Table 4B")
  expect_true("fine_industry" %in% names(x))
  expect_match(attr(x, "source"), "company04")
  y <- quiet(ato_download("taxation-statistics-2023-24", "company04", sheet = "4B"))
  expect_true("industry_code" %in% names(y))
  raw <- quiet(ato_download("taxation-statistics-2023-24", "company04", sheet = "4B", parse = "raw"))
  expect_true(all(vapply(raw, is.character, NA)))
  expect_error(quiet(ato_download("taxation-statistics-2023-24", "company04", sheet = "9Z")), "must be the name")
})

test_that("codes in a CSV file keep their zeros", {
  local_empty_cache()
  csv <- "Postcode,People,Note\n0800,\"1,200\",a\n2000,5,\n"
  httr2::local_mocked_responses(function(req) {
    if (!grepl("package_show", req$url)) return(httr2::response(200L, body = charToRaw(csv)))
    json_reply(list(success = TRUE, result = list(title = "A set", resources = list(list(name = "T", url = "https://data.gov.au/x/download/t.csv")))))
  })
  x <- quiet(ato_download("a-set"))
  expect_equal(x$Postcode, c("0800", "2000"))
  expect_equal(x$People, c(1200, 5))
  expect_equal(x$Note, c("a", NA))
})

test_that("arguments are checked before anything is asked for", {
  local_empty_cache()
  httr2::local_mocked_responses(function(req) stop("nothing should be asked for"))
  expect_error(ato_catalog(""), "`q` must be text")
  expect_error(ato_catalog("a", dataset = "b"), "not both")
  expect_error(ato_catalog(dataset = NA), "`dataset` must be the name of a dataset")
  expect_error(ato_download("https://example.com/file.csv"), "`id` must be the name of a dataset")
  expect_error(ato_download("a-set", pattern = c("a", "b")), "one regular expression")
  expect_error(ato_download("a-set", pattern = "("), "one regular expression")
  expect_error(ato_download("a-set", parse = "csv"), "`parse` must be one of")
  local_options_free(list(ato.cache_dir = 3))
  expect_error(ato_clear_cache(), "ato.cache_dir")
})

test_that("clearing the downloads leaves the user's own files alone", {
  dir <- local_empty_cache()
  ours <- c("ato_0123456789abcdef0123456789abcdef", "ato_1a2b3c.part", "0123456789abcdef0123456789abcdef.xlsx",
            "0123456789abcdef0123456789abcdef.xlsx.sha256", "0000012345_0100.csv")
  own <- c("thesis.docx", "my_data.rds", "tax_2024.xlsx", "model.sha256", "ato_notes.txt")
  dir.create(file.path(dir, "results"))
  for (f in c(ours, own, "results/model.csv")) writeLines("x", file.path(dir, f))
  expect_message(n <- ato_clear_cache(), "Left 6 other")
  expect_equal(n, length(ours))
  expect_setequal(list.files(dir, recursive = TRUE), c(own, "results/model.csv"))
})
