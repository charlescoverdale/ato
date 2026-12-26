# Reference tables that come with the package. All are made by data-raw/.

#' Reference tables: postcodes, industries, prices, population and the budget
#'
#' These come with the package, so they need no download. Printing one shows
#' where it came from and when it was made.
#'
#' \describe{
#'   \item{`"postcode"`}{Every postcode in the ATO's table for 2023-24, with
#'     its `state` and `sa4` (Statistical Area Level 4). Where a postcode spans
#'     several areas the ATO puts it in the one with most of it. Postcodes with
#'     few taxpayers are not in the table.}
#'   \item{`"anzsic"`}{The industry codes used on tax returns: the five-digit
#'     `industry_code` and its name `industry`, and the `group` (three digits)
#'     and `division` (a letter) it belongs to in the Australian and New
#'     Zealand Standard Industrial Classification (ANZSIC) 2006.}
#'   \item{`"anzsco"`}{The eight major groups of the Australian and New Zealand
#'     Standard Classification of Occupations (ANZSCO). They are the first
#'     digit of the ATO's occupation codes. The groups are the same in the
#'     editions of 2013, 2021 and 2022; codes within them changed.}
#'   \item{`"cpi"`}{The consumer price index by financial year: the mean of the
#'     four quarters, all groups, eight capital cities, with 2011-12 as 100.
#'     `base_2011_12` is the same with 2011-12 as 1.}
#'   \item{`"erp"`}{Estimated resident population at 30 June, the last day of
#'     the financial year, in thousands.}
#'   \item{`"budget"`}{Tax receipts from the Final Budget Outcome of each year
#'     from 2019-20, in billions of Australian dollars, with the table each
#'     came from. [ato_reconcile()] uses it.}
#' }
#'
#' @param name Which table: see above.
#' @return A data frame.
#' @source Australian Taxation Office, Taxation Statistics 2023-24 (postcodes
#'   and industries); Australian Bureau of Statistics (occupations, prices and
#'   population); the Treasury, Final Budget Outcome (receipts).
#' @family helpers
#' @export
#' @examples
#' pc <- ato_crosswalk("postcode")
#' pc[pc$postcode %in% c("0800", "3000"), ]
#' tail(ato_crosswalk("cpi"))
ato_crosswalk <- function(name = c("anzsic", "anzsco", "postcode", "cpi", "erp", "budget")) {
  name <- match.arg(name)
  file <- c(anzsic = "industries.csv", anzsco = "occupations.csv", postcode = "postcodes.csv",
            cpi = "abs_cpi_annual.csv", erp = "abs_erp_annual.csv", budget = "budget_reference_totals.csv")[[name]]
  df <- bundled_read(file)
  # Codes stay as text, or 0800 would become 800.
  for (n in intersect(names(df), c("cpi_all_groups_australia", "base_2011_12", "erp_june_australia_thousands", "value_aud_billion"))) {
    df[[n]] <- as.numeric(df[[n]])
  }
  df$note <- NULL
  bundled_tbl(df, file)
}
