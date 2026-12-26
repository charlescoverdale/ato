# Individuals: Taxation Statistics, Individuals tables.

# Read one table of a release. `sheet` is the end of the sheet's name, needed
# when a workbook holds several tables.
#
# Not every table is about the year in the name of its release: the release
# for 2023-24 has GST, fringe benefits tax and more for 2024-25. The table's
# title says which year it is for, so the title decides, and `ahead` says that
# the release before should be tried first.
taxstats_table <- function(year, table, what, sheet = NULL, ahead = FALSE) {
  covers <- character()
  for (release in releases_to_try(year, ahead)) {
    file <- tryCatch(taxstats_file(release, table, what), ato_not_found = function(e) e, ato_no_table = function(e) e)
    if (inherits(file, "error")) next
    df <- read_wide(file, sheet)
    if (is.null(df)) stop_sheet(file, what, sheet)
    seen <- title_year(file$path, sheet)
    if (!is.na(seen)) file$year <- seen
    if (identical(year, "latest") || file$year == year) {
      return(new_ato_tbl(df, file, paste0(capital(what), ", ", file$year)))
    }
    covers <- c(covers, stats::setNames(paste0("The ", release, " release has it for ", file$year, "."), "i"))
  }
  # The reason that the last file could not be had, if none could.
  if (length(covers) == 0L) stop(file)
  cli::cli_abort(c("Found no table of {what} for {year}.", covers), class = "ato_no_table", call = NULL)
}

stop_sheet <- function(file, what, sheet) {
  cli::cli_abort(c("The ATO's {file$year} table of {what} is laid out differently: it has no sheet {.val {sheet}}, such as Table 4{sheet}.",
                   "i" = "{.fn ato_download} can read any sheet of any file."), class = "ato_no_table", call = NULL)
}

releases_to_try <- function(year, ahead) {
  if (!ahead || identical(year, "latest")) return(year)
  before <- year_start(year) - 1L
  c(sprintf("%d-%02d", before, (before + 1L) %% 100L), year)
}

# The last income year in the title of a table, or in the workbook's notes if
# the sheet has no title.
title_year <- function(path, sheet = NULL) {
  last_year <- function(text) {
    found <- regmatches(text, gregexpr("(19|20)[0-9]{2} ?[-\u2013] ?[0-9]{2}(?![0-9]{2})", text, perl = TRUE))
    found <- unlist(found)
    if (length(found) == 0L) return(NA_character_)
    income_year(gsub(" ", "", found[length(found)], fixed = TRUE))
  }
  name <- pick_sheet(path, sheet)
  x <- sheet_text(path, name)
  top <- header_row(x)
  title <- unlist(x[seq_len(max(top - 1L, 0L, na.rm = TRUE)), ], use.names = FALSE)
  title <- title[!is.na(title)]
  if (length(title) > 0L) return(last_year(title[1L]))
  sheets <- readxl::excel_sheets(path)
  notes <- setdiff(sheets, data_sheets(path))
  if (length(notes) == 0L) return(NA_character_)
  first <- sheet_text(path, notes[1L])[[1L]]
  first <- first[!is.na(first)]
  stop_at <- grep("^notes?:?$", first, ignore.case = TRUE)[1L]
  if (!is.na(stop_at)) first <- first[seq_len(stop_at - 1L)]
  last_year(paste(first, collapse = " "))
}

capital <- function(x) paste0(toupper(substr(x, 1L, 1L)), substring(x, 2L))

# Add up the ATO's cross-tabulated table to one row for each value of `by`.
# Every column of figures in these tables is a count or an amount, so sums
# are the ATO's totals.
add_up <- function(df, by) {
  key <- do.call(paste, c(unclass(df)[by], sep = "\r"))
  figures <- names(df)[vapply(df, is.numeric, NA)]
  x <- as.matrix(as.data.frame(df)[figures])
  held <- rowSums(is.na(x)) > 0L
  if (any(held)) {
    cli::cli_inform(c("i" = "The ATO holds back figures in {sum(held)} of the {nrow(x)} rows of this table{if (!is.null(attr(df, 'ato_year'))) paste(' for', attr(df, 'ato_year'))}. The sums leave them out, so they are a little low."))
  }
  # A sum of nothing but gaps is a gap, not zero.
  out <- rowsum(x, key, reorder = FALSE, na.rm = TRUE)
  out[rowsum(1L * !is.na(x), key, reorder = FALSE) == 0L] <- NA
  out <- as.data.frame(out)
  ids <- as.data.frame(df)[match(rownames(out), key), by, drop = FALSE]
  out <- cbind(ids, out)
  out <- out[do.call(order, unname(as.list(out[by]))), , drop = FALSE]
  keep_source(out, df)
}

# The columns that say what a row is about.
id_columns <- function(df) names(df)[!vapply(df, is.numeric, NA)]

need_columns <- function(df, columns, what) {
  lost <- setdiff(columns, names(df))
  if (length(lost) == 0L) return(invisible(NULL))
  cli::cli_abort(c("The ATO's table of {what} has no column {.val {lost}}.",
                   "i" = "The ATO may have changed the file. Please report this at {.url https://github.com/charlescoverdale/ato/issues}."),
                 class = "ato_layout", call = NULL)
}

pick_sex <- function(sex) {
  if (missing(sex) || is.null(sex)) return("all")
  if (!is.character(sex) || anyNA(sex)) cli::cli_abort("{.arg sex} must be {.val all}, {.val male} or {.val female}.", call = NULL)
  if (length(sex) > 1L) sex <- sex[1L]
  sex <- tolower(sex)
  sex <- switch(sex, m = "male", f = "female", sex)
  if (!sex %in% c("all", "male", "female")) {
    cli::cli_abort("{.arg sex} must be {.val all}, {.val male} or {.val female}, not {.val {sex}}.", call = NULL)
  }
  sex
}

check_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg}} must be TRUE or FALSE.", call = NULL)
  }
  x
}

#' Individuals: headline figures
#'
#' The ATO's summary of all individual tax returns (Individuals Table 1): how
#' many people lodged, by sex, state, age and way of lodging, and the number
#' and total amount of every kind of income, deduction, offset and tax.
#'
#' A release has figures for every year since 1978-79. Those for the newest year
#' count the returns processed by 31 October of the year after it ended, so they
#' are low. The ATO adds later returns in the next two releases: net tax for
#' 2022-23 was AUD 298.0 billion in the release for that year and AUD 308.1
#' billion in the next. So a year read from its own release is lower than the
#' same year read from a later one with `history = TRUE`. The ATO revises the
#' figures of companies and superannuation funds in the same way.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"` for the newest
#'   release. A number is the year it starts in. Give several to put the
#'   headline figures of several releases together.
#' @param history `TRUE` for every year in the release, not just `year`.
#'
#' @return A data frame with one row per item, unit and year:
#'   \describe{
#'     \item{section}{The heading it stands under in the ATO's table.}
#'     \item{item}{The ATO's name for it, such as `"Salary or wages"`.}
#'     \item{unit}{`"no"` for the number of people and `"$"` for the total
#'       amount in Australian dollars of the year.}
#'     \item{year}{The income year.}
#'     \item{value}{The figure. `NA` where the ATO gives none.}
#'     \item{row}{The item's place in the ATO's table.}
#'   }
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family individuals
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   x <- ato_individuals("2023-24")
#'   x[x$item == "Net tax", ]
#' })
#' options(op)
#' }
ato_individuals <- function(year = "latest", history = FALSE) {
  taxstats_by_year(year, "individuals", "individuals: selected items by year", history = history)
}

# A table with years across the top. Only the year asked for, unless
# `history`. `ahead` is for tables that go a year past the name of their
# release: the newest year is then in the release before.
taxstats_by_year <- function(year, table, what, sheet = NULL, history = FALSE, ahead = FALSE) {
  taxstats_many(year, table, what, history, ahead, function(file) read_by_year(file, sheet))
}

taxstats_many <- function(year, table, what, history, ahead, read) {
  check_flag(history, "history")
  if (history && length(ato_year(year)) > 1L) {
    cli::cli_abort("With {.code history = TRUE}, give one {.arg year}: the release to read.", call = NULL)
  }
  one <- function(y) {
    file <- if (history || !ahead) taxstats_file(y, table, what) else {
      # The release of that name has the newer figures, if it is out.
      before <- function(e) {
        tryCatch(taxstats_file(releases_to_try(y, TRUE)[1L], table, what),
                 ato_not_found = function(e2) stop(e), ato_no_table = function(e2) stop(e))
      }
      tryCatch(taxstats_file(y, table, what), ato_not_found = before, ato_no_table = before)
    }
    df <- read(file)
    if (is.null(df)) stop_sheet(file, what, "of that name")
    if (!history) {
      if (ahead && !identical(y, "latest")) file$year <- y
      if (ahead && identical(y, "latest")) file$year <- max(df$year, na.rm = TRUE)
      df <- only_year(df, file$year, what)
    }
    new_ato_tbl(df, file, paste0(capital(what), ", ", if (history) "every year in the release for ", file$year))
  }
  # The newest release has nearly all the years of these tables.
  hint <- function(e) {
    if (history || identical(year, "latest")) stop(e)
    cli::cli_abort(c("Could not get {what} for {.val {year}} from the release of that year.",
                     "i" = "The newest release covers many years: try {.code year = \"latest\", history = TRUE}."),
                   class = class(e)[1L], parent = e, call = NULL)
  }
  tryCatch(over_years(year, one, what), ato_no_table = hint, ato_not_found = hint, ato_layout = hint)
}

# The rows for one year of a table that covers many.
only_year <- function(df, year, what) {
  if (!year %in% df$year) {
    span <- range(df$year, na.rm = TRUE)
    cli::cli_abort(c("The ATO's {what} has no figures for {year}.", "i" = "It covers {span[1]} to {span[2]}."),
                   class = "ato_no_table", call = NULL)
  }
  df[df$year %in% year, , drop = FALSE]
}

#' Individuals by postcode
#'
#' The number of people who lodged a tax return in each postcode, and the
#' number and total amount for every kind of income, deduction, offset and tax
#' (Individuals Table 6).
#'
#' Postcodes with few people are left out or put together by the ATO, so
#' small places are missing.
#'
#' For an average, divide an amount by its count: `salary_or_wages /
#' salary_or_wages_no` is the average among people with a salary, and
#' `taxable_income_or_loss / individuals_no` the average over everybody who
#' lodged.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. Give several
#'   for a panel. A number is the year it starts in.
#' @param state Keep these states and territories, such as `"NSW"` or
#'   `c("VIC", "QLD")`.
#' @param postcode Keep these postcodes. Text such as `"0800"`, or numbers.
#' @param detail `FALSE` (the default) for one row per postcode. `TRUE` for
#'   two, people who paid tax and people who did not, in `taxable_status`.
#'
#' @return A data frame with one row per postcode: `state`, `postcode` and,
#'   from 2022-23, `sa4` (the ABS region the postcode is in), then a column
#'   for each item. Names that end in `_no` are numbers of people. The others
#'   are total amounts in Australian dollars of the year. With several years
#'   there is a `year` column.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family individuals
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   x <- ato_individuals_postcode("2023-24", state = "ACT")
#'   x[1:5, c("postcode", "individuals_no", "taxable_income_or_loss")]
#' })
#' options(op)
#' }
ato_individuals_postcode <- function(year = "latest", state = NULL, postcode = NULL, detail = FALSE) {
  check_flag(detail, "detail")
  if (!is.null(postcode)) {
    postcode <- pad_code(trimws(as.character(postcode)), 4L)
    if (anyNA(postcode) || any(!grepl("^[0-9]{4}$", postcode))) {
      cli::cli_abort("{.arg postcode} must be postcodes of four digits, such as {.val 2600}.", call = NULL)
    }
  }
  state <- pick_state(state)
  one <- function(y) {
    df <- postcode_table(y, detail)
    if (!is.null(state)) df <- keep_rows(df, tolower(df$state) %in% tolower(state), "state", state)
    if (!is.null(postcode)) df <- keep_rows(df, df$postcode %in% postcode, "postcode", postcode)
    df
  }
  over_years(year, one, "individuals by postcode")
}

# In most releases one workbook has a sheet of all items by postcode and one
# of each postcode by taxable status, sex or range of income. Older releases
# have a workbook for each.
postcode_table <- function(year, detail) {
  what <- if (detail) "individuals by postcode and taxable status" else "individuals by postcode"
  taxstats_table(year, "individuals_postcode", what, if (detail) "A" else "B")
}

STATES <- c("ACT", "NSW", "NT", "QLD", "SA", "TAS", "VIC", "WA", "Overseas")

pick_state <- function(state) {
  if (is.null(state)) return(NULL)
  long <- c("australian capital territory" = "ACT", "new south wales" = "NSW", "northern territory" = "NT",
            "queensland" = "QLD", "south australia" = "SA", "tasmania" = "TAS", "victoria" = "VIC",
            "western australia" = "WA")
  given <- tolower(trimws(as.character(state)))
  out <- ifelse(given %in% names(long), long[given], STATES[match(given, tolower(STATES))])
  if (anyNA(out)) {
    cli::cli_abort(c("{.arg state} must be among {.val {STATES}}.", "x" = "Not known: {.val {state[is.na(out)]}}."), call = NULL)
  }
  unname(out)
}

# Rows that match a filter. Nothing left is worth a warning.
keep_rows <- function(df, keep, arg, value) {
  keep <- keep & !is.na(keep)
  if (!any(keep)) cli::cli_warn("No row has {.arg {arg}} {.val {value}}.")
  out <- as.data.frame(df)[keep, , drop = FALSE]
  keep_source(out, df)
}

#' Individuals by occupation
#'
#' People who lodged a tax return by occupation, sex and taxable income: how
#' many there are, and their salaries, other income, deductions and tax
#' (Individuals Table 14, or 13 before 2013-14).
#'
#' Occupations are the unit groups of the ABS's classification of
#' occupations, with four-digit codes. The occupation is what people enter in
#' their return. Many leave it blank, and they are counted under
#' `"0000 Occupation blank"`.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. Give several
#'   for a panel. A number is the year it starts in.
#' @param occupation Keep occupations whose name contains this text, whatever
#'   the case: `"economist"`, or several.
#' @param sex `"all"` (the default), `"male"` or `"female"`.
#'
#' @return A data frame with one row per occupation, sex and band of taxable
#'   income, and a column for each item. Names that end in `_no` are numbers
#'   of people. The others are total amounts in Australian dollars of the
#'   year. With several years there is a `year` column.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family individuals
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   x <- ato_individuals_occupation("2023-24", occupation = "economist")
#'   x[, 1:4]
#' })
#' options(op)
#' }
ato_individuals_occupation <- function(year = "latest", occupation = NULL, sex = c("all", "male", "female")) {
  sex <- pick_sex(sex)
  one <- function(y) {
    df <- taxstats_table(y, "individuals_occupation", "individuals by occupation, sex and taxable income")
    column <- grep("^occupation", names(df), value = TRUE)[1L]
    need_columns(df, "sex", "occupations")
    names(df)[names(df) == column] <- "occupation"
    if (!is.null(occupation)) df <- keep_rows(df, contains(df$occupation, occupation), "occupation", occupation)
    if (sex != "all") df <- keep_rows(df, tolower(df$sex) == sex, "sex", sex)
    df
  }
  over_years(year, one, "individuals by occupation, sex and taxable income")
}

# Does each of `x` contain any of the texts, whatever the case?
contains <- function(x, text) {
  text <- tolower(trimws(as.character(text)))
  if (length(text) == 0L || anyNA(text) || any(!nzchar(text))) {
    cli::cli_abort("The text to look for must not be empty.", call = NULL)
  }
  Reduce(`|`, lapply(text, function(t) grepl(t, tolower(x), fixed = TRUE)))
}
