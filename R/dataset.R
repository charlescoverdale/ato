# Datasets in the data.gov.au catalogue. A dataset is one page there, with one
# or more files. The addresses of the files contain random identifiers, so
# they are always looked up.

ATO_CATALOGUE <- "https://data.gov.au/data/organization/australiantaxationoffice"

# The dataset with this name: `id`, `title`, `notes`, `licence`, `modified` and
# `resources`, a data frame with the `name`, `url` and `modified` time of each
# file. Looked up once in a session. The answer is also saved, so that files
# already downloaded can be used while the site is down.
ato_dataset <- function(id) {
  base <- ato_base_url()
  key <- paste(base, id)
  if (!is.null(.ato_env$datasets[[key]])) return(.ato_env$datasets[[key]])

  url <- if (ato_archived()) {
    paste0(base, "/data/dataset/", utils::URLencode(id, reserved = TRUE))
  } else {
    paste0(base, "/data/api/3/action/package_show?id=", utils::URLencode(id, reserved = TRUE))
  }
  saved <- file.path(ato_cache_dir(), ato_cache_name(url))
  got <- ato_perform(url)
  if (got$status == "ok") {
    text <- read_body(got$resp)
    out <- parse_dataset(text, id)
    if (is.null(out)) {
      got <- list(status = "failed", reason = "The catalogue sent something other than a list of files.")
    } else {
      save_text(text, saved)
    }
  }
  if (got$status == "missing") {
    stop_download(c("There is no dataset {.val {id}} on data.gov.au.",
                    "i" = "{.run ato::ato_catalog()} lists the ones there are."), "missing")
  }
  if (got$status == "failed") {
    if (!file.exists(saved)) {
      stop_download(c("Could not look up the dataset {.val {id}}.", "x" = "{got$reason}"), "failed")
    }
    out <- parse_dataset(read_text(saved), id)
    if (is.null(out)) {
      stop_download(c("Could not look up the dataset {.val {id}}, and the list of files saved earlier is damaged.", "x" = "{got$reason}"), "failed")
    }
    cli::cli_warn(c("Could not look up the dataset {.val {id}}. Using the list of files saved on {format(file.mtime(saved), '%Y-%m-%d')}.",
                    "x" = "{got$reason}"))
  }
  if (ato_archived()) out$resources$url <- paste0(sub("/https?://.*$", "/", base), out$resources$url)
  .ato_env$datasets[[key]] <- out
  out
}

# A page saved for when the site is down. It replaces the old copy only once it
# is complete.
save_text <- function(text, path) {
  part <- tempfile("ato_", tmpdir = dirname(path), fileext = ".part")
  con <- file(part, open = "wb")
  writeLines(text, con, useBytes = TRUE)
  close(con)
  if (!file.rename(part, path)) {
    file.copy(part, path, overwrite = TRUE)
    unlink(part)
  }
  invisible(path)
}
read_text <- function(path) paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")

read_body <- function(resp) {
  body <- httr2::resp_body_raw(resp)
  if (length(body) > 2L && identical(body[1:2], as.raw(c(0x1f, 0x8b)))) body <- memDecompress(body, "gzip")
  text <- rawToChar(body[body != as.raw(0)])
  Encoding(text) <- "UTF-8"
  text
}

# The catalogue's answer (JSON) or its page (HTML). NULL if it is neither.
parse_dataset <- function(text, id) {
  if (file_kind(charToRaw(substr(text, 1L, 512L))) == "page") {
    out <- page_dataset(text, id)
    return(if (nrow(out$resources) > 0L) out)
  }
  x <- tryCatch(jsonlite::fromJSON(text, simplifyVector = FALSE), error = function(e) NULL)
  if (!is.list(x) || !isTRUE(x$success)) return(NULL)
  catalogue_entry(x$result)
}

# One dataset as the catalogue describes it.
catalogue_entry <- function(x) {
  text <- function(v) if (is.null(v) || length(v) == 0L) NA_character_ else as.character(v[[1L]])
  files <- x$resources %||% list()
  field <- function(name) vapply(files, function(r) text(r[[name]]), "")
  changed <- field("last_modified")
  changed <- ifelse(is.na(changed), field("created"), changed)
  list(
    id = text(x$name), title = text(x$title), notes = text(x$notes) %||% "",
    licence = text(x$license_title %||% x$license_id), modified = text(x$metadata_modified),
    resources = data.frame(name = field("name"), url = field("url"), modified = changed)
  )
}

# The first file of a dataset whose file name or title matches `pattern`,
# downloaded. Matching the file's own name comes first.
dataset_file <- function(id, pattern, what, title = NULL, kind = c("xlsx", "xls"), url = NULL) {
  set <- ato_dataset(id)
  files <- set$resources
  # `url` picks out one file where several have the same name.
  hit <- if (is.null(url)) grep(pattern, basename(files$url), ignore.case = TRUE, perl = TRUE) else which(files$url == url)
  if (length(hit) == 0L) hit <- grep(pattern, files$name, ignore.case = TRUE, perl = TRUE)
  if (length(hit) == 0L) {
    stop_download(c("The dataset {.val {id}} has no file with {what}.",
                    "i" = "{.code ato_meta(\"{id}\")$resource_urls} lists its files."), "missing")
  }
  hit <- hit[1L]
  ato_file(files$url[hit], title %||% files$name[hit], licence = short_licence(set$licence),
           dataset = id, modified = files$modified[hit], kind = kind)
}

short_licence <- function(x) {
  if (length(x) != 1L || is.na(x)) return(NA_character_)
  x <- sub("^Creative Commons Attribution ", "CC BY ", x)
  sub(" (Australia|International)$", c(" AU", "")[1L + grepl("International$", x)], x)
}
