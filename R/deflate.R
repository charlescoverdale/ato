# Real terms and per head.

# One value of a yearly series for each year asked for.
by_year <- function(year, series, column, what) {
  if (!is.data.frame(series) || !all(c("financial_year", column) %in% names(series))) {
    cli::cli_abort("The {what} must be a data frame with columns {.field financial_year} and {.field {column}}.", call = NULL)
  }
  if (anyDuplicated(series$financial_year) > 0L) {
    cli::cli_abort("The {what} has a financial year more than once.", call = NULL)
  }
  values <- series[[column]]
  if (!is.numeric(values)) cli::cli_abort("The column {.field {column}} of the {what} must be numbers.", call = NULL)
  values[match(year, series$financial_year)]
}

check_amounts <- function(x, year) {
  if (!is.numeric(x)) cli::cli_abort("{.arg x} must be numbers.", call = NULL)
  if (length(year) != 1L && length(year) != length(x)) {
    cli::cli_abort("{.arg year} must be one year, or one for each value of {.arg x}: there are {length(x)} value{?s} and {length(year)} year{?s}.",
                   call = NULL)
  }
  if (length(year) == 0L) return(character(0))
  each <- unique(year)
  rep_len(vapply(each, function(y) ato_year(y), "")[match(year, each)], length(x))
}

warn_missing <- function(year, value, what) {
  lost <- unique(year[is.na(value)])
  if (length(lost) > 0L) cli::cli_warn("There is no {what} for {lost}. Those values are {.val {NA}}.")
}

#' Convert amounts to the prices of one year
#'
#' Multiplies each amount by the price index of the base year over that of its
#' own year. The ATO's amounts are all in the dollars of their own year.
#'
#' The index that comes with the package is the consumer price index, as the
#' mean of the four quarters of each financial year, to one decimal place. See
#' [ato_crosswalk()]. It measures what households buy. For another index, such
#' as the GDP deflator or wages, give your own as `cpi`.
#'
#' @param x Amounts.
#' @param year The income year of each amount, such as `"2017-18"`, or one year
#'   for all of them. A number is the year it starts in.
#' @param base The year whose prices to use.
#' @param cpi Your own index: a data frame with the columns `financial_year`
#'   and `cpi_all_groups_australia`, whatever the index is. `NULL` (the
#'   default) uses the package's.
#' @return A numeric vector. An amount from a year without an index is `NA`,
#'   with a warning.
#' @references
#' Australian Bureau of Statistics (quarterly). \emph{Consumer Price
#'   Index, Australia}. Catalogue 6401.0.
#' @family helpers
#' @export
#' @examples
#' # AUD 100 of 2012-13 and of 2017-18, in prices of 2022-23
#' ato_deflate(c(100, 100), c("2012-13", "2017-18"), base = "2022-23")
ato_deflate <- function(x, year, base = "2022-23", cpi = NULL) {
  year <- check_amounts(x, year)
  if (length(base) != 1L) cli::cli_abort("{.arg base} must be one year.", call = NULL)
  base <- ato_year(base, "base")
  if (is.null(cpi)) cpi <- ato_crosswalk("cpi")
  top <- by_year(base, cpi, "cpi_all_groups_australia", "price index")
  if (is.na(top)) {
    cli::cli_abort(c("There is no price index for the base year {.val {base}}.",
                     "i" = "It covers {min(cpi$financial_year)} to {max(cpi$financial_year)}."), call = NULL)
  }
  index <- by_year(year, cpi, "cpi_all_groups_australia", "price index")
  warn_missing(year, index, "price index")
  unname(x * top / index)
}

#' Amounts per head of population
#'
#' Divides each amount by the estimated resident population at 30 June, the
#' last day of the financial year. That counts everybody, children included,
#' not just taxpayers.
#'
#' @param x Totals.
#' @param year The income year of each total, such as `"2022-23"`, or one year
#'   for all of them.
#' @param erp Your own population: a data frame with the columns
#'   `financial_year` and `erp_june_australia_thousands`. `NULL` (the default)
#'   uses the package's. See [ato_crosswalk()].
#' @return A numeric vector, in the units of `x` per person. A total from a
#'   year without a population is `NA`, with a warning.
#' @references
#' Australian Bureau of Statistics (quarterly). \emph{National, State
#'   and Territory Population}. Catalogue 3101.0.
#' @family helpers
#' @export
#' @examples
#' # Income tax and other withholding per person in 2022-23
#' ato_per_capita(296.658e9, "2022-23")
ato_per_capita <- function(x, year, erp = NULL) {
  year <- check_amounts(x, year)
  if (is.null(erp)) erp <- ato_crosswalk("erp")
  people <- 1000 * by_year(year, erp, "erp_june_australia_thousands", "population")
  warn_missing(year, people, "population")
  unname(x / people)
}
