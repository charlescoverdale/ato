# Income years and releases of Taxation Statistics.

# "2023-24" from "2023-24", "2023/24", "2023-2024" or 2023 (the year it
# starts in). "latest" stays as it is.
ato_year <- function(year, arg = "year") {
  if (is.character(year) && length(year) == 1L && identical(tolower(year), "latest")) return("latest")
  bad <- function(x) {
    cli::cli_abort(c("{.arg {arg}} must be income years such as {.val 2023-24}, not {.val {x}}.",
                     "i" = "A number is the year an income year starts in: 2023 is 2023-24."), call = NULL)
  }
  if (length(year) == 0L || anyNA(year) || !(is.numeric(year) || is.character(year))) bad(year)
  out <- vapply(trimws(as.character(year)), function(y) {
    m <- regmatches(y, regexec("^([0-9]{4})(?:[-/\u2013. ]([0-9]{2}|[0-9]{4}))?$", y, perl = TRUE))[[1L]]
    if (length(m) == 0L) bad(y)
    start <- as.integer(m[2L])
    if (start < 1900L || start > 2100L) bad(y)
    if (nzchar(m[3L]) && as.integer(m[3L]) %% 100L != (start + 1L) %% 100L) bad(y)
    sprintf("%d-%02d", start, (start + 1L) %% 100L)
  }, "", USE.NAMES = FALSE)
  unique(out)
}

year_start <- function(year) as.integer(substr(year, 1L, 4L))

# A release of Taxation Statistics: its year and its entry in the catalogue.
# "latest" tries each year from the newest that could be out, since the
# catalogue's search is often out of date.
taxstats_release <- function(year) {
  id <- function(y) paste0("taxation-statistics-", y)
  if (!identical(year, "latest")) {
    set <- tryCatch(ato_dataset(id(year)), ato_not_found = function(e) {
      cli::cli_abort(c("There is no {year} release of Taxation Statistics on data.gov.au.",
                       "i" = "They come out about two years after the income year ends. {.code year = \"latest\"} finds the newest."),
                     class = "ato_not_found", call = NULL)
    })
    return(list(year = year, dataset = set))
  }
  newest <- as.integer(format(Sys.Date(), "%Y")) - 2L
  for (start in seq(newest, newest - 4L)) {
    y <- sprintf("%d-%02d", start, (start + 1L) %% 100L)
    set <- tryCatch(ato_dataset(id(y)), ato_not_found = function(e) NULL)
    if (!is.null(set)) return(list(year = y, dataset = set))
  }
  cli::cli_abort(c("Found no recent release of Taxation Statistics on data.gov.au.",
                   "i" = "The ATO may have renamed them. Try a year, such as {.code year = \"2023-24\"}, and see {.url {ATO_CATALOGUE}}."),
                 class = "ato_not_found", call = NULL)
}

# Run `one` for each year and stack the results, with the income year in the
# first column. The ATO renames, adds and drops columns, so the result has
# every column that any of the years has, with NA where a year lacks it.
over_years <- function(year, one, what) {
  year <- sort(ato_year(year))
  parts <- lapply(year, one)
  parts <- lapply(parts, function(part) {
    if (!"year" %in% names(part)) {
      part <- keep_source(cbind(year = rep(attr(part, "ato_year") %||% NA_character_, nrow(part)), as.data.frame(part)), part)
    }
    front <- names(part) == "year"
    keep_source(as.data.frame(part)[c(which(front), which(!front))], part)
  })
  if (length(parts) == 1L) return(parts[[1L]])
  columns <- unique(unlist(lapply(parts, names)))
  everywhere <- Reduce(intersect, lapply(parts, names))
  some <- setdiff(columns, everywhere)
  rows <- lapply(seq_along(parts), function(i) {
    d <- as.data.frame(parts[[i]])
    for (col in setdiff(columns, names(d))) d[[col]] <- rep(NA, nrow(d))
    d[columns]
  })
  out <- do.call(rbind, rows)
  if (length(some) > 0L) {
    cli::cli_inform(c("i" = "{length(some)} column{?s} {?is/are} not in every year. {?It is/They are} blank ({.code NA}) in the years that do not have {?it/them}.",
                      "i" = "These are items that the ATO added, dropped or renamed."))
  }
  joined_tbl(out, parts, paste0(capital(what), ", ", min(year), " to ", max(year)))
}
