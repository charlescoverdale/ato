# Individuals by age, sex and state.

#' Individuals by age, sex or state
#'
#' People who lodged a tax return, by age range, by sex, or by state or
#' territory, with the number and total amount for every kind of income,
#' deduction, offset and tax.
#'
#' The ATO's own tables cut the figures several ways at once: Individuals
#' Table 2 has a row for every combination of lodgment method, sex, taxable
#' status, state and age, Table 3 for sex, taxable status, age and taxable
#' income, and Table 4 for sex, taxable status, state and taxable income. By
#' default these functions add the rows up. The totals agree with the ATO's
#' headline figures in [ato_individuals()]. Use `detail = TRUE` for the ATO's
#' table as it is.
#'
#' The ATO does not know the sex of some people (10,245 in 2023-24). They are
#' shown apart in [ato_individuals()], but these tables have only male and
#' female, which add up to everybody.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. Give several
#'   for a panel. A number is the year it starts in.
#' @param sex `"all"` (the default), `"male"` or `"female"`.
#' @param detail `FALSE` (the default) for one row per age range, sex or
#'   state. `TRUE` for every row of the ATO's table.
#'
#' @return A data frame with one row per age range (`age_range`), sex (`sex`)
#'   or state (`state`) and a column for each item. Names that end in `_no`
#'   are numbers of people. The others are total amounts in Australian dollars
#'   of the year. With several years there is a `year` column.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family individuals
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   x <- ato_individuals_age("2023-24", sex = "female")
#'   x[, c("age_range", "individuals_no", "net_tax")]
#'   ato_individuals_sex("2023-24")[, c("sex", "individuals_no")]
#'   ato_individuals_state("2023-24")[, c("state", "individuals_no")]
#' })
#' options(op)
#' }
ato_individuals_age <- function(year = "latest", sex = c("all", "male", "female"), detail = FALSE) {
  sex <- pick_sex(sex)
  check_flag(detail, "detail")
  one <- function(y) {
    df <- taxstats_table(y, "individuals_age", "individuals by lodgment method, sex, taxable status, state and age")
    need_columns(df, c("sex", "age_range"), "ages")
    if (sex != "all") df <- keep_rows(df, tolower(df$sex) == sex, "sex", sex)
    if (detail) return(df)
    by <- c(if (sex != "all") "sex", "age_range")
    add_up(df, by)
  }
  over_years(year, one, "individuals by age")
}

#' @rdname ato_individuals_age
#' @export
ato_individuals_sex <- function(year = "latest", detail = FALSE) {
  check_flag(detail, "detail")
  one <- function(y) {
    df <- taxstats_table(y, "individuals_sex", "individuals by sex, taxable status, age and taxable income")
    need_columns(df, "sex", "sexes")
    if (detail) df else add_up(df, "sex")
  }
  over_years(year, one, "individuals by sex")
}

#' @rdname ato_individuals_age
#' @export
ato_individuals_state <- function(year = "latest", detail = FALSE) {
  check_flag(detail, "detail")
  one <- function(y) {
    df <- taxstats_table(y, "individuals_state", "individuals by sex, taxable status, state and taxable income")
    need_columns(df, "state", "states")
    if (detail) df else add_up(df, "state")
  }
  over_years(year, one, "individuals by state")
}
