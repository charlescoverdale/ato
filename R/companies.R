#' Companies
#'
#' The Companies tables of Taxation Statistics:
#' \describe{
#'   \item{`"industry"`}{All items of the company tax return, by industry
#'     group (three digits of the ANZSIC industry classification).}
#'   \item{`"sub_industry"`}{The same by business activity (five digits), from
#'     2015-16. Activities with few companies are put together. The first three
#'     releases have few items, and net tax is in it from 2018-19.}
#'   \item{`"snapshot"`}{All items for all companies.}
#'   \item{`"industry_by_year"`}{A few main items by industry group, for every
#'     year from 2009-10. In releases from 2017-18, and with net tax from
#'     2022-23. Each year is as it was first counted, so the amounts are up to 8
#'     per cent, and the numbers of companies up to 9 per cent, below those in
#'     `"snapshot"`, which has later returns too.}
#'   \item{`"net_tax"`}{All items, by type of company and range of net tax.}
#'   \item{`"entity_type"`}{All items, by type of company (private, public,
#'     strata title, other), taxable status and range of taxable income.}
#'   \item{`"taxable_status"`}{All items, by taxable status, type and size.}
#'   \item{`"size"`}{All items, by size and range of taxable income. In
#'     releases from 2022-23.}
#'   \item{`"ratios"`}{Return on assets, profit margin and other ratios, by
#'     size, taxable status and industry.}
#'   \item{`"international"`}{Dealings with related parties abroad, for every
#'     year from 2012-13. In releases from 2013-14.}
#' }
#'
#' The ATO renumbers these tables from year to year, so the package finds each
#' by the name of its file. A release that does not have a table gives an error.
#' Size is the ATO's grouping by total income: micro companies have under AUD 2
#' million, and very large ones AUD 250 million or more.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. The first is
#'   `"2011-12"`. A number is the year it starts in. Give several to put the
#'   years on top of each other.
#' @param table Which table: see above.
#' @param industry Keep industries whose name contains this text, such as
#'   `"mining"`, for the tables by industry.
#' @param history `TRUE` for every year in the release, not just `year`. For
#'   `"snapshot"`, `"industry_by_year"` and `"international"`.
#'
#' @return A data frame. For most tables there is one row per group, and for
#'   each item the number of companies with it, in a column that ends in
#'   `_no`, and its amount in Australian dollars of the year. `"snapshot"` and
#'   `"international"` have one row per item instead, with the columns of
#'   [ato_individuals()]. Their `unit` is `NA` where the ATO gives none.
#' @source Australian Taxation Office, Taxation Statistics, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#'   Industries: Australian Bureau of Statistics, Australian and New Zealand
#'   Standard Industrial Classification (ANZSIC) 2006.
#' @family companies
#' @export
#' @examplesIf interactive()
#' mining <- ato_companies("2023-24", industry = "mining")
#' mining[, c("fine_industry", "companies_no", "total_income", "net_tax")]
ato_companies <- function(year = "latest",
                          table = c("industry", "sub_industry", "snapshot", "industry_by_year", "net_tax",
                                    "entity_type", "taxable_status", "size", "ratios", "international"),
                          industry = NULL, history = FALSE) {
  table <- check_choice(table, c("industry", "sub_industry", "snapshot", "industry_by_year", "net_tax",
                                 "entity_type", "taxable_status", "size", "ratios", "international"), "table")
  if (!is.null(industry)) {
    words <- check_words(industry, "industry", "mining")
    if (!table %in% c("industry", "sub_industry", "industry_by_year", "ratios")) {
      cli::cli_abort("{.arg industry} works only for tables by industry, and {.val {table}} is not one.", call = NULL)
    }
  }
  taxstats(year, table, history, tidy = function(df) {
    # Three releases count company returns, one for each company.
    names(df)[names(df) == "returns_no"] <- "companies_no"
    if (is.null(industry)) return(df)
    columns <- intersect(c("broad_industry", "fine_industry", "business_description"), names(df))
    keep_rows(df, Reduce(`|`, lapply(df[columns], contains, words)), "industry", industry)
  })
}

#' Tax of large companies, by name
#'
#' The ATO's yearly report of the total income, taxable income and tax payable
#' of every large company, which section 3C of the Taxation Administration Act
#' 1953 requires. It covers Australian public and foreign-owned companies with
#' total income of AUD 100 million or more, and Australian-owned private
#' companies with AUD 200 million or more up to 2021-22 and AUD 100 million
#' or more from 2022-23.
#'
#' **Blank is not missing.** The law does not let the ATO publish an amount of
#' zero or less, so it leaves those blank, and they are `NA` here. A company
#' with `NA` for `tax_payable` had no company tax to pay for the year. Do not
#' drop those companies: `sum(x$tax_payable, na.rm = TRUE)` is right for a
#' total, and `mean(is.na(x$tax_payable))` is the share with no tax to pay.
#'
#' Each report also lists companies that lodged too late for an earlier report.
#' They are left out, with a message that says how many.
#'
#' The report does not say which companies are public, private or foreign. It
#' goes by the entity that lodges a return, which for a consolidated group is
#' its head company, and takes no account of groups beyond that.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. The first is
#'   `"2013-14"`. A number is the year it starts in. Give several to put the
#'   years on top of each other.
#' @param sheet `"income_tax"` (the default) or `"prrt"` for the companies
#'   with petroleum resource rent tax to pay.
#'
#' @return A data frame with one row per company. For income tax: `name`,
#'   `abn` (the Australian Business Number, text of 11 digits, `NA` for the few
#'   without one), `total_income`, `taxable_income`, `tax_payable` (Australian
#'   dollars of the year) and `year`. For petroleum resource rent tax: `name`,
#'   `abn`, `prrt_payable` and `year`.
#' @source Australian Taxation Office, Corporate tax transparency, on
#'   [data.gov.au](https://data.gov.au/data/dataset/corporate-transparency).
#' @family companies
#' @export
#' @examplesIf interactive()
#' x <- ato_top_taxpayers("2023-24")
#' head(x[order(-x$tax_payable), c("name", "total_income", "tax_payable")])
#' # The share of large companies with no tax to pay
#' mean(is.na(x$tax_payable))
ato_top_taxpayers <- function(year = "latest", sheet = c("income_tax", "prrt")) {
  year <- unique(check_year(year))
  sheet <- check_choice(sheet, c("income_tax", "prrt"), "sheet")
  files <- ato_dataset("corporate-transparency")$files
  files <- files[grepl("\\.xlsx?$", files$file, ignore.case = TRUE), ]
  covers <- file_years(files$file)
  if (all(is.na(covers))) stop_layout("the list of reports of company tax", "no file named for an income year")
  if (identical(year, "latest")) year <- max(covers, na.rm = TRUE)
  lost <- setdiff(year, covers)
  if (length(lost) > 0L) {
    cli::cli_abort(c("There is no report of company tax for {lost}.",
                     "i" = "The reports run from {min(covers, na.rm = TRUE)} to {max(covers, na.rm = TRUE)}."), class = "ato_no_table", call = NULL)
  }
  parts <- lapply(sort(year), function(y) {
    what <- paste("Report of Entity Tax Information,", y)
    hit <- which(covers == y)
    if (length(hit) > 1L) stop_layout(what, "more than one file", files$file[hit])
    df <- read_transparency(dataset_file(files[hit, ], what), what, y, sheet)
    late <- sum(df$year != y)
    if (late > 0L) cli::cli_inform(c("i" = "Left out {late} compan{?y/ies} in the {y} report that lodged late for an earlier year."))
    with_source(df[df$year == y, ], files$url[hit])
  })
  with_source(do.call(rbind, parts), unlist(lapply(parts, attr, "source")))
}

# Up to 2015-16 the petroleum tax is a second table further down the sheet of
# income tax, and companies that lodged late are on a sheet named for their
# year. Since then the petroleum tax has its own sheet and late lodgers are
# told apart by a column. So this looks for rows of headings, wherever they
# are.
read_transparency <- function(path, what, year, table) {
  sheets <- readxl::excel_sheets(path)
  # The first report came out in two parts, and later as the two combined.
  if ("Combined" %in% sheets && table == "income_tax") sheets <- "Combined"
  wanted <- if (table == "prrt") c("name", "abn", "prrt_payable") else c("name", "abn", "total_income", "taxable_income", "tax_payable")
  parts <- list()
  for (sheet in sheets) {
    x <- sheet_text(path, sheet)
    if (ncol(x) == 0L) next
    tops <- which(grepl("^(entity )?name$", x[[1L]], ignore.case = TRUE))
    for (i in seq_along(tops)) {
      head <- unlist(x[tops[i], ], use.names = FALSE)
      find <- function(pattern) which(grepl(pattern, head, ignore.case = TRUE))[1L]
      at <- c(name = 1L, abn = find("^abn$"), prrt_payable = find("^prrt payable"),
              total_income = find("^total income"), taxable_income = find("^taxable income"),
              tax_payable = find("^tax payable"), year = find("^income year"))
      if (is.na(at[[wanted[3L]]])) next
      if (anyNA(at[wanted])) {
        stop_layout(what, paste0("no column for ", paste(wanted[is.na(at[wanted])], collapse = " and ")), sheet)
      }
      end <- if (i < length(tops)) tops[i + 1L] - 1L else nrow(x)
      body <- x[seq_len(nrow(x)) > tops[i] & seq_len(nrow(x)) <= end, ]
      # A company has a figure. The titles and notes between tables do not.
      body <- body[!is.na(body[[1L]]) & !is.na(body[[at[[wanted[3L]]]]]), ]
      out <- stats::setNames(lapply(wanted, function(n) body[[at[[n]]]]), wanted)
      out$abn <- pad_code(gsub(" ", "", out$abn, fixed = TRUE), 11L)
      for (n in wanted[-(1:2)]) out[[n]] <- all_numbers(out[[n]], what, n)
      stated <- if (!is.na(at[["year"]])) income_year(body[[at[["year"]]]]) else rep(income_year(sheet), nrow(body))
      out$year <- ifelse(is.na(stated), year, stated)
      parts <- c(parts, list(as.data.frame(out)))
    }
  }
  if (length(parts) == 0L) {
    stop_layout(what, paste("no table of", if (table == "prrt") "petroleum resource rent tax" else "income tax"))
  }
  do.call(rbind, parts)
}

# "2023-24" from a file's name, NA if it has no income year.
file_years <- function(file) {
  hits <- regmatches(file, gregexpr("(?<![0-9])20[0-9]{2}[-_\u2013][0-9]{2}(?![0-9])", file, perl = TRUE))
  vapply(hits, function(h) {
    y <- unique(stats::na.omit(income_year(gsub("_", "-", h, fixed = TRUE))))
    if (length(y) == 1L) y else NA_character_
  }, "")
}
