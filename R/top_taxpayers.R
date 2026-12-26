# The Report of Entity Tax Information (corporate tax transparency).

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
#' with `NA` for `tax_payable` paid no company tax for the year. Do not drop
#' those companies: `sum(x$tax_payable, na.rm = TRUE)` is right for a total,
#' and `mean(is.na(x$tax_payable))` is the share that had no tax to pay.
#'
#' **Late lodgers.** Each report also lists companies that lodged too late for
#' the reports of earlier years. With `late = TRUE` those that appear in later
#' reports are added to the year asked for, and `report` says where each row
#' comes from.
#'
#' The report does not say which companies are public, private or foreign. It
#' goes by the entity that lodges a return, which for a consolidated group is
#' its head company, and takes no account of groups beyond that.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. The first is
#'   2013-14. Give several for a panel. A number is the year it starts in.
#' @param sheet `"income_tax"` (the default) or `"prrt"` for the companies
#'   with petroleum resource rent tax to pay.
#' @param late `TRUE` to add companies that lodged late.
#' @param entity_type No longer used. The ATO's files have never had the type
#'   of company, so this never worked.
#'
#' @return A data frame with one row per company. For income tax: `name`,
#'   `abn` (text of 11 digits), `total_income`, `taxable_income`,
#'   `tax_payable` (Australian dollars of the year) and `year`. For petroleum
#'   resource rent tax: `name`, `abn`, `prrt_payable` and `year`.
#' @source Australian Taxation Office, Corporate tax transparency, on
#'   [data.gov.au](https://data.gov.au/data/dataset/corporate-transparency).
#' @references
#' Commonwealth of Australia. \emph{Taxation Administration Act 1953},
#'   section 3C, under which the data are published.
#'
#' The Treasury (2013). \emph{Improving the transparency of Australia's
#'   business tax system}. Discussion paper, 3 April 2013.
#'   \url{https://treasury.gov.au/consultation/improving-the-transparency-of-australias-business-tax-system}
#' @family companies
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   x <- ato_top_taxpayers("2023-24")
#'   head(x[order(-x$tax_payable), c("name", "total_income", "tax_payable")])
#'   # The share of large companies with no tax to pay
#'   mean(is.na(x$tax_payable))
#' })
#' options(op)
#' }
ato_top_taxpayers <- function(year = "latest", sheet = c("income_tax", "prrt"), late = FALSE, entity_type = NULL) {
  if (!is.null(entity_type) && !identical(entity_type, "all")) {
    cli::cli_abort(c("The ATO's report does not say whether a company is public, private or foreign.",
                     "i" = "{.arg entity_type} never had any effect. Leave it out."), call = NULL)
  }
  # Up to version 0.1.2 the second argument was `entity_type`.
  sheet <- match.arg(sheet)
  check_flag(late, "late")
  if (late && sheet == "prrt") cli::cli_abort("{.code late = TRUE} works for income tax only.", call = NULL)

  years <- dataset_years("corporate-transparency")
  year <- ato_year(year)
  if (identical(year, "latest")) year <- max(years)
  lost <- setdiff(year, years)
  if (length(lost) > 0L) {
    cli::cli_abort(c("There is no report of company tax for {lost}.", "i" = "There are {length(years)}, from {min(years)} to {max(years)}."),
                   class = "ato_no_table", call = NULL)
  }

  read_one <- function(y) {
    file <- dataset_file("corporate-transparency", paste0("^", y, "|", y), paste("the report for", y),
                         title = paste("Report of entity tax information,", y))
    df <- read_transparency(file, y, sheet)
    if (nrow(df) == 0L) {
      cli::cli_abort("The report for {y} has no table of {if (sheet == 'prrt') 'petroleum resource rent tax' else 'income tax'}.",
                     class = "ato_no_table", call = NULL)
    }
    new_ato_tbl(df, file, paste0("Tax of large companies, ", if (sheet == "prrt") "petroleum resource rent tax, ", y))
  }

  parts <- lapply(sort(year), function(y) {
    df <- read_one(y)
    others <- sum(df$year != y)
    # Late lodgers appear in the reports for the next two years.
    after <- if (late) utils::head(sort(years[years > y]), 2L)
    rows <- list(cbind(as.data.frame(df)[df$year == y, ], report = rep(y, sum(df$year == y))))
    sources <- list(df)
    for (r in after) {
      more <- read_one(r)
      sources <- c(sources, list(more))
      hit <- more$year == y
      rows <- c(rows, list(cbind(as.data.frame(more)[hit, ], report = rep(r, sum(hit)))))
    }
    out <- do.call(rbind, rows)
    if (!late) out$report <- NULL
    if (others > 0L && !late) {
      cli::cli_inform(c("i" = "Left out {others} compan{?y/ies} in the {y} report that lodged late for an earlier year."))
    }
    joined_tbl(out, sources, attr(df, "ato_title"))
  })
  if (length(parts) == 1L) return(parts[[1L]])
  joined_tbl(do.call(rbind, lapply(parts, as.data.frame)), parts,
             paste0("Tax of large companies, ", min(year), " to ", max(year)))
}

# Up to 2015-16 the petroleum tax is a second table further down the sheet of
# income tax, and companies that lodged late are on a sheet named for their
# year. Since then the petroleum tax has its own sheet and late lodgers are
# told apart by a column. So this looks for rows of headings, wherever they
# are.
read_transparency <- function(file, year, table) {
  sheets <- readxl::excel_sheets(file$path)
  # The first report came out in two parts, and later as the two combined.
  if ("Combined" %in% sheets && table == "income_tax") sheets <- "Combined"
  parts <- list()
  for (sheet in sheets) {
    x <- sheet_text(file$path, sheet)
    tops <- which(grepl("^(entity )?name$", x[[1L]], ignore.case = TRUE))
    for (i in seq_along(tops)) {
      head <- squish(unlist(x[tops[i], ], use.names = FALSE))
      find <- function(pattern) which(grepl(pattern, head, ignore.case = TRUE))[1L]
      at <- c(name = 1L, abn = find("^abn$"), prrt_payable = find("^prrt payable"),
              total_income = find("^total income"), taxable_income = find("^taxable income"),
              tax_payable = find("^tax payable"), year = find("^income year"))
      wanted <- if (table == "prrt") c("name", "abn", "prrt_payable") else c("name", "abn", "total_income", "taxable_income", "tax_payable")
      if (is.na(at[[wanted[3L]]])) next
      if (anyNA(at[wanted])) {
        stop_layout(file, sheet, paste0("no column for ", paste(wanted[is.na(at[wanted])], collapse = " and ")))
      }
      end <- if (i < length(tops)) tops[i + 1L] - 1L else nrow(x)
      body <- x[seq_len(nrow(x)) > tops[i] & seq_len(nrow(x)) <= end, ]
      # A company has a figure. The titles and notes between tables do not.
      body <- body[!is.na(body[[1L]]) & !is.na(body[[at[[wanted[3L]]]]]), ]
      out <- stats::setNames(lapply(wanted, function(n) body[[at[[n]]]]), wanted)
      out$abn <- pad_code(gsub(" ", "", out$abn, fixed = TRUE), 11L)
      for (n in wanted[-(1:2)]) {
        out[[n]] <- as_number(out[[n]])
        if (length(attr(out[[n]], "bad")) > 0L) {
          stop_layout(file, sheet, paste0("text in the column ", n, ": ", attr(out[[n]], "bad")[1L]))
        }
        attributes(out[[n]]) <- NULL
      }
      stated <- if (!is.na(at[["year"]])) income_year(body[[at[["year"]]]]) else rep(income_year(sheet), nrow(body))
      out$year <- ifelse(is.na(stated), year, stated)
      parts <- c(parts, list(as.data.frame(out)))
    }
  }
  if (length(parts) == 0L) return(data.frame())
  do.call(rbind, parts)
}

# The income years in the names of a dataset's files.
dataset_years <- function(id) {
  files <- ato_dataset(id)$resources
  found <- file_years(files$url, files$name)
  if (length(found) == 0L) {
    stop_download(c("Found no file named for an income year in the dataset {.val {id}}.",
                    "i" = "{.code ato_meta(\"{id}\")$resource_urls} lists its files."), "missing")
  }
  sort(unique(found))
}

# "2023-24" from the name of each file, or from its title. Not from the rest
# of the address, which can hold an upload date.
file_years <- function(url, title) {
  find <- function(x) {
    m <- regmatches(x, gregexpr("(?<![0-9])20[0-9]{2}[-_\u2013][0-9]{2}(?![0-9])", x, perl = TRUE))
    vapply(m, function(hits) {
      y <- income_year(gsub("_", "-", hits, fixed = TRUE))
      y <- y[!is.na(y)]
      if (length(y) > 0L) y[length(y)] else NA_character_
    }, "")
  }
  out <- find(basename(url))
  out[is.na(out)] <- find(title)[is.na(out)]
  out[!is.na(out)]
}
