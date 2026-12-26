#' Label a session with a date
#'
#' Records a date that is then written into the header of every table, into
#' [ato_manifest()] and into [ato_cite()]. Use it to say which edition of the
#' data an analysis is meant to be based on.
#'
#' It is only a label. It does not fetch the data as they were on that date:
#' the ATO does not publish old versions of its files. To be able to repeat an
#' analysis, keep the files (see [ato_cache_info()]) and the manifest.
#'
#' @param date A date, or text such as `"2026-04-24"`. `NULL` removes it. Leave
#'   it out to see the date set.
#' @return The date, or `NULL` if there is none. Invisibly when setting it.
#' @family reproducibility
#' @export
#' @examples
#' ato_snapshot("2026-04-24")
#' ato_snapshot()
#' ato_snapshot(NULL)
ato_snapshot <- function(date) {
  if (missing(date)) return(.ato_env$snapshot_date)
  .ato_env$snapshot_date <- one_date(date, "date")
  invisible(.ato_env$snapshot_date)
}

one_date <- function(x, arg) {
  if (is.null(x)) return(NULL)
  out <- if (inherits(x, "Date")) x else if (is.character(x)) as.Date(x, format = "%Y-%m-%d")
  if (length(out) != 1L || is.na(out)) {
    cli::cli_abort("{.arg {arg}} must be one date, such as {.val 2026-04-24}.", call = NULL)
  }
  out
}

ato_snapshot_str <- function() {
  if (is.null(.ato_env$snapshot_date)) NA_character_ else format(.ato_env$snapshot_date, "%Y-%m-%d")
}
