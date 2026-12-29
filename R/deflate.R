# Real terms and per head.

# One value of a yearly series for each year asked for.
by_year <- function(year, series, column, arg) {
  if (!is.data.frame(series) || !all(c("financial_year", column) %in% names(series))) {
    cli::cli_abort("{.arg {arg}} must be a data frame with the columns {.field financial_year} and {.field {column}}.", call = NULL)
  }
  if (anyDuplicated(series$financial_year) > 0L) cli::cli_abort("{.arg {arg}} has a financial year more than once.", call = NULL)
  values <- series[[column]]
  if (!is.numeric(values) || any(values <= 0, na.rm = TRUE)) {
    cli::cli_abort("The column {.field {column}} of {.arg {arg}} must be numbers above zero.", call = NULL)
  }
  values[match(year, series$financial_year)]
}

# A table that comes with the package. data-raw/ builds them.
bundled <- function(file) {
  x <- utils::read.csv(system.file("extdata", file, package = "ato", mustWork = TRUE), colClasses = "character", encoding = "UTF-8")
  number <- intersect(names(x), c("cpi_all_groups_australia", "erp_june_australia_thousands"))
  x[number] <- lapply(x[number], as.numeric)
  x
}

check_amounts <- function(x, year) {
  if (!is.numeric(x)) cli::cli_abort("{.arg x} must be numbers.", call = NULL)
  if (length(year) != 1L && length(year) != length(x)) {
    cli::cli_abort("{.arg year} must be one year, or one for each value of {.arg x}: there are {length(x)} value{?s} and {length(year)} year{?s}.",
                   call = NULL)
  }
  if (length(year) == 0L) return(character(0))
  rep_len(check_year(year, latest = FALSE), length(x))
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
#' The index comes with the package, so this needs no internet. It is the
#' consumer price index of the Australian Bureau of Statistics (all groups,
#' eight capital cities), as the mean of the four quarters of each financial year,
#' with 2011-12 as 100, from 1994-95 to 2025-26. It has one decimal, so a
#' converted amount can be out by about 0.1 per cent. It measures what households
#' buy. For another index, such as the GDP deflator or wages, give your own as
#' `cpi`. To see the index:
#' `read.csv(system.file("extdata", "abs_cpi_annual.csv", package = "ato"))`.
#'
#' @param x Amounts, as numbers.
#' @param year The income year of each amount, such as `"2017-18"`, or one year
#'   for all of them. A number is the year it starts in.
#' @param base The year whose prices to use, such as `"2024-25"`.
#' @param cpi Your own index: a data frame with the columns `financial_year`
#'   (such as `"2017-18"`) and `cpi_all_groups_australia`, whatever the index is.
#'   `NULL` (the default) uses the package's.
#' @return A numeric vector. An amount from a year without an index is `NA`,
#'   with a warning.
#' @source Australian Bureau of Statistics, Consumer Price Index, Australia,
#'   licensed under CC BY 4.0. Downloaded on 31 October 2026.
#' @family prices and population
#' @export
#' @examples
#' # AUD 100 of 2012-13 and of 2017-18, in prices of 2022-23
#' ato_deflate(c(100, 100), c("2012-13", "2017-18"), base = "2022-23")
ato_deflate <- function(x, year, base = "2022-23", cpi = NULL) {
  year <- check_amounts(x, year)
  if (length(base) != 1L) cli::cli_abort("{.arg base} must be one year.", call = NULL)
  base <- check_year(base, "base", latest = FALSE)
  if (is.null(cpi)) cpi <- bundled("abs_cpi_annual.csv")
  top <- by_year(base, cpi, "cpi_all_groups_australia", "cpi")
  if (is.na(top)) {
    cli::cli_abort(c("There is no price index for the base year {.val {base}}.",
                     "i" = "It covers {min(cpi$financial_year)} to {max(cpi$financial_year)}."), call = NULL)
  }
  index <- by_year(year, cpi, "cpi_all_groups_australia", "cpi")
  warn_missing(year, index, "price index")
  unname(x * top / index)
}

#' Amounts per head of population
#'
#' Divides each amount by the estimated resident population at 30 June, the
#' last day of the financial year. That counts everybody, children included,
#' not just taxpayers.
#'
#' The population comes with the package, so this needs no internet. It runs from
#' 1994-95 to 2025-26. To see it:
#' `read.csv(system.file("extdata", "abs_erp_annual.csv", package = "ato"))`.
#'
#' @param x Totals, as numbers.
#' @param year The income year of each total, such as `"2022-23"`, or one year
#'   for all of them.
#' @param erp Your own population: a data frame with the columns
#'   `financial_year` and `erp_june_australia_thousands`. `NULL` (the default)
#'   uses the package's.
#' @return A numeric vector, in the units of `x` per person. A total from a
#'   year without a population is `NA`, with a warning.
#' @source Australian Bureau of Statistics, National, state and territory
#'   population, licensed under CC BY 4.0. Downloaded on 17 December 2026.
#' @family prices and population
#' @export
#' @examples
#' # The net tax of all people in 2023-24, for each resident
#' ato_per_capita(329513865188, "2023-24")
ato_per_capita <- function(x, year, erp = NULL) {
  year <- check_amounts(x, year)
  if (is.null(erp)) erp <- bundled("abs_erp_annual.csv")
  people <- 1000 * by_year(year, erp, "erp_june_australia_thousands", "erp")
  warn_missing(year, people, "population")
  unname(x / people)
}
