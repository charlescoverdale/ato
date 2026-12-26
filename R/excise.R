# Excise: the "Excise data" dataset and the excise tables of Taxation
# Statistics.

EXCISE_DATASET <- "excise-data"

#' Excise duty rates and weekly clearances of alcohol
#'
#' Four tables from the ATO's "Excise data", which it updates through the
#' year:
#' \describe{
#'   \item{`"excise_rates"`}{Every excise duty rate since August 2000, for
#'     fuel, alcohol, tobacco and oil.}
#'   \item{`"ftc_rates"`}{Fuel tax credit rates since July 2016.}
#'   \item{`"beer"`}{Beer cleared for home consumption each week, by strength
#'     and size of container, from 2003-04.}
#'   \item{`"spirits"`}{Spirits and pre-mixed drinks cleared each week, from
#'     2015-16.}
#' }
#'
#' Weekly clearances count returns in the week the ATO processed them, so a
#' week can be zero or very large, above all around Christmas and in weeks 7
#' and 8 of 2023-24, when the ATO changed its system. Yearly totals are
#' steadier. They differ a little from the excise tables in Taxation
#' Statistics, which go by the period a return is for.
#'
#' For duty collected by product see `ato_download("taxation-statistics-2023-24",
#' "excise01")`. The same workbooks have older rates, back to 1965 for some
#' goods, in sheets with other layouts, which [ato_download()] can also read.
#'
#' @param table Which table: `"excise_rates"` (the default), `"ftc_rates"`,
#'   `"beer"` or `"spirits"`.
#'
#' @return A data frame. The columns depend on the table.
#'
#'   `"excise_rates"`: one row per good and date of a new rate, with
#'   `tariff_item`, `product`, `description`, `unit` (`"L"` litres, `"L/A"`
#'   litres of alcohol, `"KG"`, `"KL"`, `"Sticks"`), `from` (the first day of
#'   the rate), `rate` (Australian dollars per unit) and `note`, the ATO's
#'   word where there is no number. Goods that are free of duty have a rate
#'   of 0. The numbering of tariff items changed on 1 July 2006.
#'
#'   `"ftc_rates"`: one row per use, fuel and period, with `use`, `fuel`,
#'   `from`, `to` (`NA` for the current rate), `rate` and `unit` (cents per
#'   litre or per kilogram).
#'
#'   `"beer"` and `"spirits"`: one row per week and tariff item, with `year`,
#'   `week` (1 is the first week of July), `tariff_item`, `product` and
#'   `litres_of_alcohol`, which is the pure alcohol in the drinks and not
#'   their volume.
#' @source Australian Taxation Office, Excise data, on
#'   [data.gov.au](https://data.gov.au/data/dataset/excise-data).
#' @references
#' Commonwealth of Australia. \emph{Excise Act 1901};
#'   \emph{Excise Tariff Act 1921}; \emph{Fuel Tax Act 2006}.
#' @family excise
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   rates <- ato_excise("excise_rates")
#'   # The duty on petrol
#'   head(rates[rates$tariff_item == "10.05", c("from", "rate")])
#' })
#' options(op)
#' }
ato_excise <- function(table = c("excise_rates", "ftc_rates", "beer", "spirits")) {
  table <- match.arg(table)
  pattern <- switch(table, excise_rates = "excise-rates", ftc_rates = "ftc-rates",
                    beer = "beer-clearance", spirits = "spirits")
  what <- switch(table, excise_rates = "excise duty rates", ftc_rates = "fuel tax credit rates",
                 beer = "weekly beer clearances", spirits = "weekly clearances of spirits and other drinks")
  file <- dataset_file(EXCISE_DATASET, pattern, what, title = paste("Excise data,", what))
  df <- switch(table,
    excise_rates = read_excise_rates(file),
    ftc_rates = read_ftc_rates(file),
    read_clearances(file, table)
  )
  new_ato_tbl(df, file, capital(what))
}

excel_date <- function(x) {
  n <- suppressWarnings(as.numeric(x))
  # Some empty cells hold a 0 or 1. Nothing here is older than 1965.
  n[!is.na(n) & n < 10000] <- NA
  as.Date(n, origin = "1899-12-30")
}

# Tariff items down the side and dates of change across the top.
read_excise_rates <- function(file) {
  one <- function(pattern) {
    sheet <- pick_sheet(file$path, pattern)
    if (is.na(sheet)) stop_layout(file, pattern, "no such sheet")
    x <- sheet_text(file$path, sheet)
    top <- which(x[[1L]] == "Tariff Item")[1L]
    if (is.na(top)) stop_layout(file, sheet, "no row that starts with 'Tariff Item'")
    head <- unlist(x[top, ], use.names = FALSE)
    from <- excel_date(head)
    at <- which(!is.na(from))
    body <- x[-seq_len(top), ]
    body <- body[!is.na(body[[1L]]) & rowSums(!is.na(as.matrix(body[at]))) > 0L, ]
    text <- unlist(body[at], use.names = FALSE)
    out <- data.frame(
      tariff_item = rep(body[[1L]], times = length(at)), product = rep(body[[2L]], times = length(at)),
      description = rep(body[[4L]], times = length(at)), unit = rep(body[[3L]], times = length(at)),
      from = rep(from[at], each = nrow(body)), rate = suppressWarnings(as.numeric(text))
    )
    out$note <- ifelse(is.na(out$rate), text, NA_character_)
    out$rate[tolower(out$note) %in% "free"] <- 0
    out
  }
  now <- one("^excise rates")
  # Item 10.05 is stored as 1005, or as the number 10.05.
  now$tariff_item <- tariff_code(now$tariff_item)
  out <- rbind(now, one("^historical excise rates"))
  out <- out[!tolower(out$note) %in% "n/a", ]
  out[order(-as.numeric(out$from), seq_len(nrow(out))), ]
}

# "1005" and "1019A" are items 10.05 and 10.19A of the tariff.
tariff_code <- function(x) sub("^([0-9]{1,2})([0-9]{2}[A-Z]?)$", "\\1.\\2", x)

# Two blocks, one for heavy vehicles on public roads and one for everything
# else, each with fuels across the top and periods down the side.
read_ftc_rates <- function(file) {
  sheet <- pick_sheet(file$path, "2016 onwards")
  if (is.na(sheet)) stop_layout(file, "July 2016 onwards", "no such sheet")
  x <- sheet_text(file$path, sheet)
  tops <- which(grepl("^Rates for fuel acquired", x[[1L]]))
  if (length(tops) == 0L) stop_layout(file, sheet, "no row that starts with 'Rates for fuel acquired'")
  blocks <- lapply(tops, function(top) {
    fuel <- unlist(x[top - 1L, ], use.names = FALSE)
    unit <- unlist(x[top, ], use.names = FALSE)
    at <- which(!is.na(fuel) & seq_along(fuel) > 1L)
    body <- x[seq_len(nrow(x)) > top, ]
    last <- which(is.na(body[[1L]]) | rowSums(!is.na(as.matrix(body[at]))) == 0L)[1L]
    if (!is.na(last)) body <- body[seq_len(last - 1L), ]
    when <- lapply(body[[1L]], parse_period)
    data.frame(
      use = x[[1L]][top - 2L], fuel = rep(fuel[at], each = nrow(body)),
      from = rep(do.call(c, lapply(when, `[[`, "from")), times = length(at)),
      to = rep(do.call(c, lapply(when, `[[`, "to")), times = length(at)),
      rate = as.numeric(as_number(unlist(body[at], use.names = FALSE))), unit = rep(unit[at], each = nrow(body))
    )
  })
  out <- do.call(rbind, blocks)
  if (anyNA(out$from)) stop_layout(file, sheet, "a period without a starting date")
  out
}

# "1 July 2026 to 2 August 2026", "1 July to 4 August 2019" and "From 3
# August 2026". Months are looked up here, since strptime() reads their names
# in the language of the computer.
parse_period <- function(x) {
  m <- gregexpr("([0-9]{1,2}) ([A-Z][a-z]+)( [0-9]{4})?", x)
  parts <- strsplit(regmatches(x, m)[[1L]], " ", fixed = TRUE)
  day <- function(p, year) {
    month <- match(substr(p[2L], 1L, 3L), month.abb)
    if (is.na(month) || is.na(year)) return(as.Date(NA))
    as.Date(sprintf("%s-%02d-%02d", year, month, as.integer(p[1L])))
  }
  year <- function(p) if (length(p) == 3L) p[3L] else NA_character_
  if (length(parts) == 0L) return(list(from = as.Date(NA), to = as.Date(NA)))
  first <- parts[[1L]]
  last <- if (length(parts) > 1L) parts[[2L]] else NULL
  start_year <- year(first)
  if (is.na(start_year) && !is.null(last)) start_year <- year(last)
  list(from = day(first, start_year), to = if (is.null(last)) as.Date(NA) else day(last, year(last)))
}

BEER_ITEMS <- c(
  "1.01" = "Beer, low strength, packaged", "1.02" = "Beer, low strength, keg",
  "1.05" = "Beer, mid strength, packaged", "1.06" = "Beer, mid strength, keg",
  "1.10" = "Beer, full strength, packaged", "1.11" = "Beer, full strength, keg",
  "1.15 and 1.16" = "Beer brewed for non-commercial purposes", "total" = "Total"
)
SPIRIT_ITEMS <- c(
  "2.00" = "Other excisable beverages, up to 10% alcohol", "3.01" = "Brandy",
  "3.02" = "Other spirits and beverages, over 10% alcohol", "3.05" = "Spirits for fortifying wine, concessional",
  "3.06" = "Spirits for industrial use, concessional (section 77FE)",
  "3.07" = "Spirits for industrial use, concessional (section 77FF)",
  "3.08" = "Spirits, denatured, not for fuel, concessional", "3.10" = "Spirits, not elsewhere included",
  "total" = "Total"
)

# A sheet for each year, with weeks down the side.
read_clearances <- function(file, table) {
  items <- if (table == "beer") BEER_ITEMS else SPIRIT_ITEMS
  # Some names end in a space.
  sheets <- grep("^[0-9]{4}[-\u2013][0-9]{2} *$", readxl::excel_sheets(file$path), value = TRUE)
  if (length(sheets) == 0L) stop_layout(file, "2023-24", "no sheet for a single year")
  parts <- lapply(sheets, function(sheet) {
    x <- sheet_text(file$path, sheet)
    top <- which(grepl("week number", x[[1L]], ignore.case = TRUE))[1L]
    if (is.na(top)) stop_layout(file, sheet, "no row that starts with 'Week number'")
    head <- unlist(x[top, ], use.names = FALSE)
    at <- which(!is.na(head) & seq_along(head) > 1L)
    code <- clearance_item(head[at], table)
    if (anyNA(code) || anyDuplicated(code) > 0L) {
      stop_layout(file, sheet, paste0("an unknown column, ", head[at][is.na(code) | duplicated(code)][1L]))
    }
    body <- x[grepl("^[0-9]{1,2}$", x[[1L]]) & seq_len(nrow(x)) > top, ]
    data.frame(year = income_year(trimws(sheet)), week = rep(as.integer(body[[1L]]), times = length(at)),
               tariff_item = rep(code, each = nrow(body)), product = rep(unname(items[code]), each = nrow(body)),
               litres_of_alcohol = as.numeric(as_number(unlist(body[at], use.names = FALSE))))
  })
  out <- do.call(rbind, parts)
  # Weeks still to come are blank or zero. A zero before the last week with
  # any is a week in which the ATO processed no returns.
  newest <- out$year == max(out$year)
  some <- newest & !is.na(out$litres_of_alcohol) & out$litres_of_alcohol != 0
  out <- out[!is.na(out$litres_of_alcohol) & !(newest & out$week > max(out$week[some], 0L)), ]
  # The ATO's totals are the sums of the items.
  out <- out[out$tariff_item != "total", ]
  out[order(out$year, out$week), ]
}

# The tariff item of a column: "Tariff 3.1 Spirits, Brandy" is 3.01, and
# "Tariff 3.10" is 3.10. Older sheets describe the beer without the number.
clearance_item <- function(x, table) {
  low <- tolower(x)
  out <- rep(NA_character_, length(x))
  number <- regmatches(low, regexec("tariff ?([0-9]+)(\\.([0-9]+))?", low))
  has <- lengths(number) > 0L
  out[has] <- vapply(number[has], function(m) {
    second <- if (nzchar(m[4L])) m[4L] else "00"
    paste0(m[2L], ".", if (nchar(second) == 1L) paste0("0", second) else second)
  }, "")
  out[grepl("1\\.15 ?& ?1\\.16|non-commercial", low)] <- "1.15 and 1.16"
  out[grepl("^total", low)] <- "total"
  if (table == "beer") {
    small <- grepl("not exceeding 48", low)
    big <- grepl("greater than 48", low)
    for (strength in c("low", "mid", "full")) {
      item <- list(low = c("1.01", "1.02"), mid = c("1.05", "1.06"), full = c("1.10", "1.11"))[[strength]]
      hit <- is.na(out) & grepl(paste(strength, "strength"), low)
      out[hit & small] <- item[1L]
      out[hit & big] <- item[2L]
    }
  }
  known <- names(if (table == "beer") BEER_ITEMS else SPIRIT_ITEMS)
  ifelse(out %in% known, out, NA_character_)
}

#' Fuel tax credits
#'
#' Businesses can claim back excise on fuel they use off public roads, or in
#' heavy vehicles. `ato_fuel_tax_credits()` gives the credits paid by industry
#' each year. For the rates per litre use `by = "rates"`.
#'
#' @param year Income year, such as `"2023-24"`, or `"latest"`. A number is
#'   the year it starts in. Give several for a panel. Not used for
#'   `by = "rates"`.
#' @param by `"industry"` (the default) for credits paid, or `"rates"` for the
#'   credit per litre, which is `ato_excise("ftc_rates")`.
#' @param history `TRUE` for every year in the release named `year`.
#' @return For `by = "industry"`, one row per industry and year: `year`,
#'   `broad_industry` and `fine_industry` (ANZSIC divisions and groups), then
#'   the ATO's columns, with counts in names that end in `_no` and amounts in
#'   Australian dollars of the year. For `by = "rates"` see [ato_excise()].
#' @source Australian Taxation Office, Taxation Statistics and Excise data, on
#'   [data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
#' @references
#' Commonwealth of Australia. \emph{Fuel Tax Act 2006}.
#'
#' Campbell, R., Littleton, E. and Armistead, A. (2021). \emph{Fossil
#'   fuel subsidies in Australia}. The Australia Institute. Counts fuel tax
#'   credits as a subsidy, which is disputed.
#'   \url{https://australiainstitute.org.au/wp-content/uploads/2021/04/P1021-Fossil-fuel-subsidies-2020-21-Web.pdf}
#' @family excise
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try(head(ato_fuel_tax_credits("2023-24")))
#' options(op)
#' }
ato_fuel_tax_credits <- function(year = "latest", by = c("industry", "rates"), history = FALSE) {
  if (identical(by, "fuel") || identical(by, "period")) by <- "rates"
  by <- match.arg(by)
  if (by == "rates") return(ato_excise("ftc_rates"))
  taxstats_with_years(year, "fuel_tax_credits", "fuel tax credits by industry", history = history, ahead = TRUE)
}

# A table with a column of years. Only the year asked for, unless `history`.
taxstats_with_years <- function(year, table, what, sheet = NULL, history = FALSE, ahead = FALSE) {
  taxstats_many(year, table, what, history, ahead, function(file) {
    df <- read_wide(file, sheet)
    if (is.null(df) || "year" %in% names(df)) return(df)
    # Older releases cover one year and only say so in the title, or have the
    # years across the top.
    if (has_years_across(file$path, pick_sheet(file$path, sheet))) {
      cli::cli_abort("The ATO's {file$year} table of {what} is laid out differently: it has the years across the top.",
                     class = "ato_no_table", call = NULL)
    }
    cbind(year = rep(title_year(file$path, sheet) %|NA|% file$year, nrow(df)), df)
  })
}
