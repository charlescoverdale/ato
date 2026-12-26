# Manifest, digests, citations and the Zenodo deposit.

test_that("each file used is in the manifest once, with its digest", {
  local_ato_files()
  expect_equal(nrow(ato_manifest()), 0L)
  x <- quiet(ato_companies("2023-24", "snapshot"))
  quiet(ato_companies("2023-24", "snapshot"))
  m <- ato_manifest()
  expect_equal(nrow(m), 1L)
  expect_equal(m$url, attr(x, "ato_source"))
  expect_equal(m$sha256, attr(x, "ato_sha256"))
  expect_equal(m$package_id, "taxation-statistics-2023-24")
  expect_match(m$resource_id, "^[0-9a-f-]{36}$")
  expect_equal(m$licence, "CC BY 2.5 AU")
  ato_manifest_clear()
  expect_equal(names(ato_manifest()), names(m))
})

test_that("the manifest is written in each format, and read back the same", {
  local_ato_files()
  quiet(ato_companies("2023-24", "snapshot"))
  m <- ato_manifest()
  csv <- tempfile(fileext = ".csv")
  json <- tempfile(fileext = ".json")
  yaml <- tempfile(fileext = ".yaml")
  on.exit(unlink(c(csv, json, yaml)))
  for (f in c(csv, json, yaml)) ato_manifest_write(f)
  expect_equal(utils::read.csv(csv)$sha256, m$sha256)
  expect_equal(jsonlite::fromJSON(json)$sha256, m$sha256)
  expect_match(readLines(yaml)[1L], "^- url: \"https")
  expect_error(ato_manifest_write(tempfile(fileext = ".docx")), "format")
})

test_that("YAML keeps quotes and missing values", {
  x <- ato_to_yaml(data.frame(a = "say \"hi\" \\ bye", b = NA_character_, n = 1e10))
  expect_equal(x, "- a: \"say \\\"hi\\\" \\\\ bye\"\n  b: null\n  n: 10000000000")
  expect_equal(ato_to_yaml(data.frame(a = character())), "[]")
})

test_that("digests are SHA-256", {
  path <- tempfile()
  on.exit(unlink(path))
  # The two examples of the standard, FIPS 180-4: no bytes, and "abc".
  file.create(path)
  expect_equal(ato_sha256(path), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
  writeBin(charToRaw("abc"), path)
  expect_equal(ato_sha256(path), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
  expect_true(is.na(ato_sha256(tempfile())))
  expect_error(ato_sha256(NULL), "path of one file")
})

test_that("a snapshot date is noted, and changes no data", {
  local_ato_files()
  expect_null(ato_snapshot())
  ato_snapshot("2026-04-24")
  expect_equal(ato_snapshot(), as.Date("2026-04-24"))
  expect_equal(attr(quiet(ato_companies("2023-24", "snapshot")), "ato_snapshot_date"), "2026-04-24")
  ato_snapshot(NULL)
  expect_null(ato_snapshot())
  expect_error(ato_snapshot("April"), "one date")
})

test_that("citations name the file, the day and the publisher", {
  local_ato_files()
  x <- quiet(ato_companies("2023-24", "snapshot"))
  day <- format(attr(x, "ato_retrieved"), "%Y-%m-%d")
  expect_match(ato_cite(x), paste("^Australian Taxation Office\\..*Retrieved", day, "from https://"))
  bib <- ato_cite(x, "bibtex", doi = "10.5281/zenodo.1234567")
  expect_match(bib, "^@misc\\{ato_[a-z0-9_]+,\n")
  expect_match(bib, "doi = {10.5281/zenodo.1234567}", fixed = TRUE)
  expect_match(ato_cite(x, "apa"), "(n.d.)", fixed = TRUE)
  expect_match(ato_cite("https://treasury.gov.au/publication/p2026-831375"), "^The Treasury")
  expect_error(ato_cite(x, doi = "https://doi.org/10.5281/zenodo.1"), "without the address")
  expect_error(ato_cite(data.frame(a = 1)), "web address")
})

test_that("a deposit is the files themselves and the manifest, and nothing is sent unasked", {
  local_ato_files()
  expect_error(ato_deposit_zenodo(), "nothing to deposit")
  quiet(ato_companies("2023-24", "snapshot"))
  x <- quiet(ato_deposit_zenodo())
  expect_equal(x$files$name, c("ts24company01selecteditemsbyyear.xlsx", "manifest.csv"))
  expect_equal(ato_sha256(x$files$path[1L]), ato_manifest()$sha256)
  expect_error(ato_deposit_zenodo(upload = TRUE), "who is making the deposit")
})

test_that("a deposit is made as a draft, with every file in it", {
  local_ato_files()
  quiet(ato_companies("2023-24", "snapshot"))
  sent <- list()
  httr2::local_mocked_responses(function(req) {
    sent[[length(sent) + 1L]] <<- req
    if (grepl("depositions$", req$url)) {
      json_reply(list(id = 1L, metadata = list(prereserve_doi = list(doi = "10.5072/zenodo.1")),
                      links = list(bucket = "https://sandbox.zenodo.org/api/files/b", html = "https://sandbox.zenodo.org/deposit/1")))
    } else json_reply(list(key = "ok"))
  })
  me <- list(list(name = "Smith, Jane"))
  x <- quiet(ato_deposit_zenodo(creators = me, upload = TRUE, sandbox = TRUE, token = "a-test-token"))
  expect_equal(x$doi, "10.5072/zenodo.1")
  expect_equal(basename(vapply(sent, function(r) r$url, "")),
               c("depositions", "ts24company01selecteditemsbyyear.xlsx", "manifest.csv"))
  # The token does not show when a request is printed.
  expect_false(any(grepl("a-test-token", utils::capture.output(print(sent[[1L]])))))
})

test_that("a file that has changed since it was read is not deposited", {
  local_ato_files()
  quiet(ato_companies("2023-24", "snapshot"))
  writeLines("changed", file.path(ato_cache_dir(), ato_cache_name(ato_manifest()$url)))
  expect_error(ato_deposit_zenodo(), "changed since")
})

test_that("tables print their source and stay data frames", {
  local_ato_files()
  x <- quiet(ato_companies("2023-24", "snapshot"))
  expect_s3_class(x, "data.frame")
  out <- utils::capture.output(print(x))
  expect_match(out[1L], "^# Title:")
  expect_match(out, "^# SHA-256:", all = FALSE)
  expect_s3_class(rbind(x[1:2, ], x[3, ]), "data.frame")
})
