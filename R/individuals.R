#' Individuals: headline figures
#'
#' Reads Individuals Table 1A of Taxation Statistics, "Selected items, for
#' income years 1978-79 to" the year of the release. It adds up all individual
#' tax returns. (Releases up to 2013-14 call it Table 1.)
#'
#' The rows are the items of that table, about 750 for 2023-24, in the ATO's
#' order: the number of people who lodged a return, by sex, state, age and way
#' of lodging, then every kind of income, deduction, offset and tax. Most items
#' have two rows, one for the number of people (`unit` is `"no"`) and one for
#' the total amount (`unit` is `"$"`). For tax itself use the item
#' `"Net tax"`, which is after tax offsets and includes the Medicare levy.
#'
#' Each release has every year since 1978-79. By default you get the year
#' asked for, from the release of that name. `history = TRUE` gives all the
#' years in the release.
#'
#' **Recent years are not complete.** A release counts the returns processed by
#' 31 October of the year after its own, and the next two releases add the
#' later ones. Net tax for 2022-23 was AUD 298.0 billion in the release for
#' that year and AUD 308.1 billion in the next. To compare years, take them
#' from one release with `history = TRUE`, and treat the last two as low.
#'
#' Averages and medians are in Table 1B, which
#' `ato_download("taxation-statistics-2023-24", "individual01", sheet = "1B")`
#' reads.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"` for the newest
#'   release. The first is `"2011-12"`. A number is the year it starts in. Give
#'   several to put the figures of several releases together.
#' @param history `TRUE` for every year in the release, not just `year`.
#'
#' @return A data frame with one row per item, unit and year:
#'   \describe{
#'     \item{year}{The income year.}
#'     \item{section}{The heading that the item stands under in the ATO's
#'       table, `NA` at the top of the table.}
#'     \item{item}{The ATO's name for the item, such as `"Salary or wages"`.}
#'     \item{unit}{`"no"` for a number of people, `"$"` for a total in Australian
#'       dollars of the year.}
#'     \item{value}{The figure. `NA` where the ATO gives none.}
#'     \item{row}{The item's place in the ATO's table. The ATO uses some names
#'       more than once, and `section` and `row` tell them apart.}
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
  taxstats(year, "individuals", history)
}

STATES <- c("ACT" = "australian capital territory", "NSW" = "new south wales", "NT" = "northern territory",
            "QLD" = "queensland", "SA" = "south australia", "TAS" = "tasmania", "VIC" = "victoria",
            "WA" = "western australia", "Overseas" = "overseas")

#' Individuals by postcode
#'
#' The number of people who lodged a tax return in each postcode, and the
#' number and total amount for every kind of income, deduction, offset and tax
#' (Taxation Statistics, Individuals Table 6B).
#'
#' The rows add up to the ATO's total for all people (in 2011-12 the ATO rounded
#' the numbers of people to the nearest 5). Postcodes with few people have no row
#' of their own: the ATO adds them up in rows such as `"NSW other"`. People with
#' an address abroad or none are in rows such as `"Overseas"`.
#'
#' For an average, divide an amount by its count: `salary_or_wages /
#' salary_or_wages_no` is the average among people with a salary, and
#' `taxable_income_or_loss / individuals_no` the average over everybody who
#' lodged.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. The first is
#'   `"2011-12"`. A number is the year it starts in. Give several to put the
#'   years on top of each other.
#' @param state Keep these states and territories, such as `"NSW"` or
#'   `c("VIC", "Queensland")`. `"Overseas"` works from 2016-17.
#' @param postcode Keep these postcodes. Text such as `"0800"`, or numbers.
#' @param detail `FALSE` (the default) for one row per postcode. `TRUE` for
#'   two, people who paid tax and people who did not, in `taxable_status`
#'   (Table 6A).
#'
#' @return A data frame with one row per postcode: `year`, `state`, `postcode`
#'   (text) and, from 2021-22, `sa4`, the region of the Australian Bureau of
#'   Statistics that the postcode is in. Then there is a column for each item.
#'   Names that end in `_no` are numbers of people. The others are total amounts
#'   in Australian dollars of the year.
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
  if (!is.null(state)) {
    given <- tolower(trimws(as.character(state)))
    known <- match(given, tolower(names(STATES)))
    known[is.na(known)] <- match(given[is.na(known)], STATES)
    if (length(state) == 0L || anyNA(known)) {
      cli::cli_abort(c("{.arg state} must be among {.val {names(STATES)}}.", "x" = "Not known: {.val {state[is.na(known)]}}."), call = NULL)
    }
    state <- names(STATES)[known]
  }
  if (!is.null(postcode)) {
    given <- postcode
    postcode <- pad_code(trimws(as.character(postcode)), 4L)
    bad <- is.na(postcode) | !grepl("^[0-9]{4}$", postcode)
    if (length(postcode) == 0L || any(bad)) {
      cli::cli_abort("{.arg postcode} must be postcodes of four digits, such as {.val 2600}, not {.val {given[bad]}}.", call = NULL)
    }
  }
  taxstats(year, if (detail) "postcode_status" else "postcode", tidy = function(df) {
    # The ATO writes "NA" for addresses abroad and unknown in two releases. The
    # one for 2014-15 has that row twice, under both names.
    away <- "Overseas or unknown"
    df$state[df$state %in% "NA"] <- away
    df$postcode[df$postcode %in% "NA"] <- away
    abroad <- which(df$state %in% away)
    twice <- abroad[duplicated(df[abroad, , drop = FALSE])]
    if (length(twice) > 0L) df <- with_source(df[-twice, , drop = FALSE], attr(df, "source"))
    if (!is.null(state)) df <- keep_rows(df, df$state %in% state, "state", state)
    if (!is.null(postcode)) df <- keep_rows(df, df$postcode %in% postcode, "postcode", postcode)
    df
  })
}

#' Individuals by occupation
#'
#' People who lodged a tax return by occupation, sex and tax bracket: how many
#' there are, and their salaries, other income, deductions and tax (Taxation
#' Statistics, Individuals Table 14, or 13 before 2013-14).
#'
#' Occupations are the unit groups of the standard classification of the
#' Australian Bureau of Statistics, with four-digit codes. The occupation is
#' what people enter in their return. Many leave it blank, and they are counted
#' under `"0000 Occupation blank"` (`"* Blank"` up to 2015-16). The rows add up to
#' the ATO's total, except that in 2011-12 the ATO rounded the numbers of people.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. The first is
#'   `"2011-12"`. A number is the year it starts in. Give several to put the
#'   years on top of each other.
#' @param occupation Keep occupations whose name contains this text, whatever
#'   the case: `"economist"`, or several.
#' @param sex `"all"` (the default), `"male"` or `"female"`. `"all"` keeps the
#'   rows for both. It does not add them up.
#'
#' @return A data frame with one row per occupation, sex and tax bracket:
#'   `year`, `occupation`, `sex`, `tax_bracket` (the range of taxable income, in
#'   the brackets of that year, or `"All"` where the ATO does not split a small
#'   occupation) and a column for each item. Names that end in
#'   `_no` are numbers of people. The others are total amounts in Australian
#'   dollars of the year.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family individuals
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   x <- ato_individuals_occupation("2023-24", occupation = "economist")
#'   x[, 2:5]
#' })
#' options(op)
#' }
ato_individuals_occupation <- function(year = "latest", occupation = NULL, sex = c("all", "male", "female")) {
  if (is.character(sex)) sex <- tolower(sex)
  sex <- check_choice(sex, c("all", "male", "female"), "sex")
  if (!is.null(occupation)) words <- check_words(occupation, "occupation", "economist")
  taxstats(year, "occupation", tidy = function(df) {
    names(df) <- sub("^occupation_unit_group$", "occupation", names(df))
    need_columns(df, c("occupation", "sex", "tax_bracket"), "occupations")
    if (!is.null(occupation)) df <- keep_rows(df, contains(df$occupation, words), "occupation", occupation)
    if (sex != "all") df <- keep_rows(df, tolower(df$sex) == sex, "sex", sex)
    df
  })
}

need_columns <- function(df, columns, what) {
  lost <- setdiff(columns, names(df))
  if (length(lost) > 0L) stop_layout(paste("the table of", what), paste("no column", paste(lost, collapse = " or ")))
}
