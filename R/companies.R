# Companies: Taxation Statistics, Companies tables.

COMPANY_TABLES <- list(
  industry = list("companies_industry", "companies by industry", "A"),
  sub_industry = list("companies_industry", "companies by business activity", "B"),
  snapshot = list("companies_snapshot", "companies: selected items by year", "A"),
  industry_by_year = list("companies_industry_by_year", "companies: key items by industry and year", NULL),
  net_tax = list("companies_net_tax", "companies by net tax and type", NULL),
  entity_type = list("companies_entity_type", "companies by type, taxable status and taxable income", "A"),
  taxable_status = list("companies_taxable_status", "companies by taxable status, type and size", "A"),
  size = list("companies_size", "companies by size and taxable income", NULL),
  ratios = list("companies_ratios", "financial ratios of companies", "A"),
  international = list("companies_international", "international related party dealings of companies by year", NULL)
)

#' Companies
#'
#' The Companies tables of Taxation Statistics:
#' \describe{
#'   \item{`"industry"`}{All items of the company tax return, by industry
#'     (ANZSIC group, three digits).}
#'   \item{`"sub_industry"`}{The same by business activity (five digits).
#'     Activities with few companies are put together.}
#'   \item{`"snapshot"`}{All items for all companies.}
#'   \item{`"industry_by_year"`}{A few main items by industry, for every year
#'     from 2009-10. In releases since 2017-18.}
#'   \item{`"net_tax"`}{All items, by type of company and range of net tax.}
#'   \item{`"entity_type"`}{All items, by type of company (private, public,
#'     strata title, other), taxable status and range of taxable income.}
#'   \item{`"taxable_status"`}{All items, by taxable status, type and size.}
#'   \item{`"size"`}{All items, by size and range of taxable income. In
#'     releases since 2022-23.}
#'   \item{`"ratios"`}{Return on assets, profit margin and other ratios, by
#'     size, taxable status and industry.}
#'   \item{`"international"`}{Dealings with related parties abroad, by year.}
#' }
#'
#' The ATO renumbers these tables from year to year, so the package finds each
#' by the name of its file. Size is the ATO's grouping by total business
#' income.
#'
#' Up to version 0.1.2 five of these labels gave a table other than the one
#' they named. `"key_items_by_size"`, `"industry_by_size"`, `"source"` and
#' `"expenses"` stand for tables the ATO does not publish and are gone.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel.
#' @param table Which table: see above.
#' @param industry Text to look for in the names of industries, such as
#'   `"mining"`, for the tables by industry.
#' @param history `TRUE` for every year in the release, not just `year`. For
#'   `"snapshot"`, `"industry_by_year"` and `"international"`.
#'
#' @return A data frame. For tables of all items there is one row per group,
#'   and for each item the number of companies with it, in a column that ends
#'   in `_no`, and its amount in Australian dollars of the year. `"snapshot"`
#'   and `"international"` have one row per item instead: see
#'   [ato_individuals()] for the columns.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @references
#' Australian Taxation Office (annual). \emph{Taxation Statistics}.
#'   \url{https://www.ato.gov.au/about-ato/research-and-statistics/in-detail/taxation-statistics/}
#'
#' Australian Bureau of Statistics (2013). \emph{Australian and New
#'   Zealand Standard Industrial Classification (ANZSIC), 2006
#'   (Revision 2.0)}. Catalogue 1292.0.
#' @family companies
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   mining <- ato_companies("2023-24", industry = "mining")
#'   mining[, c("fine_industry", "companies_no", "total_income", "net_tax")]
#' })
#' options(op)
#' }
ato_companies <- function(year = "latest",
                          table = c("industry", "sub_industry", "snapshot", "industry_by_year", "net_tax",
                                    "entity_type", "taxable_status", "size", "ratios", "international"),
                          industry = NULL, history = FALSE) {
  gone <- c(key_items_by_size = "net_tax", industry_by_size = "ratios", source = "snapshot", expenses = "snapshot")
  if (is.character(table) && length(table) == 1L && table %in% names(gone)) {
    use <- gone[[table]]
    cli::cli_abort(c("The ATO publishes no table of companies called {.val {table}}.",
                     "i" = "Up to version 0.1.2 this gave a different table from the one its name says.",
                     "i" = "{.code table = \"{use}\"} is the closest. See {.code ?ato_companies}."),
                   class = "ato_no_table", call = NULL)
  }
  table <- match.arg(table)
  check_flag(history, "history")
  spec <- COMPANY_TABLES[[table]]
  if (table %in% c("snapshot", "international")) {
    out <- taxstats_by_year(year, spec[[1L]], spec[[2L]], sheet = spec[[3L]], history = history)
  } else if (table == "industry_by_year") {
    out <- taxstats_with_years(year, spec[[1L]], spec[[2L]], sheet = spec[[3L]], history = history)
  } else {
    if (history) cli::cli_abort("{.code history = TRUE} does not work for {.code table = \"{table}\"}, which covers one year.", call = NULL)
    out <- over_years(year, function(y) {
      one <- taxstats_table(y, spec[[1L]], spec[[2L]], spec[[3L]])
      # Three releases count company returns, one for each company.
      names(one)[names(one) == "returns_no"] <- "companies_no"
      one
    }, spec[[2L]])
  }
  if (!is.null(industry)) out <- pick_industry(out, industry, "industry")
  out
}

# Rows of an industry, by any of the columns that name one.
pick_industry <- function(df, text, arg) {
  columns <- intersect(c("broad_industry", "fine_industry", "business_description", "industry"), names(df))
  if (length(columns) == 0L) {
    cli::cli_abort("{.arg {arg}} works only for tables by industry, and this is not one.", call = NULL)
  }
  hit <- Reduce(`|`, lapply(columns, function(column) contains(df[[column]], text)))
  keep_rows(df, hit, arg, text)
}

#' Businesses by industry
#'
#' Companies, and individuals with a business, by industry.
#'
#' For companies this is the ATO's table by industry group. For individuals
#' the ATO's table goes only as far as the broad industry, and by sex and
#' state. It covers people with a business, not all workers in an industry.
#' Releases up to 2018-19 also have everyone else, as `"X. Other individuals"`,
#' or in 2012-13 within `"U. Other"`: leave those out to compare years.
#'
#' With `entity = "all"` both are added up to broad industries and stacked,
#' with the columns that they share: a sole trader's tax return and a company's
#' have few items in common. Partnerships and trusts are not included.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. Give several
#'   for a panel.
#' @param entity `"company"` (the default), `"individual"` or `"all"`.
#' @param anzsic Text to look for in the names of industries.
#' @return A data frame. Columns that end in `_no` are counts and the others
#'   are Australian dollars of the year. For `"all"` the first columns are
#'   `year`, `entity` and `broad_industry`, and `entities_no` is the number of
#'   companies or people.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family companies
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(head(ato_industry("2023-24", "company", "manufacturing")))
#' options(op)
#' }
ato_industry <- function(year = "latest", entity = c("company", "individual", "all"), anzsic = NULL) {
  entity <- match.arg(entity)
  company <- function(y) taxstats_table(y, "companies_industry", "companies by industry", "A")
  person <- function(y) taxstats_table(y, "individuals_industry", "individuals with a business by industry, sex and state")
  both <- function(y) {
    parts <- list(Companies = company(y), Individuals = person(y))
    rows <- lapply(names(parts), function(n) {
      df <- add_up(parts[[n]], "broad_industry")
      names(df)[names(df) %in% c("companies_no", "individuals_no")] <- "entities_no"
      cbind(entity = rep(n, nrow(df)), as.data.frame(df))
    })
    shared <- intersect(names(rows[[1L]]), names(rows[[2L]]))
    out <- joined_tbl(do.call(rbind, lapply(rows, `[`, shared)), parts,
                      paste0("Companies and individuals with a business by industry, ", attr(parts[[1L]], "ato_year")))
    attr(out, "ato_year") <- attr(parts[[1L]], "ato_year")
    out
  }
  out <- over_years(year, switch(entity, company = company, individual = person, all = both),
                    switch(entity, company = "companies by industry", individual = "individuals with a business by industry",
                           all = "companies and individuals with a business by industry"))
  if (!is.null(anzsic)) out <- pick_industry(out, anzsic, "anzsic")
  out
}
