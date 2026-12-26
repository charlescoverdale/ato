# The catalogue, and any file in it.

#' The ATO's datasets on data.gov.au
#'
#' @param q Words to search for. `NULL` (the default) gives all of them.
#' @return A data frame with one row per dataset: `id` (for [ato_meta()] and
#'   [ato_download()]), `title`, `notes` (the first 200 characters of the
#'   description), `licence`, `n_resources` (how many files) and `modified`.
#'   The site's search can lag behind: a dataset that is missing here may
#'   still open with [ato_meta()].
#' @source [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family catalogue
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(ato_catalog("superannuation")[, c("id", "title")])
#' options(op)
#' }
ato_catalog <- function(q = NULL) {
  if (!is.null(q) && (!is.character(q) || length(q) != 1L || is.na(q) || !nzchar(trimws(q)))) {
    cli::cli_abort("{.arg q} must be some words to search for.", call = NULL)
  }
  if (ato_archived()) {
    stop_download(c("The Internet Archive's copy of data.gov.au cannot be searched.",
                    "i" = "{.fn ato_meta} and the data functions work, if you know the name of the dataset."), "missing")
  }
  step <- 100L
  found <- list()
  repeat {
    # `fq` limits the search to the ATO, whatever the words are.
    url <- paste0(ato_base_url(), "/data/api/3/action/package_search?fq=organization:australiantaxationoffice&rows=", step,
                  "&start=", length(found), if (!is.null(q)) paste0("&q=", utils::URLencode(q, reserved = TRUE)))
    got <- ato_perform(url)
    if (got$status != "ok") stop_download(c("Could not get the list of datasets.", "x" = "{got$reason}"), "failed")
    x <- tryCatch(jsonlite::fromJSON(read_body(got$resp), simplifyVector = FALSE), error = function(e) NULL)
    if (!is.list(x) || !isTRUE(x$success)) {
      stop_download("The catalogue sent something other than a list of datasets.", "failed")
    }
    found <- c(found, x$result$results)
    if (length(x$result$results) == 0L || length(found) >= x$result$count) break
  }
  sets <- lapply(found, catalogue_entry)
  field <- function(name) vapply(sets, function(s) s[[name]], "")
  df <- data.frame(id = field("id"), title = field("title"), notes = substr(field("notes"), 1L, 200L),
                   licence = vapply(sets, function(s) short_licence(s$licence), ""),
                   n_resources = vapply(sets, function(s) nrow(s$resources), 1L), modified = field("modified"))
  if (nrow(df) == 0L) cli::cli_warn("No dataset of the ATO matches {.val {q}}.")
  df <- df[order(df$id), ]
  new_ato_tbl(df, list(url = ATO_CATALOGUE, licence = NA_character_, publisher = "Australian Taxation Office",
                       retrieved = Sys.time(), sha256 = NA_character_), "The ATO's datasets on data.gov.au")
}

#' One dataset: what it is and which files it has
#'
#' @param x The name of a dataset, such as `"taxation-statistics-2023-24"` (see
#'   [ato_catalog()]), or a table from this package.
#' @return A list: `id`, `title`, `notes`, `licence`, `metadata_modified` (when
#'   the entry last changed), `n_resources`, `resource_urls` (the addresses of
#'   the files) and `files`, a data frame with their names, addresses and when
#'   each was last changed.
#' @family catalogue
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(head(ato_meta("taxation-statistics-2023-24")$files$name))
#' options(op)
#' }
ato_meta <- function(x) {
  if (inherits(x, "ato_tbl")) {
    id <- attr(x, "ato_dataset")
    if (is.null(id) || is.na(id)) {
      cli::cli_abort("This table does not come from one dataset on data.gov.au.", call = NULL)
    }
  } else {
    id <- dataset_id(x, "x")
  }
  set <- ato_dataset(id)
  list(id = set$id, title = set$title, notes = set$notes, licence = set$licence, metadata_modified = set$modified,
       n_resources = nrow(set$resources), resource_urls = set$resources$url, files = set$resources)
}

dataset_id <- function(x, arg) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    cli::cli_abort("{.arg {arg}} must be the name of a dataset, such as {.val taxation-statistics-2023-24}.", call = NULL)
  }
  if (grepl("^https?://", x)) {
    name <- regmatches(x, regexec("/dataset/([^/?#]+)", x))[[1L]]
    if (length(name) == 2L) return(name[2L])
    cli::cli_abort(c("{.arg {arg}} must be the name of a dataset, not the address of a page or file.",
                     "i" = "It is the last part of the address of the dataset's page on data.gov.au."), call = NULL)
  }
  x
}

#' Download any of the ATO's files
#'
#' For the tables that have no function of their own. Taxation Statistics has
#' about a hundred files a year, on partnerships, trusts, capital gains, rental
#' property and more.
#'
#' The ATO's tables come in two layouts, and the package tells them apart. A
#' table with groups down the side and items across the top is returned as it
#' is, with one column per item. A table with years across the top is returned
#' with one row per item and year.
#'
#' @param id The name of a dataset, such as `"taxation-statistics-2023-24"`.
#'   See [ato_catalog()].
#' @param pattern A regular expression to look for in the names of the
#'   dataset's files, whatever the case. `NULL` (the default) takes the first
#'   file. `ato_meta(id)$files` lists them.
#' @param parse `"auto"` (the default) to read the file as a table, `"raw"` for
#'   the cells of a sheet or CSV file as text, with nothing interpreted, or
#'   `"none"` for the path of the downloaded file. `"xlsx"` and `"csv"` are the
#'   same as `"auto"`.
#' @param sheet The sheet to read: its name, the end of its name such as
#'   `"3A"`, or its number. `NULL` (the default) takes the first sheet of data,
#'   leaving out notes and indexes.
#' @return A data frame, or a path for `parse = "none"`.
#' @family catalogue
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   trusts <- ato_download("taxation-statistics-2023-24", "trusts04")
#'   head(trusts[, 1:4])
#' })
#' options(op)
#' }
ato_download <- function(id, pattern = NULL, parse = c("auto", "raw", "none", "xlsx", "csv"), sheet = NULL) {
  parse <- match.arg(parse)
  if (parse %in% c("xlsx", "csv")) parse <- "auto"
  id <- dataset_id(id, "id")
  if (!is.null(pattern) && (!is.character(pattern) || length(pattern) != 1L || is.na(pattern))) {
    cli::cli_abort("{.arg pattern} must be one regular expression.", call = NULL)
  }
  set <- ato_dataset(id)
  if (nrow(set$resources) == 0L) stop_download("The dataset {.val {id}} has no files.", "missing")
  hit <- if (is.null(pattern)) 1L else {
    look <- function(x) grep(pattern, x, ignore.case = TRUE, perl = TRUE)
    first <- look(basename(set$resources$url))
    if (length(first) > 0L) first else look(set$resources$name)
  }
  if (length(hit) == 0L) {
    stop_download(c("The dataset {.val {id}} has no file that matches {.val {pattern}}.",
                    "i" = "{.code ato_meta(\"{id}\")$files} lists its files."), "missing")
  }
  if (length(hit) > 1L) {
    others <- basename(set$resources$url[hit[-1L]])
    cli::cli_inform(c("i" = "{length(hit)} files match {.val {pattern}}. Taking the first, {.file {basename(set$resources$url[hit[1L]])}}.",
                      " " = "Others: {.file {others}}."))
  }
  hit <- hit[1L]
  file <- ato_file(set$resources$url[hit], paste0(set$title, ": ", set$resources$name[hit]),
                   licence = short_licence(set$licence), dataset = set$id, modified = set$resources$modified[hit],
                   kind = if (parse == "none") c("xlsx", "xls", "text", "pdf") else c("xlsx", "xls", "text"))
  if (parse == "none") return(file$path)

  if (file_kind(readBin(file$path, "raw", 512L)) == "text") {
    df <- utils::read.csv(file$path, colClasses = if (parse == "raw") "character" else NA, check.names = FALSE,
                          fileEncoding = "UTF-8-BOM", na.strings = c("", "NA"))
    return(new_ato_tbl(df, file, file$title))
  }
  name <- one_sheet(file$path, sheet)
  title <- paste0(file$title, ", ", name)
  if (parse == "raw") return(new_ato_tbl(sheet_text(file$path, name), file, title))
  df <- tryCatch(if (has_years_across(file$path, name)) read_by_year(file, name) else read_wide(file, name),
                 ato_layout = function(e) {
                   cli::cli_abort(c("Could not make a table of the sheet {.val {name}}.", "x" = first_line(conditionMessage(e)),
                                    "i" = "Use {.code parse = \"raw\"} for its cells as they are, or {.code parse = \"none\"} for the file."),
                                  class = "ato_layout", call = NULL)
                 })
  new_ato_tbl(df, file, title)
}

one_sheet <- function(path, sheet) {
  sheets <- readxl::excel_sheets(path)
  if (is.numeric(sheet) && length(sheet) == 1L && sheet %in% seq_along(sheets)) return(sheets[sheet])
  if (is.null(sheet)) {
    data <- data_sheets(path)
    return(if (length(data) > 0L) data[1L] else sheets[1L])
  }
  if (is.character(sheet) && length(sheet) == 1L && !is.na(sheet)) {
    exact <- match(tolower(sheet), tolower(sheets))
    if (!is.na(exact)) return(sheets[exact])
    ends <- sheets[endsWith(tolower(sheets), tolower(sheet))]
    if (length(ends) == 1L) return(ends)
  }
  cli::cli_abort(c("There is no sheet {.val {sheet}} in this file.", "i" = "It has {.val {sheets}}."), call = NULL)
}

# Do the column headings hold income years?
has_years_across <- function(path, sheet) {
  x <- sheet_text(path, sheet)
  top <- header_row(x)
  if (is.na(top)) return(FALSE)
  sum(!is.na(income_year(unlist(x[top, ], use.names = FALSE)))) >= 2L
}
