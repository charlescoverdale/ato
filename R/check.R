# Checks of arguments. Each stops with the name of the argument and what is
# allowed.

check_choice <- function(x, choices, arg) {
  # A function's default is all the choices, which means the first.
  if (identical(x, choices)) return(choices[1L])
  if (!is.character(x) || length(x) != 1L || !x %in% choices) {
    cli::cli_abort(c("{.arg {arg}} must be one of {.val {choices}}.", "x" = "You gave {.val {x}}."), call = NULL)
  }
  x
}

check_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) cli::cli_abort("{.arg {arg}} must be TRUE or FALSE.", call = NULL)
  x
}

# Words to look for: one or more, none of them empty.
check_words <- function(x, arg, example) {
  if (!is.character(x) || length(x) == 0L || anyNA(x) || any(!nzchar(trimws(x)))) {
    cli::cli_abort("{.arg {arg}} must be text to look for, such as {.val {example}}.", call = NULL)
  }
  tolower(trimws(x))
}

# The name of a dataset on data.gov.au.
check_dataset <- function(x, arg) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !grepl("^[A-Za-z0-9_-]+$", x)) {
    cli::cli_abort(c("{.arg {arg}} must be the name of a dataset, such as {.val taxation-statistics-2023-24}.",
                     "i" = "It is the last part of the address of the dataset's page on data.gov.au. {.fn ato_catalog} lists them."), call = NULL)
  }
  x
}

# "2023-24" from "2023-24", "2023/24", "2023-2024" or 2023, the year it starts
# in. "latest" stays as it is.
check_year <- function(year, arg = "year", latest = TRUE) {
  if (latest && is.character(year) && length(year) == 1L && identical(tolower(year), "latest")) return("latest")
  bad <- function(x) {
    cli::cli_abort(c("{.arg {arg}} must be income years such as {.val 2023-24}, not {.val {x}}.",
                     "i" = "A number is the year an income year starts in: 2023 is 2023-24."), call = NULL)
  }
  if (is.factor(year)) year <- as.character(year)
  if (length(year) == 0L || anyNA(year) || !(is.numeric(year) || is.character(year))) bad(year)
  each <- unique(year)
  out <- vapply(trimws(as.character(each)), function(y) {
    m <- regmatches(y, regexec("^([0-9]{4})(?:[-/\u2013. ]([0-9]{2}|[0-9]{4}))?$", y, perl = TRUE))[[1L]]
    if (length(m) == 0L) bad(y)
    start <- as.integer(m[2L])
    if (start < 1900L || start > 2100L) bad(y)
    if (nzchar(m[3L]) && as.integer(m[3L]) %% 100L != (start + 1L) %% 100L) bad(y)
    year_label(start)
  }, "", USE.NAMES = FALSE)
  out[match(year, each)]
}

year_label <- function(start) sprintf("%d-%02d", as.integer(start), (as.integer(start) + 1L) %% 100L)
