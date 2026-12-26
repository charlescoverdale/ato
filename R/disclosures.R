# Datasets of their own: R&D claims, the voluntary code, related parties,
# benchmarks, tax gaps and study loans.

#' R&D tax incentive: spending claimed, by company
#'
#' Every company that claimed the research and development tax incentive, with
#' the spending it claimed. The ATO has published this since 2021-22. It gives
#' neither the tax offset that a company received nor its industry or size.
#'
#' Companies can amend a claim later. Then the next report has another row for
#' the earlier year, with the amended amount. This function returns the claims
#' of the year asked for from its own report, and with `amended = TRUE` the
#' rows on that year in later reports too, marked by `report`.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel.
#' @param amended `TRUE` to add rows from later reports.
#' @return A data frame with one row per claim: `name`, `abn` (the Australian
#'   Business Number, or company number of 9 digits where there is none, as
#'   text), `rd_expenditure` (notional deductions less feedstock adjustments,
#'   in Australian dollars of the year), `amended_rd_expenditure` (`NA` where
#'   nothing was amended) and `year`.
#' @source Australian Taxation Office, Research and development tax incentive,
#'   on [data.gov.au](https://data.gov.au/data/dataset/research-and-development-tax-incentive).
#' @references
#' Commonwealth of Australia. \emph{Income Tax Assessment Act 1997},
#'   Division 355 (research and development); \emph{Taxation
#'   Administration Act 1953}, section 3H, under which the data are
#'   published.
#'
#' Australian Taxation Office (annual). \emph{R&D tax incentive
#'   transparency report}.
#'   \url{https://www.ato.gov.au/rdtaxtransparency}
#'
#' Ferris, B., Finkel, A. and Fraser, J. (2016). \emph{Review of the
#'   R&D Tax Incentive}. Australian Government, 4 April 2016.
#'   \url{https://www.industry.gov.au/publications/2016-review-rd-tax-incentive}
#' @family companies
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   rd <- ato_rdti("2023-24")
#'   head(rd[order(-rd$rd_expenditure), c("name", "rd_expenditure")])
#' })
#' options(op)
#' }
ato_rdti <- function(year = "latest", amended = FALSE) {
  check_flag(amended, "amended")
  # The names of two of the files do not say which year they are for, so the
  # year of a report is the last one in it.
  id <- "research-and-development-tax-incentive"
  files <- ato_dataset(id)$resources
  files <- files[grepl("\\.xlsx?$", files$url, ignore.case = TRUE), ]
  if (nrow(files) == 0L) stop_download("The dataset {.val {id}} has no workbooks.", "missing")
  reports <- lapply(files$url, function(url) read_rdti(id, url))
  years <- vapply(reports, function(r) attr(r, "ato_year"), "")
  year <- ato_year(year)
  if (identical(year, "latest")) year <- max(years)
  lost <- setdiff(year, years)
  if (length(lost) > 0L) {
    cli::cli_abort(c("There is no report of R&D claims for {lost}.", "i" = "There are reports for {sort(years)}."),
                   class = "ato_no_table", call = NULL)
  }
  parts <- lapply(sort(year), function(y) {
    own <- reports[[which(years == y)[1L]]]
    use <- if (amended) c(list(own), reports[years > y]) else list(own)
    rows <- lapply(use, function(r) {
      d <- as.data.frame(r)[r$year == y, ]
      if (amended) d$report <- rep(attr(r, "ato_year"), nrow(d))
      d
    })
    joined_tbl(do.call(rbind, rows), use, paste0("Companies that claimed the R&D tax incentive, ", y))
  })
  if (length(parts) == 1L) return(parts[[1L]])
  joined_tbl(do.call(rbind, lapply(parts, as.data.frame)), parts,
             paste0("Companies that claimed the R&D tax incentive, ", min(year), " to ", max(year)))
}

read_rdti <- function(id, url) {
  file <- dataset_file(id, NULL, "R&D claims", title = "Report of R&D tax incentive claims", url = url)
  sheet <- data_sheets(file$path)[1L]
  x <- sheet_text(file$path, sheet)
  top <- which(grepl("^(company )?name$", x[[1L]], ignore.case = TRUE))[1L]
  if (is.na(top)) stop_layout(file, sheet, "no row that starts with 'Name' or 'Company name'")
  head <- squish(unlist(x[top, ], use.names = FALSE))
  at <- c(abn = grep("^ABN", head)[1L], rd_expenditure = grep("^Total R&D expenditure", head)[1L],
          amended_rd_expenditure = grep("^Total amended", head)[1L], year = grep("^Income year", head, ignore.case = TRUE)[1L])
  if (anyNA(at)) stop_layout(file, sheet, paste("no column for", names(at)[is.na(at)][1L]))
  body <- x[seq_len(nrow(x)) > top, ]
  body <- body[!is.na(body[[1L]]) & !is.na(income_year(body[[at[["year"]]]])), ]
  number <- body[[at[["abn"]]]]
  number <- gsub(" ", "", number, fixed = TRUE)
  figure <- function(name) {
    v <- as_number(body[[at[[name]]]])
    if (length(attr(v, "bad")) > 0L) stop_layout(file, sheet, paste0("text in the column ", name, ": ", attr(v, "bad")[1L]))
    as.numeric(v)
  }
  df <- data.frame(name = body[[1L]], abn = ifelse(nchar(number) > 9L, pad_code(number, 11L), pad_code(number, 9L)),
                   rd_expenditure = figure("rd_expenditure"), amended_rd_expenditure = figure("amended_rd_expenditure"),
                   year = income_year(body[[at[["year"]]]]))
  file$year <- max(df$year)
  new_ato_tbl(df, file, paste0("Companies that claimed the R&D tax incentive, ", file$year))
}

#' Companies' own tax reports under the voluntary code
#'
#' A list of the reports that companies have published under the Voluntary Tax
#' Transparency Code, with links. It has no tax figures: those are in the
#' reports. For figures see [ato_top_taxpayers()].
#'
#' Companies report on their own income years, which can end in any month.
#'
#' @param year Income year in which the company's year ends, such as
#'   `"2023-24"`: any date from 1 July 2023 to 30 June 2024. `"latest"` (the
#'   default) gives the whole list. Give several years for more.
#' @return A data frame with one row per company and year: `name`, `abn`,
#'   `business_size`, `year_ending` (a date), `parent_origin` (Australia or
#'   foreign), `disclosure` (which parts of the code the report covers),
#'   `last_updated`, `first_notified` and `report` (the text the company gave:
#'   usually an address, sometimes only the name of a file).
#' @source Australian Taxation Office, Voluntary Tax Transparency Code, on
#'   [data.gov.au](https://data.gov.au/data/dataset/voluntary-tax-transparency-code).
#' @family companies
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(head(ato_vttc("2023-24")[, c("name", "year_ending", "report")]))
#' options(op)
#' }
ato_vttc <- function(year = "latest") {
  year <- ato_year(year)
  file <- dataset_file("voluntary-tax-transparency-code", "notification", "the list of reports",
                       title = "Voluntary Tax Transparency Code, reports published")
  sheet <- data_sheets(file$path)[1L]
  x <- sheet_text(file$path, sheet)
  top <- which(grepl("^signatory name", x[[1L]], ignore.case = TRUE))[1L]
  if (is.na(top)) stop_layout(file, sheet, "no row that starts with 'Signatory name'")
  head <- unlist(x[top, ], use.names = FALSE)
  find <- c(name = "^signatory name", abn = "^abn", business_size = "size", year_ending = "year ending",
            parent_origin = "parent", disclosure = "disclosure", last_updated = "last updated",
            first_notified = "originally received", report = "^links")
  at <- vapply(find, function(p) grep(p, head, ignore.case = TRUE)[1L], 1L)
  if (anyNA(at)) stop_layout(file, sheet, paste("no column for", names(at)[is.na(at)][1L]))
  body <- x[seq_len(nrow(x)) > top, at]
  names(body) <- names(find)
  body <- body[!is.na(body$name) & !is.na(body$abn), ]
  body$abn <- pad_code(gsub(" ", "", body$abn, fixed = TRUE), 11L)
  for (n in c("year_ending", "last_updated", "first_notified")) body[[n]] <- excel_date(body[[n]])
  title <- "Reports published under the Voluntary Tax Transparency Code"
  if (!identical(year, "latest")) {
    ends <- ifelse(as.integer(format(body$year_ending, "%m")) >= 7L, 0L, 1L)
    start <- as.integer(format(body$year_ending, "%Y")) - ends
    body <- body[start %in% year_start(year), ]
    title <- paste0(title, ", ", paste(year, collapse = ", "))
    if (nrow(body) == 0L) cli::cli_warn("The list has no report for {year}.")
  }
  new_ato_tbl(as.data.frame(body), file, title)
}

#' Dealings with related parties abroad
#'
#' What Australian companies, trusts and partnerships pay to and receive from
#' related parties abroad, from their International Dealings Schedules. Banks
#' are not included.
#'
#' The ATO revises earlier years with each release, so the same year can differ
#' between releases.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. The first with a release is 2019-20. Give several
#'   for a panel, each from its own release.
#' @param table `"types"` (the default) for amounts by type of dealing, or
#'   `"countries"` for spending and revenue by country. The numbers 1 and 2 also
#'   work.
#' @param history `TRUE` for every year in the release, not just `year`: from
#'   2015-16 by type and 2016-17 by country.
#' @return A data frame. By type: one row per item, see [ato_individuals()] for
#'   the columns. By country: `year`, `country`, and the number and Australian
#'   dollars of `expenditure` and `revenue`. A number under 5 is `NA`, because
#'   the ATO keeps it back.
#' @source Australian Taxation Office, International related party dealings, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @references
#' Organisation for Economic Co-operation and Development (2015).
#'   \emph{Transfer Pricing Documentation and Country-by-Country
#'   Reporting, Action 13: 2015 Final Report}. OECD/G20 Base
#'   Erosion and Profit Shifting Project, Paris.
#'   \doi{10.1787/9789264241480-en}
#'
#' Commonwealth of Australia. \emph{Income Tax Assessment Act 1997},
#'   Subdivision 815-B (transfer pricing); \emph{Tax Laws Amendment
#'   (Combating Multinational Tax Avoidance) Act 2015} (the multinational
#'   anti-avoidance law); \emph{Treasury Laws Amendment (Combating
#'   Multinational Tax Avoidance) Act 2017} (the diverted profits tax).
#' @family companies
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   x <- ato_irpd("2023-24", "countries")
#'   head(x[order(-x$expenditure), ])
#' })
#' options(op)
#' }
ato_irpd <- function(year = "latest", table = c("types", "countries"), history = FALSE) {
  if (is.numeric(table) && length(table) == 1L) {
    if (!table %in% 1:2) {
      cli::cli_abort(c("{.arg table} must be {.val types} or {.val countries}, or 1 or 2.",
                       "i" = "The third file of a release has the numbers behind the charts on the ATO's website. {.fn ato_download} can read it."),
                     call = NULL)
    }
    table <- c("types", "countries")[table]
  }
  table <- match.arg(table)
  check_flag(history, "history")
  year <- ato_year(year)
  if (history && length(year) > 1L) {
    cli::cli_abort("With {.code history = TRUE}, give one {.arg year}: the release to read.", call = NULL)
  }
  what <- if (table == "types") "international related party dealings by type" else "international related party dealings by country"
  one <- function(y) {
    release <- irpd_release(y)
    y <- release$year
    file <- dataset_file(release$id, if (table == "types") "^(table[_ ]?1|1\\.)" else "^(table[_ ]?2|2\\.)", what,
                         title = paste0(capital(what), ", ", y))
    file$year <- y
    if (table == "types") {
      df <- read_by_year(file)
    } else {
      df <- read_wide(file)
      names(df)[grepl("^country", names(df))] <- "country"
      df$country <- sub("(?<=[a-z)])[0-9]$", "", df$country, perl = TRUE)
      # The release for 2019-20 covers that year only.
      if (!"year" %in% names(df)) df <- cbind(year = rep(y, nrow(df)), df)
      need_columns(df, c("country", "expenditure", "revenue"), what)
    }
    if (!history) df <- only_year(df, y, what)
    new_ato_tbl(df, file, paste0(capital(what), ", ", if (history) "every year in the release for ", y))
  }
  over_years(year, one, what)
}

# The first release has no year in its name.
irpd_release <- function(year) {
  id <- function(y) if (y == "2019-20") "international-related-party-dealings" else paste0("international-related-party-dealings-", y)
  if (!identical(year, "latest")) {
    tryCatch(ato_dataset(id(year)), ato_not_found = function(e) {
      cli::cli_abort(c("There is no release of related party dealings for {year}.", "i" = "The first is for 2019-20. For earlier years by type, use the latest release with {.code history = TRUE}."),
                     class = "ato_not_found", call = NULL)
    })
    return(list(year = year, id = id(year)))
  }
  newest <- as.integer(format(Sys.Date(), "%Y")) - 1L
  for (start in seq(newest, 2019L)) {
    y <- sprintf("%d-%02d", start, (start + 1L) %% 100L)
    set <- tryCatch(ato_dataset(id(y)), ato_not_found = function(e) NULL)
    if (!is.null(set)) return(list(year = y, id = id(y)))
  }
  stop_download("Found no release of related party dealings on data.gov.au.", "missing")
}

#' Small business benchmarks
#'
#' For about a hundred kinds of small business, the range that costs usually
#' fall in as a share of turnover. The ATO uses them to pick out returns that
#' look unusual.
#'
#' @param year Income year, such as `"2022-23"`, or `"latest"`. A number is
#'   the year it starts in. The first is 2015-16. Give several for a panel.
#' @return A data frame with one row per business type, ratio and size:
#'   `year`, `business_type`, `ratio` (`"Total expenses"`, `"Cost of sales"`
#'   and, in older years, `"Labour"`, `"GST-free sales"` and `"Non-capital
#'   purchases"`), `turnover` (`"low"`, `"medium"` or `"high"`),
#'   `turnover_range` (what that means for this business), and `minimum` and
#'   `maximum`, the ends of the range as a share of turnover: 0.54 is 54 per
#'   cent. 2015-16 also has the `average`. Where the ATO gives no range there
#'   is no row.
#' @source Australian Taxation Office, Small business benchmarks, on
#'   [data.gov.au](https://data.gov.au/data/dataset/small-business-benchmarks).
#' @family companies
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   b <- ato_sme_benchmarks("2022-23")
#'   b[grepl("coffee", b$business_type, ignore.case = TRUE), ]
#' })
#' options(op)
#' }
ato_sme_benchmarks <- function(year = "latest") {
  id <- "small-business-benchmarks"
  years <- dataset_years(id)
  year <- ato_year(year)
  if (identical(year, "latest")) year <- max(years)
  lost <- setdiff(year, years)
  if (length(lost) > 0L) {
    cli::cli_abort(c("There are no small business benchmarks for {lost}.", "i" = "There are for {years}."), class = "ato_no_table", call = NULL)
  }
  over_years(year, function(y) {
    file <- dataset_file(id, y, paste("the benchmarks for", y), title = paste("Small business benchmarks,", y))
    file$year <- y
    new_ato_tbl(cbind(year = y, read_benchmarks(file)), file, file$title)
  }, "small business benchmarks")
}

# One to four rows of headings, depending on the year, over the same columns:
# ratio, size of business, and lowest or highest. So each column is described
# by all the headings above it.
read_benchmarks <- function(file) {
  sheet <- data_sheets(file$path)[1L]
  x <- sheet_text(file$path, sheet)
  x <- x[vapply(x, function(col) any(!is.na(col)), NA)]
  top <- which(vapply(seq_len(nrow(x)), function(i) sum(!is.na(suppressWarnings(as.numeric(unlist(x[i, -1L]))))) >= 2L, NA))[1L]
  if (is.na(top) || top == 1L) stop_layout(file, sheet, "no headings above the figures")
  head <- as.matrix(x[seq_len(top - 1L), ])
  fill <- function(row) {
    have <- which(!is.na(row))
    if (length(have) == 0L) return(row)
    row[c(NA, have)[findInterval(seq_along(row), have) + 1L]]
  }
  # A heading spans the empty cells to its right, but not in the lowest row.
  if (nrow(head) > 1L) for (i in seq_len(nrow(head) - 1L)) head[i, ] <- fill(head[i, ])
  words <- tolower(squish(apply(head, 2L, function(h) paste(h[!is.na(h)], collapse = " "))))
  ratios <- c("Total expenses" = "total expenses", "Cost of sales" = "cost of sales", "Labour" = "labour",
              "GST-free sales" = "gst.free sales", "Non-capital purchases" = "non.capital purchases")
  ratio <- rep(NA_character_, length(words))
  for (r in names(ratios)) ratio[grepl(ratios[[r]], words)] <- r
  # "Low tunover" is the ATO's spelling in one year.
  size <- vapply(words, function(w) {
    m <- regmatches(w, gregexpr("\\b(low|medium|high)\\b", w))[[1L]]
    if (length(m) > 0L) m[length(m)] else NA_character_
  }, "", USE.NAMES = FALSE)
  what <- ifelse(grepl("average", words), "average", ifelse(grepl("\\bmin", words), "minimum",
                 ifelse(grepl("\\bmax", words), "maximum", NA_character_)))
  range <- which(is.na(ratio) & !is.na(size) & seq_along(words) > 1L)
  figures <- which(!is.na(ratio) & !is.na(size) & !is.na(what))
  if (length(figures) == 0L || length(range) != 3L || length(figures) + length(range) + 1L != ncol(x) ||
        anyDuplicated(paste(ratio, size, what)[figures]) > 0L) {
    stop_layout(file, sheet, "its headings are not the ones expected")
  }
  body <- x[seq_len(nrow(x)) >= top & !is.na(x[[1L]]), ]
  parts <- lapply(unique(ratio[figures]), function(r) {
    lapply(c("low", "medium", "high"), function(s) {
      column <- function(w) {
        j <- which(ratio %in% r & size %in% s & what %in% w)
        if (length(j) == 0L) return(rep(NA_real_, nrow(body)))
        v <- body[[j]]
        v[grepl("^-+$", v)] <- NA
        v <- as_number(v)
        if (length(attr(v, "bad")) > 0L) stop_layout(file, sheet, paste("text among the figures:", attr(v, "bad")[1L]))
        as.numeric(v)
      }
      data.frame(row = seq_len(nrow(body)), business_type = body[[1L]], ratio = r, turnover = s,
                 turnover_range = body[[range[size[range] == s]]], minimum = column("minimum"), maximum = column("maximum"),
                 average = column("average"))
    })
  })
  out <- do.call(rbind, unlist(parts, recursive = FALSE))
  out <- out[!is.na(out$minimum) | !is.na(out$maximum) | !is.na(out$average), ]
  out <- out[order(out$row), names(out) != "row"]
  if (all(is.na(out$average))) out$average <- NULL
  out
}

#' Tax gaps
#'
#' The ATO's estimates of the difference between the tax it would collect if
#' everybody complied fully and the tax it does collect, by tax and kind of
#' taxpayer.
#'
#' The ATO's file holds every estimate it has published since 2011, so the same
#' tax and year is there many times, once for each time it was estimated. By
#' default this returns the newest set of estimates, and only the ATO's
#' headline populations. Its subsets are parts of those, so do not add them
#' up together.
#'
#' @param published The year in which the ATO published the estimates, such as
#'   2024, or several. `"latest"` (the default) is the newest in the file.
#'   `"all"` gives every set.
#' @param subsets `TRUE` to include estimates for parts of a population. The
#'   column `data_type` tells them apart.
#' @param sheet No longer used. The file has one table, and never had a sheet
#'   for each kind of taxpayer.
#' @return A data frame with one row per estimate: `population`,
#'   `program_type`, `tax`, `data_type` (`"Main"` or `"Subset"`),
#'   `publish_year`, `reliability` (the ATO's own rating), `year` (the
#'   financial year the estimate is for), `taxpayers` (how many), then amounts
#'   in millions of Australian dollars, in names that end in `_million`, and
#'   shares of the tax that should be paid, in names that end in `_share`: 0.05
#'   is 5 per cent. The gross gap is before the ATO's compliance work and the
#'   net gap is after it.
#' @source Australian Taxation Office, Australian tax gaps, on
#'   [data.gov.au](https://data.gov.au/data/dataset/australian-tax-gaps).
#' @references
#' Australian Taxation Office (annual). \emph{Australian tax gaps:
#'   overview}.
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   gaps <- ato_tax_gaps()
#'   newest <- gaps[ave(gaps$year, gaps$population, FUN = max) == gaps$year, ]
#'   newest[, c("population", "year", "net_gap_million", "net_gap_share")]
#' })
#' options(op)
#' }
ato_tax_gaps <- function(published = "latest", subsets = FALSE, sheet = NULL) {
  if (!is.null(sheet)) {
    cli::cli_abort(c("{.arg sheet} is no longer used.", "i" = "The ATO's file has one table for all kinds of taxpayer. Filter on the column {.field population}."),
                   call = NULL)
  }
  check_flag(subsets, "subsets")
  file <- dataset_file("australian-tax-gaps", "tax-gaps.*\\.xlsx?$", "the estimates", title = "Australian tax gaps")
  sheet <- pick_sheet(file$path, "estimate")
  if (is.na(sheet)) stop_layout(file, "Tax Gap Estimates", "no such sheet")
  x <- sheet_text(file$path, sheet)
  top <- header_row(x)
  head <- squish(unlist(x[top, ], use.names = FALSE))
  body <- x[seq_len(nrow(x)) > top, ]
  body <- body[!is.na(body[[1L]]), ]
  ids <- c(population = "Program Population", program_type = "Program Type", tax = "Tax Type", data_type = "Data type",
           publish_year = "Publish Year", reliability = "Reliability", year = "Financial Year", taxpayers = "Population")
  at <- match(tolower(ids), tolower(head))
  if (anyNA(at)) stop_layout(file, sheet, paste("no column", ids[is.na(at)][1L]))
  out <- body[at]
  names(out) <- names(ids)
  number <- function(v, name) {
    v <- as_number(v)
    if (length(attr(v, "bad")) > 0L) stop_layout(file, sheet, paste0("text in the column ", name, ": ", attr(v, "bad")[1L]))
    as.numeric(v)
  }
  out$publish_year <- as.integer(number(out$publish_year, "Publish Year"))
  out$year <- income_year(out$year)
  out$taxpayers <- number(out$taxpayers, "Population")
  out$reliability <- sub("([a-z])\\(", "\\1 (", out$reliability)
  # The one name the ATO writes in two ways.
  out$population <- sub("^Product Stewardship for Oil$", "Product stewardship for oil", out$population)
  for (j in setdiff(which(!is.na(head)), at)) {
    share <- grepl("%$", head[j])
    name <- snake_case(sub(" *(%|\\(\\$m\\))$", "", head[j]))
    out[[paste0(name, if (share) "_share" else if (grepl("\\(\\$m\\)$", head[j])) "_million")]] <- number(body[[j]], head[j])
  }
  if (!subsets) out <- out[tolower(out$data_type) == "main", ]
  sets <- sort(unique(out$publish_year))
  if (identical(published, "latest")) published <- max(sets)
  if (!identical(published, "all")) {
    wanted <- suppressWarnings(as.integer(published))
    if (length(wanted) == 0L || anyNA(wanted) || !all(wanted %in% sets)) {
      cli::cli_abort(c("{.arg published} must be among {sets}, or {.val latest} or {.val all}.",
                       "i" = "It is the year in which the ATO published the estimates, not the year they are for."), call = NULL)
    }
    out <- out[out$publish_year %in% wanted, ]
  }
  new_ato_tbl(as.data.frame(out), file, paste0("Australian tax gaps, published ", paste(unique(range(out$publish_year)), collapse = " to ")))
}

#' Study loans
#'
#' Debts and repayments of the three loan schemes that the ATO collects: the
#' Higher Education Loan Program (HELP), Australian Apprenticeship Support
#' Loans, and VET Student Loans.
#'
#' The tables:
#' \describe{
#'   \item{`"totals"`}{Total debt incurred, indexation, repayments and
#'     write-offs. Most columns are running totals since the scheme began:
#'     see the ATO's notes in the file.}
#'   \item{`"people"`}{People by whether and how they have repaid.}
#'   \item{`"time"`}{Average time to repay.}
#'   \item{`"overseas"`}{People living abroad.}
#'   \item{`"debt_range"`}{Debtors and debt, by size of debt.}
#'   \item{`"state"`}{Debtors and debt, by state.}
#'   \item{`"income"`}{Debtors, by income for repayments and state.}
#'   \item{`"age"`}{Debtors and debt, by age and sex.}
#' }
#'
#' @param scheme `"help"` (the default), `"aasl"` or `"vsl"`.
#' @param table Which table: see above.
#' @return A data frame with a column `year`, for every year in the file.
#'   Counts end in `_no` and amounts are Australian dollars of the year.
#'   `"debt_range"`, `"state"` and `"age"` have one row per group and year, with
#'   `debtors_no` and `debt`, and include the ATO's rows of totals: `"Total"`,
#'   and for HELP by size of debt also `"$100,000.01 and above"`, which adds up
#'   the ranges above that. Leave those out before adding up.
#' @source Australian Taxation Office, Higher Education Loan Program and other
#'   study loans, on
#'   [data.gov.au](https://data.gov.au/data/dataset/higher-education-loan-program-help).
#' @references
#' Commonwealth of Australia. \emph{Higher Education Support Act
#'   2003}; \emph{VET Student Loans Act 2016}.
#' @family individuals
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(head(ato_help("help", "state")))
#' options(op)
#' }
ato_help <- function(scheme = c("help", "aasl", "vsl"),
                     table = c("totals", "people", "time", "overseas", "debt_range", "state", "income", "age")) {
  scheme <- match.arg(scheme)
  table <- match.arg(table)
  number <- match(table, c("totals", "people", "time", "overseas", "debt_range", "state", "income", "age"))
  name <- c(help = "Higher Education Loan Program", aasl = "Australian Apprenticeship Support Loans", vsl = "VET Student Loans")[[scheme]]
  file <- dataset_file("higher-education-loan-program-help", paste0("^", scheme, "[-_ ]"), paste("statistics on", name), title = paste0(name, ", statistics"))
  sheet <- pick_sheet(file$path, paste0("^table ", number, "$"))
  if (is.na(sheet)) stop_layout(file, paste("Table", number), "no such sheet")
  read_loans(file, sheet, table, name)
}

read_loans <- function(file, sheet, table, name) {
  x <- sheet_text(file$path, sheet)
  first <- c(debt_range = "^range of", state = "^state", income = "^financial year$", age = "^age range$")
  top <- which(grepl(if (table %in% names(first)) first[[table]] else "^year$", x[[1L]], ignore.case = TRUE))[1L]
  if (is.na(top)) stop_layout(file, sheet, "no row of column headings")
  head <- squish(unlist(x[top, ], use.names = FALSE))
  body <- x[seq_len(nrow(x)) > top & !is.na(x[[1L]]), ]
  number <- function(v) {
    v <- as_number(v)
    if (length(attr(v, "bad")) > 0L) stop_layout(file, sheet, paste("text among the figures:", attr(v, "bad")[1L]))
    as.numeric(v)
  }
  years <- function(v) income_year(gsub(" ", "", v, fixed = TRUE))

  if (table %in% c("totals", "people", "time", "overseas")) {
    keep <- which(!is.na(head))
    clean <- function(h) {
      count <- grepl("(no.)", h, fixed = TRUE) || grepl("^(total )?number of", h, ignore.case = TRUE)
      h <- gsub(" *\\((no\\.|\\$)\\)", "", h)
      h <- sub("writen", "written", h, fixed = TRUE)
      h <- sub("n't", " not", h, fixed = TRUE)
      paste0(snake_case(h), if (count) "_no")
    }
    df <- data.frame(year = years(body[[1L]]))
    for (j in keep[-1L]) df[[clean(head[j])]] <- number(body[[j]])
    df <- df[!is.na(df$year), ]
  } else if (table == "income") {
    body <- body[!is.na(years(body[[1L]])), ]
    at <- which(!is.na(head))[-(1:2)]
    df <- data.frame(year = rep(years(body[[1L]]), times = length(at)), income_range = rep(body[[2L]], times = length(at)),
                     state = rep(head[at], each = nrow(body)), debtors_no = number(unlist(body[at], use.names = FALSE)))
  } else {
    # Two rows of headings: a year over two columns, then what they hold.
    group <- if (table == "age") 2L else 1L
    under <- unlist(x[top + 1L, ], use.names = FALSE)
    body <- body[body[[1L]] != "" & rowSums(!is.na(as.matrix(body[-seq_len(group)]))) > 0L, ]
    at <- which(!is.na(years(head)))
    parts <- lapply(at, function(j) {
      if (!grepl("^debtors", under[j], ignore.case = TRUE) || !grepl("^outstanding debt", under[j + 1L], ignore.case = TRUE)) {
        stop_layout(file, sheet, paste0("unexpected columns for ", head[j]))
      }
      debt <- number(body[[j + 1L]])
      if (grepl("$m", under[j + 1L], fixed = TRUE)) {
        debt <- debt * 1e6
      } else if (table == "debt_range") {
        # The first years give only the total, and in millions, whatever the
        # heading says.
        total <- tolower(body[[1L]]) == "total" & !is.na(debt) & debt < 1e6
        debt[total] <- debt[total] * 1e6
      }
      out <- data.frame(year = years(head[j]), a = body[[1L]])
      if (group == 2L) out$sex <- body[[2L]]
      cbind(out, debtors_no = number(body[[j]]), debt = debt)
    })
    df <- do.call(rbind, parts)
    names(df)[2L] <- switch(table, debt_range = "debt_range", state = "state", age = "age_range")
  }
  new_ato_tbl(df, file, paste0(name, ": ", c(
    totals = "debt, indexation and repayments", people = "people by repayment", time = "average time to repay",
    overseas = "people living abroad", debt_range = "debtors and debt by size of debt", state = "debtors and debt by state",
    income = "debtors by income and state", age = "debtors and debt by age and sex")[[table]]))
}
