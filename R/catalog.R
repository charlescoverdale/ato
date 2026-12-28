# The catalogue of data.gov.au. A dataset is one page there, with one or more
# files. The addresses of the files contain random identifiers, so they are
# always looked up.

# The dataset `id`: a list of `id`, `title` and `files`, a data frame with the
# `name`, `file`, `modified` and `url` of each file. Looked up once in a session.
ato_dataset <- function(id) {
  if (!is.null(.ato_env$datasets[[id]])) return(.ato_env$datasets[[id]])
  # A web page with no files in it is a message that the site is down.
  is_dataset <- function(path) {
    x <- read_dataset(path)
    !is.null(x) && (file_kind(path) == "json" || nrow(x$files) > 0L)
  }
  path <- get_file(paste0(SITE, "/data/api/3/action/package_show?id=", id), paste0("dataset \"", id, "\""),
                   is_dataset, stale = TRUE,
                   # The Archive has the site's pages but not its service.
                   archived = paste0(SITE, "/data/dataset/", id))
  out <- c(list(id = id), read_dataset(path))
  .ato_env$datasets[[id]] <- out
  out
}

# A dataset from the service's reply (JSON) or from the site's page. NULL if the
# file is neither.
read_dataset <- function(path) {
  kind <- file_kind(path)
  if (kind == "page") return(read_page(read_text(path)))
  if (kind != "json") return(NULL)
  x <- read_json(path)
  if (is.null(x)) NULL else catalogue_entry(x)
}

read_text <- function(path) {
  text <- readBin(path, "raw", file.size(path))
  text <- rawToChar(text[text != as.raw(0)])
  Encoding(text) <- "UTF-8"
  text
}

read_json <- function(path) {
  # Outside tryCatch(), which must hide nothing but text that is not JSON.
  text <- read_text(path)
  x <- tryCatch(jsonlite::fromJSON(text, simplifyVector = FALSE), error = function(e) NULL)
  if (is.list(x) && isTRUE(x$success)) x$result
}

# One dataset as the service describes it.
catalogue_entry <- function(x) {
  text <- function(v) if (is.null(v) || length(v) == 0L) NA_character_ else as.character(v[[1L]])
  files <- x$resources %||% list()
  field <- function(name) vapply(files, function(f) text(f[[name]]), "")
  changed <- field("last_modified")
  changed <- ifelse(is.na(changed), field("created"), changed)
  list(title = text(x$title), files = file_table(field("name"), field("url"), changed))
}

file_table <- function(name, url, modified) {
  data.frame(name = as.character(name), file = basename(as.character(url)), modified = substr(as.character(modified), 1L, 19L),
             url = as.character(url))
}

# One dataset from its page. The site has changed its layout over the years,
# so this relies on two things that all the Archive's copies share: each file is
# an <li class="resource-item">, and its address contains "/download/".
read_page <- function(html) {
  first <- function(x, pattern) {
    hit <- regmatches(x, regexec(paste0("(?s)", pattern), x, perl = TRUE))[[1L]]
    if (length(hit) < 2L) NA_character_ else plain_text(hit[2L])
  }
  items <- strsplit(html, "<li class=\"resource-item\"", fixed = TRUE)[[1L]][-1L]
  url <- vapply(items, first, "", "(/data/dataset/[^\"'<> ]*/download/[^\"'<> ?]+)", USE.NAMES = FALSE)
  name <- vapply(items, first, "", "class=\"resource-name\"[^>]*>(.*?)</a>", USE.NAMES = FALSE)
  other <- vapply(items, first, "", "class=\"heading\"[^>]*title=\"([^\"]*)\"", USE.NAMES = FALSE)
  name <- ifelse(is.na(name), ifelse(is.na(other), basename(url), other), name)
  has <- !is.na(url)
  title <- sub("( - Dataset)? - data\\.gov\\.au$", "", first(html, "<title>(.*?)</title>"), ignore.case = TRUE)
  # rep(), because paste0() of one text and none gives one.
  list(title = title, files = file_table(name[has], paste0(rep(SITE, sum(has)), url[has]), rep(NA_character_, sum(has))))
}

# Text out of a piece of HTML.
plain_text <- function(x) {
  x <- gsub("<[^>]+>", " ", x)
  for (code in list(c("&amp;", "&"), c("&#39;", "'"), c("&#34;", "\""), c("&quot;", "\""), c("&nbsp;", " "))) {
    x <- gsub(code[1L], code[2L], x, fixed = TRUE)
  }
  trimws(gsub("[[:space:]]+", " ", x))
}

# Download one file of a dataset: one row of its `files`. The path of the file.
dataset_file <- function(file, what, is_right = is_workbook) {
  path <- file.path(cache_dir(), paste0("ato_", cli::hash_md5(file$url)))
  # The catalogue gives times in UTC.
  changed <- as.POSIXct(file$modified, format = "%Y-%m-%dT%H:%M:%S", tz = "UTC")
  stale <- file.exists(path) && !is.na(changed) && changed > file.mtime(path)
  if (!file.exists(path) || stale) cli::cli_inform(c("i" = "Downloading {what}."))
  get_file(file$url, what, is_right, stale = stale)
}

#' The ATO's datasets on data.gov.au, and the files in each
#'
#' Finds the names that [ato_download()] needs.
#'
#' @param q Words to look for in the names and descriptions of the ATO's
#'   datasets, whatever the case. A dataset must have all of them. `NULL` (the
#'   default) gives every dataset.
#' @param dataset The name of one dataset, to list its files instead.
#' @return For the datasets, a data frame with one row for each: `id` (the name to
#'   use), `title`, `notes` (the first 200 characters of the description),
#'   `licence`, `n_resources` (how many files it has) and `modified` (when its
#'   entry last changed). For the files of one dataset: `name`, `file` (the
#'   file's own name), `modified` and `url`. Times are in UTC.
#' @source [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#'   While that site is down, the files of a dataset can be read from the
#'   Internet Archive, but the list of datasets cannot.
#' @family downloads
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(ato_catalog("superannuation")[, c("id", "title")])
#' try(head(ato_catalog(dataset = "taxation-statistics-2023-24")[, c("name", "file")]))
#' options(op)
#' }
ato_catalog <- function(q = NULL, dataset = NULL) {
  if (!is.null(dataset)) {
    if (!is.null(q)) cli::cli_abort("Give {.arg q} or {.arg dataset}, not both.", call = NULL)
    return(ato_dataset(check_dataset(dataset, "dataset"))$files)
  }
  if (!is.null(q)) words <- unlist(strsplit(check_words(q, "q", "superannuation"), "[[:space:]]+"))

  # `fq` limits the list to the ATO. It has some 40 datasets.
  url <- paste0(SITE, "/data/api/3/action/package_search?fq=organization:australiantaxationoffice&rows=1000")
  is_list <- function(path) {
    x <- if (file_kind(path) == "json") read_json(path)
    length(x$results) > 0L && length(x$results) == x$count
  }
  path <- get_file(url, "the list of the ATO's datasets", is_list, stale = TRUE, archived = NULL)
  found <- read_json(path)$results
  field <- function(...) {
    vapply(found, function(x) {
      for (name in c(...)) if (length(x[[name]]) > 0L) return(as.character(x[[name]][[1L]]))
      NA_character_
    }, "")
  }
  out <- data.frame(id = field("name"), title = field("title"), notes = field("notes"),
                    licence = field("license_title", "license_id"),
                    n_resources = vapply(found, function(x) length(x$resources), 1L),
                    modified = substr(field("metadata_modified"), 1L, 19L))
  out <- out[order(out$id), ]
  if (!is.null(q)) {
    text <- tolower(paste(out$id, out$title, out$notes))
    out <- out[Reduce(`&`, lapply(words, grepl, x = text, fixed = TRUE)), ]
    if (nrow(out) == 0L) cli::cli_warn("No dataset of the ATO has {.val {q}} in its name or description.")
  }
  out$notes <- substr(out$notes, 1L, 200L)
  rownames(out) <- NULL
  out
}

#' Download any of the ATO's files
#'
#' For the tables that have no function of their own. A release of Taxation
#' Statistics has about a hundred files: superannuation funds, partnerships,
#' trusts, capital gains, goods and services tax, fringe benefits tax and more.
#'
#' The ATO's tables come in two layouts, and the package tells them apart. A
#' table with groups down the side and items across the top is returned with
#' one column per item. A table with years across the top is returned with
#' one row per item and year, in the columns described in [ato_individuals()].
#' Not every sheet has one of these layouts: look at the result before you use
#' it, and use `parse = "raw"` if it is not right.
#'
#' @param id The name of a dataset, such as `"taxation-statistics-2023-24"`.
#'   [ato_catalog()] lists them.
#' @param pattern Text that picks out one file of the dataset by its name, such
#'   as `"company04"`. A regular expression, whatever the case. It can be left
#'   out if the dataset has one file. `ato_catalog(dataset = id)` lists the
#'   files. If several match, you get an error that names them.
#' @param parse `"auto"` (the default) to read the file as a table, `"raw"` for
#'   the cells of a sheet or CSV file as text, with nothing interpreted, or
#'   `"none"` for the path of the downloaded file, whatever it is.
#' @param sheet The sheet to read: its name, the end of its name such as
#'   `"3A"`, or its number. `NULL` (the default) takes the first sheet that is
#'   not notes, and a message says which if there are more.
#' @return A data frame, or a path for `parse = "none"`.
#' @source [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family downloads
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   # How many self-managed superannuation funds lodged a return?
#'   funds <- ato_download("taxation-statistics-2023-24", "fund02", sheet = "2A")
#'   tail(funds[funds$item == "Self managed super funds", c("year", "value")])
#' })
#' options(op)
#' }
ato_download <- function(id, pattern = NULL, parse = c("auto", "raw", "none"), sheet = NULL) {
  id <- check_dataset(id, "id")
  parse <- check_choice(parse, c("auto", "raw", "none"), "parse")
  if (!is.null(pattern)) {
    good <- is.character(pattern) && length(pattern) == 1L && !is.na(pattern) && nzchar(pattern) &&
      !inherits(try(suppressWarnings(grepl(pattern, "", perl = TRUE)), silent = TRUE), "try-error")
    if (!good) cli::cli_abort("{.arg pattern} must be one regular expression, such as {.val company04}.", call = NULL)
  }
  files <- ato_dataset(id)$files
  if (nrow(files) == 0L) {
    cli::cli_abort("The dataset {.val {id}} has no files.", class = c("ato_not_found", "ato_download_error"), call = NULL)
  }
  hit <- seq_len(nrow(files))
  if (!is.null(pattern)) {
    hit <- grep(pattern, files$file, ignore.case = TRUE, perl = TRUE)
    if (length(hit) == 0L) hit <- grep(pattern, files$name, ignore.case = TRUE, perl = TRUE)
  }
  if (length(hit) == 0L) {
    cli::cli_abort(c("The dataset {.val {id}} has no file that matches {.val {pattern}}.",
                     "i" = "{.code ato_catalog(dataset = \"{id}\")} lists its files."),
                   class = c("ato_not_found", "ato_download_error"), call = NULL)
  }
  if (length(hit) > 1L) {
    cli::cli_abort(c("{length(hit)} files of the dataset {.val {id}} {if (is.null(pattern)) 'could be meant' else 'match'}. Pick one with {.arg pattern}.",
                     "i" = "They are {.file {cli::cli_vec(files$file[hit], list('vec-trunc' = 8))}}.",
                     "i" = "{.code ato_catalog(dataset = \"{id}\")} lists all its files."), call = NULL)
  }
  file <- files[hit, ]
  any_file <- function(path) !file_kind(path) %in% c("page", "damaged")
  path <- dataset_file(file, file$file, if (grepl("\\.xlsx?$", file$file, ignore.case = TRUE)) is_workbook else any_file)
  if (parse == "none") return(path)

  kind <- file_kind(path)
  if (kind == "text") {
    return(with_source(read_csv(path, raw = parse == "raw"), file$url))
  }
  if (kind != "workbook") {
    cli::cli_abort(c("{.file {file$file}} is not a workbook or a CSV file, so it cannot be read as a table.",
                     "i" = "{.code parse = \"none\"} gives the path of the file."), call = NULL)
  }
  sheet <- one_sheet(path, sheet)
  cells <- sheet_text(path, sheet)
  if (parse == "raw") return(with_source(cells, file$url))
  read <- if (has_years_across(cells)) read_by_year else read_wide
  df <- tryCatch(read(cells, sheet, file$file), ato_layout = function(e) {
    cli::cli_abort(c("Could not make a table of the sheet {.val {sheet}} of {.file {file$file}}.",
                     "x" = strsplit(conditionMessage(e), "\n", fixed = TRUE)[[1L]][2L],
                     "i" = "{.code parse = \"raw\"} gives its cells as they are, and {.code parse = \"none\"} the file."),
                   class = "ato_layout", call = NULL)
  })
  with_source(df, file$url)
}

# The sheet that the user asked for, or the first with data in it.
one_sheet <- function(path, sheet) {
  sheets <- readxl::excel_sheets(path)
  if (is.null(sheet)) {
    data <- data_sheets(path)
    if (length(data) > 1L) {
      cli::cli_inform(c("i" = "Reading the sheet {.val {data[1L]}}. {cli::qty(length(data) - 1L)}The file also has {.val {data[-1L]}}: pick one with {.arg sheet}."))
    }
    return(data[1L])
  }
  if (is.numeric(sheet) && length(sheet) == 1L && sheet %in% seq_along(sheets)) return(sheets[sheet])
  if (is.character(sheet) && length(sheet) == 1L && !is.na(sheet) && nzchar(sheet)) {
    exact <- which(tolower(sheets) == tolower(sheet))
    if (length(exact) == 1L) return(sheets[exact])
    ends <- sheets[endsWith(tolower(trimws(sheets)), tolower(sheet))]
    if (length(ends) == 1L) return(ends)
  }
  cli::cli_abort(c("{.arg sheet} must be the name, the end of the name or the number of one sheet, not {.val {sheet}}.",
                   "i" = "The file has {.val {sheets}}."), call = NULL)
}

# The address of the file, or files, that a table was made from.
with_source <- function(df, url) {
  rownames(df) <- NULL
  attr(df, "source") <- unique(url)
  df
}
