#' Cite a table or a file
#'
#' @param x A table from this package, or the address of a file or page.
#' @param style `"text"` (the default), `"bibtex"` or `"apa"`.
#' @param doi The DOI of a copy you have deposited, for example with
#'   [ato_deposit_zenodo()]. Leave it out if there is none.
#'
#' @return Text. For a table it gives the day the file was downloaded, the
#'   start of its SHA-256 digest, and the date set with [ato_snapshot()] if
#'   any. For an address it gives today's date as the day of access. A table
#'   made from several files is cited with the address of the first and the
#'   number of files. [ato_manifest()] lists them all.
#' @family reproducibility
#' @export
#' @examples
#' ato_cite(ato_crosswalk("budget"))
#' ato_cite("https://data.gov.au/data/dataset/taxation-statistics-2023-24", style = "apa")
ato_cite <- function(x, style = c("text", "bibtex", "apa"), doi = NULL) {
  style <- match.arg(style)
  if (inherits(x, "ato_tbl") && !is.null(attr(x, "ato_source"))) {
    src <- attr(x, "ato_source")
    title <- attr(x, "ato_title")
    licence <- attr(x, "ato_licence")
    date <- max(as.Date(attr(x, "ato_retrieved")))
    author <- attr(x, "ato_publisher") %||% "Australian Taxation Office"
    sha <- attr(x, "ato_sha256")
    snap <- attr(x, "ato_snapshot_date")
    if (length(src) > 1L) {
      title <- paste0(title, " (from ", length(src), " files)")
      src <- src[1L]
      sha <- NA_character_
    }
  } else if (is.character(x) && length(x) == 1L && grepl("^https?://", x)) {
    src <- x
    title <- sub("^https?://[^/]*/*", "", sub("/+$", "", x))
    title <- if (nzchar(title)) basename(title) else x
    licence <- NULL
    date <- Sys.Date()
    sha <- snap <- NA_character_
    host <- sub("^https?://([^/]+).*$", "\\1", x)
    author <- if (grepl("treasury|budget", host)) "The Treasury" else if (grepl("abs.gov.au", host)) {
      "Australian Bureau of Statistics"
    } else if (grepl("ato.gov.au|data.gov.au", host)) "Australian Taxation Office" else host
  } else {
    cli::cli_abort(c("{.arg x} must be a table from this package or a web address.",
                     "i" = "Joining, sorting or selecting columns drops the source. Cite the original table."),
                   call = NULL)
  }
  if (!is.null(doi) && !(is.character(doi) && length(doi) == 1L && grepl("^10\\.[0-9]{4,}/[^[:space:]]+$", doi))) {
    cli::cli_abort("{.arg doi} must look like {.val 10.5281/zenodo.1234567}, without the address in front.",
                   call = NULL)
  }
  day <- format(date, "%Y-%m-%d")
  sha <- if (length(sha) == 1L && !is.na(sha)) paste0("SHA-256 ", substr(sha, 1L, 16L))
  snap <- if (length(snap) == 1L && !is.na(snap)) paste("Snapshot", snap)
  licence <- if (length(licence) == 1L && !is.na(licence)) paste("Licensed under", licence)

  switch(style,
    text = paste0(paste(c(
      author, title, sprintf("Retrieved %s from %s", day, src), licence, snap, sha,
      if (!is.null(doi)) paste0("https://doi.org/", doi)
    ), collapse = ". "), "."),
    # The files carry no year of publication.
    apa = paste0(
      author, ". (n.d.). ", title, " [Data set]. Retrieved ", format(date, "%Y-%m-%d"), ", from ", src,
      if (!is.null(doi)) paste0(". https://doi.org/", doi)
    ),
    bibtex = {
      field <- c(author = sprintf("{%s}", author), title = sprintf("{%s}", bibtex_text(title)),
                 note = paste(c(paste("Retrieved", day), licence, snap, sha), collapse = "; "),
                 url = src, urldate = day, doi = doi)
      key <- paste0("ato_", snake_case(title), "_", gsub("-", "", day))
      paste0("@misc{", key, ",\n", paste0("  ", names(field), " = {", field, "}", collapse = ",\n"), "\n}")
    }
  )
}

bibtex_text <- function(x) gsub("([&%$#_])", "\\\\\\1", x)
