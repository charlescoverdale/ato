# Tables of single taxes in Taxation Statistics: funds, GST, FBT, PAYG,
# petroleum, Medicare levy and charities.

#' Superannuation funds
#'
#' Income, deductions and tax of superannuation funds, from their tax returns.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel.
#' @param type `"apra"` (the default) for funds regulated by the Australian
#'   Prudential Regulation Authority, `"smsf"` for self-managed funds, or
#'   `"all"` for both, with a column that says which.
#' @param history `TRUE` for every year in the release, not just `year`:
#'   from 1989-90 for APRA funds and 2000-01 for self-managed funds.
#'
#' @return A data frame with one row per item and unit, in the order of the
#'   ATO's table: see [ato_individuals()] for the columns. `fund_type` is
#'   there with `type = "all"`.
#' @source Australian Taxation Office, Taxation Statistics, Superannuation
#'   funds tables 1 and 2, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#'   For assets, members and contributions of self-managed funds see
#'   `ato_download("self-managed-superannuation-funds", "annual-overview")`.
#' @references
#' Australian Taxation Office (annual). \emph{Taxation Statistics}.
#'   \url{https://www.ato.gov.au/about-ato/research-and-statistics/in-detail/taxation-statistics/}
#'
#' Australian Prudential Regulation Authority (annual). \emph{Annual
#'   superannuation bulletin}. Covers the funds that APRA regulates.
#'   \url{https://www.apra.gov.au/news-and-publications/annual-superannuation-bulletin}
#'
#' Commonwealth of Australia. \emph{Superannuation Industry
#'   (Supervision) Act 1993}; \emph{Superannuation Guarantee
#'   (Administration) Act 1992}.
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   funds <- ato_super_funds("2023-24", type = "all")
#'   funds[grepl("contributions", funds$item, ignore.case = TRUE), ]
#' })
#' options(op)
#' }
ato_super_funds <- function(year = "latest", type = c("apra", "smsf", "all"), history = FALSE) {
  type <- match.arg(type)
  apra <- function() taxstats_by_year(year, "funds_apra", "APRA-regulated superannuation funds by year", sheet = "A", history = history)
  smsf <- function() taxstats_by_year(year, "funds_smsf", "self-managed superannuation funds by year", sheet = "A", history = history)
  if (type == "apra") return(apra())
  if (type == "smsf") return(smsf())
  parts <- list(APRA = apra(), SMSF = smsf())
  rows <- lapply(names(parts), function(n) {
    df <- as.data.frame(parts[[n]])
    cbind(df["year"], fund_type = rep(n, nrow(df)), df[names(df) != "year"])
  })
  columns <- unique(unlist(lapply(rows, names)))
  rows <- lapply(rows, function(d) {
    for (column in setdiff(columns, names(d))) d[[column]] <- NA
    d[columns]
  })
  joined_tbl(do.call(rbind, rows), parts, "Superannuation funds, APRA-regulated and self-managed")
}

#' Goods and services tax
#'
#' The GST tables of Taxation Statistics:
#' \describe{
#'   \item{`"overview"`}{GST payable, input tax credits and net GST, with wine
#'     equalisation tax and luxury car tax, by year from 2000-01.}
#'   \item{`"industry"`}{GST payable, credits and net GST by industry (ANZSIC
#'     group), for one year. In releases since 2015-16.}
#'   \item{`"net"`}{Net GST by range of net amount, by year.}
#'   \item{`"wet_lct"`}{Wine equalisation and luxury car tax by range of
#'     liability, by year.}
#'   \item{`"ratios"`}{Activity statement ratios: GST to sales and wages to
#'     sales, by industry, for all kinds of business together. In releases
#'     since 2015-16.}
#' }
#'
#' The ATO publishes no GST by state. Up to version 0.1.2 `table = "state"`
#' returned another table without saying so.
#'
#' A release of Taxation Statistics goes a year past its own name for GST: the
#' 2023-24 release has the figures for 2024-25. `year` is always the year of
#' the figures, and the package finds the release that has them.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel.
#' @param table Which table: see above.
#' @param history `TRUE` for every year in the release named `year`. Not
#'   for `"industry"` and `"ratios"`, which cover one year.
#' @return A data frame. The tables by year have one row per item: see
#'   [ato_individuals()] for the columns, and note that `unit` can be `"$m"`.
#'   `"industry"` has one row per industry, with `gst_records_no` and amounts
#'   in Australian dollars. `"ratios"` has one row per industry, ratio and
#'   group of businesses, with the `number`, `average` and `median`.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @references
#' Australian Taxation Office (annual). \emph{Taxation Statistics}.
#'   \url{https://www.ato.gov.au/about-ato/research-and-statistics/in-detail/taxation-statistics/}
#'
#' Commonwealth of Australia. \emph{A New Tax System (Goods and
#'   Services Tax) Act 1999}.
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   gst <- ato_gst("2023-24", "industry")
#'   head(gst[order(-gst$net_gst), ])
#' })
#' options(op)
#' }
ato_gst <- function(year = "latest", table = c("overview", "industry", "net", "wet_lct", "ratios"), history = FALSE) {
  if (identical(table, "state")) {
    cli::cli_abort(c("The ATO publishes no GST by state.",
                     "i" = "Up to version 0.1.2 {.code table = \"state\"} returned net GST by year instead."),
                   class = "ato_no_table", call = NULL)
  }
  table <- match.arg(table)
  check_flag(history, "history")
  if (table %in% c("industry", "ratios")) {
    if (history) cli::cli_abort("{.code history = TRUE} does not work for {.code table = \"{table}\"}, which covers one year.", call = NULL)
    what <- if (table == "industry") "GST by industry" else "activity statement ratios of all businesses"
    key <- if (table == "industry") "gst_industry" else "gst_ratios"
    return(over_years(year, function(y) taxstats_table(y, key, what, if (table == "ratios") "A", ahead = TRUE), what))
  }
  spec <- switch(table,
    overview = list("gst", "GST, wine equalisation tax and luxury car tax by year", "A"),
    net = list("gst_net", "net GST by range and year", NULL),
    wet_lct = list("gst_wet_lct", "wine equalisation and luxury car tax by range and year", NULL)
  )
  taxstats_by_year(year, spec[[1L]], spec[[2L]], sheet = spec[[3L]], history = history, ahead = TRUE)
}

#' Fringe benefits tax
#'
#' Fringe benefits tax returns of employers. The tax has its own year, from 1
#' April to 31 March: 2023-24 is the year to 31 March 2024.
#'
#' @param year Year, such as `"2023-24"`, or `"latest"`. A number is the year
#'   it starts in. Give several for a panel.
#' @param table `"overview"` (the default) for all items by year,
#'   `"industry"` for items by industry and taxable status, or `"size"` by
#'   range of tax payable.
#' @param history `TRUE` for every year in the release named `year`. Only
#'   for `"overview"`.
#' @return A data frame. `"overview"` has one row per item: see
#'   [ato_individuals()] for the columns. The others have one row per group,
#'   with counts in columns that end in `_no` and amounts in Australian
#'   dollars of the year. In `"industry"` the employers with no tax to pay are
#'   one row for all industries, and Australian Government departments are
#'   another.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @references
#' Commonwealth of Australia. \emph{Fringe Benefits Tax Assessment Act
#'   1986}; \emph{Treasury Laws Amendment (Electric Car Discount) Act
#'   2022}, which exempts some electric cars from 1 July 2022.
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(head(ato_fbt("2023-24")))
#' options(op)
#' }
ato_fbt <- function(year = "latest", table = c("overview", "industry", "size"), history = FALSE) {
  table <- match.arg(table)
  check_flag(history, "history")
  if (table == "overview") return(taxstats_by_year(year, "fbt", "fringe benefits tax by year", history = history, ahead = TRUE))
  if (history) cli::cli_abort("{.code history = TRUE} works for {.code table = \"overview\"} only.", call = NULL)
  what <- if (table == "industry") "fringe benefits tax by industry and taxable status" else "fringe benefits tax by range of tax"
  over_years(year, function(y) {
    out <- taxstats_table(y, paste0("fbt_", table), what, ahead = TRUE)
    # Some releases leave the heading of the ranges blank.
    if (table == "size") names(out)[names(out) == "x1"] <- "fbt_payable_range"
    out
  }, what)
}

#' Pay as you go: tax withheld and instalments
#'
#' Tax that employers and others withhold from wages and other payments, and
#' instalments that businesses and investors pay towards their own income tax.
#' By kind of entity, broad industry and, for withholding, the size of the
#' withholder.
#'
#' The industry is that of the business that withholds or pays. The ATO
#' publishes no breakdown by state.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel.
#' @param table `"withholding"` (the default) or `"instalments"`.
#' @param history `TRUE` for every year in the release named `year`.
#' @return A data frame with one row per group: `year`, `entity_type`,
#'   `broad_industry`, `withholder_type` for withholding, `clients_no` (the
#'   number of withholders or payers), and `paygw` or `paygi`, the tax in
#'   Australian dollars of the year.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   payg <- ato_payg("2023-24")
#'   tapply(payg$paygw, payg$entity_type, sum)
#' })
#' options(op)
#' }
ato_payg <- function(year = "latest", table = c("withholding", "instalments"), history = FALSE) {
  table <- match.arg(table)
  taxstats_with_years(year, paste0("payg_", table),
                      if (table == "withholding") "pay as you go tax withheld" else "pay as you go instalments", history = history,
                      ahead = TRUE)
}

#' Petroleum resource rent tax
#'
#' A tax of 40 per cent on the profits of offshore petroleum projects. This
#' gives the items of the return for all projects together. For the companies
#' that pay it see [ato_top_taxpayers()] with `sheet = "prrt"`.
#'
#' @param year Year to 30 June, such as `"2023-24"`, or `"latest"`. A number
#'   is the year it starts in. Give several for a panel.
#' @param history `TRUE` for every year in the release named `year`. The
#'   table starts in 1990-91.
#' @return A data frame with one row per item: see [ato_individuals()] for the
#'   columns.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @references
#' Commonwealth of Australia. \emph{Petroleum Resource Rent Tax
#'   Assessment Act 1987}.
#'
#' Callaghan, M. (2017). \emph{Petroleum Resource Rent Tax Review:
#'   Final Report}. The Treasury, 13 April 2017.
#'   \url{https://treasury.gov.au/review/review-of-the-petroleum-resource-rent-tax/final-report}
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(ato_prrt("2023-24"))
#' options(op)
#' }
ato_prrt <- function(year = "latest", history = FALSE) {
  taxstats_by_year(year, "prrt", "petroleum resource rent tax by year", history = history, ahead = TRUE)
}

#' Medicare levy and surcharge
#'
#' The levy of 2 per cent on most taxable incomes, and the surcharge on people
#' with higher incomes and no private hospital cover. By sex, taxable status,
#' age, taxable income and tax bracket, from the ATO's detailed table of
#' individuals.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel.
#' @param component `"levy"` (the default), `"surcharge"`, or `"total"` for
#'   both added up by the ATO.
#' @param detail `TRUE` for every group. `FALSE` (the default) adds up to one
#'   row per range of taxable income.
#' @return A data frame with one row per group: the columns that define it,
#'   `individuals_no` (everybody in the group), and the number of people who
#'   pay the levy or surcharge, and its amount in Australian dollars of the
#'   year.
#' @source Australian Taxation Office, Taxation Statistics, Individuals, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @references
#' Commonwealth of Australia. \emph{Medicare Levy Act 1986};
#'   \emph{A New Tax System (Medicare Levy Surcharge -- Fringe
#'   Benefits) Act 1999}.
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(ato_medicare_levy("2023-24", component = "surcharge"))
#' options(op)
#' }
ato_medicare_levy <- function(year = "latest", component = c("levy", "surcharge", "total"), detail = FALSE) {
  component <- match.arg(component)
  check_flag(detail, "detail")
  column <- switch(component, levy = "medicare_levy", surcharge = "medicare_levy_surcharge", total = "total_medicare_levy_liability")
  what <- paste("Medicare", if (component == "total") "levy and surcharge" else if (component == "levy") "levy" else "levy surcharge")
  over_years(year, function(y) {
    df <- taxstats_table(y, "individuals_sex", what, "A")
    need_columns(df, c("individuals_no", paste0(column, "_no"), column), "Medicare levy")
    df <- keep_source(as.data.frame(df)[c(id_columns(df), "individuals_no", paste0(column, "_no"), column)], df)
    if (!detail) {
      need_columns(df, "taxable_income_range", "Medicare levy")
      df <- add_up(df, "taxable_income_range")
    }
    df
  }, what)
}

#' Charities and gifts
#'
#' The Charities tables of Taxation Statistics:
#' \describe{
#'   \item{`"gift_recipients"`}{How many organisations can receive
#'     tax-deductible gifts, by kind.}
#'   \item{`"ancillary_funds"`}{Private and public ancillary funds, which hold
#'     money to give to charities: their number, donations received, amounts
#'     given and assets, by year.}
#'   \item{`"employees"`}{Employees of charities and hospitals with fringe
#'     benefits concessions, by kind of employer and pay.}
#'   \item{`"franking_credits"`}{Franking credits refunded to charities and
#'     other exempt entities, by year.}
#' }
#'
#' None of these gives the income or expenses of charities. The Australian
#' Charities and Not-for-profits Commission publishes those.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel.
#' @param table Which table: see above.
#' @param history `TRUE` for every year in the release named `year`. For
#'   `"ancillary_funds"` and `"franking_credits"`.
#' @return A data frame. The tables by year have one row per item: see
#'   [ato_individuals()] for the columns. `"gift_recipients"` has `as_at` (the
#'   date of the count, more than a year after the income year that the
#'   release is named for), `dgr_type` and `number`. `"employees"` has one row
#'   per kind of employer and range of pay.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(ato_charities("2023-24"))
#' options(op)
#' }
ato_charities <- function(year = "latest", table = c("gift_recipients", "ancillary_funds", "employees", "franking_credits"),
                          history = FALSE) {
  table <- match.arg(table)
  check_flag(history, "history")
  what <- switch(table, gift_recipients = "deductible gift recipients", ancillary_funds = "ancillary funds by year",
                 employees = "employees of charities and hospitals", franking_credits = "franking credits refunded to charities by year")
  key <- paste0("charities_", table)
  if (table %in% c("gift_recipients", "employees")) {
    if (history) cli::cli_abort("{.code history = TRUE} does not work for {.code table = \"{table}\"}, which covers one year.", call = NULL)
    return(over_years(year, function(y) {
      if (table == "employees") {
        out <- taxstats_table(y, key, what)
        if (!"employees_no" %in% names(out)) {
          cli::cli_abort(c("The ATO's {y} table of {what} is laid out differently: it has the pay ranges across the top.",
                           "i" = "{.fn ato_download} can read any sheet of any file."), class = "ato_no_table", call = NULL)
        }
        return(out)
      }
      # A count at a date, which is only in the notes, or in the title in
      # older releases.
      file <- taxstats_file(y, key, what)
      df <- read_wide(file)
      names(df)[1L] <- "dgr_type"
      new_ato_tbl(cbind(as_at = rep(as_at_date(file$path), nrow(df)), df), file, paste0(capital(what), ", ", file$year, " release"))
    }, what))
  }
  taxstats_by_year(year, key, what, history = history, ahead = table == "franking_credits")
}

# The date in a sentence such as "as at 31 October 2025", anywhere in a
# workbook.
as_at_date <- function(path) {
  text <- unlist(lapply(readxl::excel_sheets(path), function(s) unlist(sheet_text(path, s), use.names = FALSE)))
  found <- regmatches(text, regexpr("(?<=as at )[0-9]{1,2} [A-Z][a-z]+ [0-9]{4}", text, perl = TRUE))
  if (length(found) == 0L) return(as.Date(NA))
  part <- strsplit(found[1L], " ", fixed = TRUE)[[1L]]
  # Not as.Date("%B"), which reads month names in the user's language.
  as.Date(sprintf("%s-%02d-%02d", part[3L], match(part[2L], month.name), as.integer(part[1L])))
}
