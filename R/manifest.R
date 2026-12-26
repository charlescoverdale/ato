# The session manifest: which files were used, exactly.

# Called by ato_file() each time a data function reads a file.
ato_manifest_add <- function(file) {
  .ato_env$manifest[[file$url]] <- data.frame(
    url = file$url, title = file$title, publisher = file$publisher,
    resource_id = resource_id(file$url), package_id = file$dataset, licence = file$licence, sha256 = file$sha256,
    size_bytes = file.size(file$path),
    retrieved = format(file$retrieved, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    snapshot_date = ato_snapshot_str(),
    r_version = as.character(getRversion()),
    ato_version = as.character(utils::packageVersion("ato"))
  )
  invisible(NULL)
}

# The identifier data.gov.au gives a file, which is part of its address.
resource_id <- function(url) {
  m <- regmatches(url, regexec("/resource/([0-9a-f-]{36})/", url))[[1L]]
  if (length(m) == 2L) m[2L] else NA_character_
}

#' The files used in this session
#'
#' Every file that a function of this package has read since R was started, or
#' since [ato_manifest_clear()]. A file read several times is listed once.
#'
#' The ATO corrects files after publication and overwrites some of them each
#' quarter or year, so an address alone does not say which data were used. The
#' SHA-256 digest does: two files with the same digest are the same file. Keep
#' the files themselves if you will need them again: [ato_cache_info()] says
#' where they are.
#'
#' @param format `"df"` for a data frame (the default), `"yaml"` or `"json"`
#'   for text. JSON needs the jsonlite package.
#' @return One row or entry per file: `url`, `title`, `publisher`,
#'   `resource_id` and `package_id` (the identifiers of the file and its
#'   dataset on data.gov.au), `licence`, `sha256`, `size_bytes`, `retrieved`
#'   (when it was downloaded, in UTC), `snapshot_date` (see [ato_snapshot()]),
#'   `r_version` and `ato_version`.
#' @family reproducibility
#' @export
#' @examples
#' ato_manifest()
ato_manifest <- function(format = c("df", "yaml", "json")) {
  format <- match.arg(format)
  rows <- .ato_env$manifest
  if (length(rows) == 0L) {
    df <- data.frame(url = character(), title = character(), publisher = character(),
                     resource_id = character(), package_id = character(), licence = character(),
                     sha256 = character(), size_bytes = numeric(), retrieved = character(),
                     snapshot_date = character(), r_version = character(), ato_version = character())
  } else {
    df <- do.call(rbind, unname(rows))
  }
  switch(format,
    df = df,
    yaml = ato_to_yaml(df),
    json = {
      need_package("jsonlite", "The JSON form")
      as.character(jsonlite::toJSON(df, pretty = TRUE, na = "null", digits = NA))
    }
  )
}

#' Forget the files used so far
#'
#' Empties [ato_manifest()]. Downloaded files stay where they are: to delete
#' those, use [ato_clear_cache()].
#'
#' @return `NULL`, invisibly.
#' @family reproducibility
#' @export
#' @examples
#' ato_manifest_clear()
ato_manifest_clear <- function() {
  .ato_env$manifest <- list()
  invisible(NULL)
}

#' Save the session manifest
#'
#' @param path The file to write. It is replaced if it exists.
#' @param format `"csv"`, `"yaml"` or `"json"`, or `"auto"` (the default) to go
#'   by the end of the file name.
#' @return The full path of the file, invisibly.
#' @family reproducibility
#' @export
#' @examples
#' path <- tempfile(fileext = ".csv")
#' ato_manifest_write(path)
#' unlink(path)
ato_manifest_write <- function(path, format = c("auto", "csv", "yaml", "json")) {
  format <- match.arg(format)
  if (format == "auto") {
    ext <- tolower(tools::file_ext(path))
    format <- switch(ext, csv = "csv", yaml = , yml = "yaml", json = "json", {
      cli::cli_abort(c("Cannot tell the format from {.file {basename(path)}}.",
                       "i" = "End the name in .csv, .yaml or .json, or use {.arg format}."), call = NULL)
    })
  }
  if (format == "csv") {
    utils::write.csv(ato_manifest(), path, row.names = FALSE, na = "")
  } else {
    writeLines(ato_manifest(format), path, useBytes = TRUE)
  }
  invisible(normalizePath(path))
}

# Text goes in double quotes, with quotes and backslashes escaped, which is
# valid YAML whatever it contains.
ato_to_yaml <- function(df) {
  if (nrow(df) == 0L) return("[]")
  value <- function(v) {
    if (is.na(v)) return("null")
    if (is.numeric(v)) return(format(v, scientific = FALSE, trim = TRUE))
    paste0("\"", gsub("([\"\\\\])", "\\\\\\1", v), "\"")
  }
  entry <- vapply(seq_len(nrow(df)), function(i) {
    lines <- paste0(names(df), ": ", vapply(df, function(column) value(column[i]), ""))
    paste0(rep(c("- ", "  "), c(1L, length(lines) - 1L)), lines, collapse = "\n")
  }, "")
  paste(entry, collapse = "\n")
}

need_package <- function(package, what) {
  if (!requireNamespace(package, quietly = TRUE)) {
    cli::cli_abort("{what} needs the {.pkg {package}} package.", call = NULL)
  }
}

#' SHA-256 digest of a file
#'
#' @param file Path of a file.
#' @return The digest as 64 characters, or `NA` if there is no such file.
#' @family reproducibility
#' @export
#' @examples
#' path <- tempfile()
#' writeBin(charToRaw("abc"), path)
#' ato_sha256(path)
#' unlink(path)
ato_sha256 <- function(file) {
  if (!is.character(file) || length(file) != 1L || is.na(file)) {
    cli::cli_abort("{.arg file} must be the path of one file.", call = NULL)
  }
  if (!file.exists(file)) return(NA_character_)
  cli::hash_file_sha256(file)
}
