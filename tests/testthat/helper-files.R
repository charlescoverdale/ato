# The tests read small extracts of the ATO's own files, cut by
# data-raw/test_fixtures.R, and lists of the files in its datasets. A stand-in
# for data.gov.au serves both, so nothing is downloaded: any request for
# something else is an error.
local_ato_files <- function(env = parent.frame()) {
  dir <- local_empty_cache(env)
  httr2::local_mocked_responses(function(req) {
    if (grepl("/package_show\\?id=", req$url)) return(dataset_reply(sub("^.*id=", "", req$url)))
    path <- test_path("fixtures", paste0(cli::hash_md5(req$url), ".xlsx"))
    if (!file.exists(path)) stop("a test tried to download ", req$url)
    file_reply(path)
  }, env = env)
  invisible(dir)
}

dataset_reply <- function(id) {
  files <- all_files()
  files <- files[files$dataset == id, ]
  if (nrow(files) == 0L) return(httr2::response(404L))
  json_reply(list(success = TRUE, result = list(
    name = id, title = id, license_title = "Creative Commons Attribution 2.5 Australia",
    resources = lapply(files$url, function(u) list(name = basename(u), url = u, last_modified = "2020-01-01T00:00:00.000000"))
  )))
}

all_files <- function() utils::read.csv(gzfile(test_path("fixtures", "files.csv.gz")), colClasses = "character")

json_reply <- function(x) {
  httr2::response(200L, headers = "Content-Type: application/json",
                  body = charToRaw(as.character(jsonlite::toJSON(x, auto_unbox = TRUE, null = "null"))))
}
file_reply <- function(path) httr2::response(200L, body = readBin(path, "raw", file.size(path)))

local_empty_cache <- function(env = parent.frame()) {
  dir <- tempfile("ato-")
  dir.create(dir)
  do.call(on.exit, list(bquote(unlink(.(dir), recursive = TRUE)), add = TRUE), envir = env)
  local_options_free(list(ato.cache_dir = dir, ato.base_url = NULL, ato.timeout = NULL), env)
  old <- as.list(.ato_env)
  do.call(on.exit, list(bquote(list2env(.(old), .ato_env)), add = TRUE), envir = env)
  .ato_env$manifest <- list()
  .ato_env$datasets <- list()
  .ato_env$snapshot_date <- NULL
  dir
}

# A small stand-in for withr, to keep the package's list of dependencies short
local_options_free <- function(new, env = parent.frame()) {
  old <- options(new)
  do.call(on.exit, list(bquote(options(.(old))), add = TRUE), envir = env)
}
quiet <- function(x) suppressMessages(x)

# A workbook with one sheet of text, for layouts the ATO does not have yet
sheet_file <- function(rows, sheet = "Table 1", env = parent.frame()) {
  path <- tempfile(fileext = ".xlsx")
  x <- as.data.frame(do.call(rbind, rows))
  writexl::write_xlsx(stats::setNames(list(x), sheet), path, col_names = FALSE)
  do.call(on.exit, list(bquote(unlink(.(path))), add = TRUE), envir = env)
  path
}
