# Tax expenditures: the Treasury's yearly statement.

# The page of each statement. A new one comes out every December.
TEIS_PAGES <- c(
  "2023-24" = "p2024-489823", "2024-25" = "p2025-607085", "2025-26" = "p2025-721342", "2026-27" = "p2026-831375"
)

#' Tax expenditures: revenue forgone through concessions
#'
#' The Treasury's estimate of what each tax concession costs, from its yearly
#' Tax Expenditures and Insights Statement: about 300 concessions, each for
#' eight years, the later ones projected.
#'
#' The estimates compare the tax paid with what would be paid under a benchmark
#' that the Treasury chooses, if nobody changed what they do. So they are not
#' what the budget would gain from ending a concession. The Treasury warns
#' against adding them up without care, because concessions overlap, and
#' against comparing one year's statement with another's, because the methods
#' change. A negative figure is a rule that raises more tax than the benchmark.
#'
#' Nearly half have no figure. `status` says why, and the statement itself
#' gives an order of magnitude for those.
#'
#' @param year The year in the title of the statement, such as `"2026-27"`, or
#'   `"latest"` for the newest that this version of the package knows:
#'   2026-27, published in December 2026. The first with a data file is
#'   2023-24. Give several to compare statements.
#' @return A data frame with one row per concession and year: `code` (which can
#'   change from one statement to the next), `title`, `year` (the financial
#'   year of the estimate), `revenue_forgone_million` (Australian dollars),
#'   `status` and `statement`. `status` is `"estimate"`, `"nil"` (the figure is
#'   0), `"rounds to zero"` (also 0), `"unquantifiable"` or
#'   `"not for publication"` (both `NA`).
#' @source The Treasury, \emph{Tax Expenditures and Insights Statement}, data
#'   file, under CC BY 4.0.
#' @references
#' The Treasury (2026). \emph{2026-27 Tax Expenditures and Insights
#'   Statement}. Commonwealth of Australia.
#'   \url{https://treasury.gov.au/publication/p2026-831375}
#' @family single taxes
#' @export
#' @examples
#' \donttest{
#' op <- options(ato.cache_dir = tempdir())
#' try({
#'   te <- ato_tax_expenditures("2026-27")
#'   now <- te[te$year == "2026-27", ]
#'   head(now[order(-now$revenue_forgone_million), c("title", "revenue_forgone_million")])
#' })
#' options(op)
#' }
ato_tax_expenditures <- function(year = "latest") {
  year <- ato_year(year)
  if (identical(year, "latest")) year <- max(names(TEIS_PAGES))
  lost <- setdiff(year, names(TEIS_PAGES))
  if (length(lost) > 0L) {
    cli::cli_abort(c("This version of the package has no Tax Expenditures and Insights Statement for {lost}.",
                     "i" = "It has {names(TEIS_PAGES)}.",
                     "i" = "Statements are at {.url https://treasury.gov.au/publication}."), class = "ato_no_table", call = NULL)
  }
  parts <- lapply(sort(year), read_teis)
  if (length(parts) == 1L) return(parts[[1L]])
  joined_tbl(do.call(rbind, lapply(parts, as.data.frame)), parts, "Tax expenditures")
}

read_teis <- function(year) {
  page <- paste0("https://treasury.gov.au/publication/", TEIS_PAGES[[year]])
  title <- paste("Tax Expenditures and Insights Statement", year)
  key <- paste("teis", year)
  url <- .ato_env$datasets[[key]]
  if (is.null(url)) {
    saved <- file.path(ato_cache_dir(), ato_cache_name(page))
    got <- ato_perform(page)
    if (got$status == "ok") {
      text <- read_body(got$resp)
      save_text(text, saved)
    } else if (file.exists(saved)) {
      text <- read_text(saved)
    } else {
      cli::cli_abort(c("Could not open the page of the {title}.", "x" = "{got$reason}"),
                     class = c(if (got$status == "missing") "ato_not_found" else "ato_unavailable", "ato_download_error"), call = NULL)
    }
    links <- regmatches(text, gregexpr("href=\"[^\"]+\\.xlsx\"", text))[[1L]]
    if (length(links) == 0L) {
      cli::cli_abort("The page of the {title} has no link to a workbook: {.url {page}}.", class = "ato_layout", call = NULL)
    }
    url <- sub("^href=\"(.*)\"$", "\\1", links[1L])
    if (startsWith(url, "/")) url <- paste0("https://treasury.gov.au", url)
    .ato_env$datasets[[key]] <- url
  }
  file <- ato_file(url, title, licence = "CC BY 4.0", publisher = "The Treasury", kind = "xlsx")
  sheet <- pick_sheet(file$path, "revenue forgone")
  if (is.na(sheet)) stop_layout(file, "Revenue forgone estimates", "no such sheet")
  x <- sheet_text(file$path, sheet)
  top <- which(x[[1L]] == "Code")[1L]
  if (is.na(top)) stop_layout(file, sheet, "no row that starts with 'Code'")
  head <- unlist(x[top, ], use.names = FALSE)
  at <- which(!is.na(income_year(head)))
  if (length(at) == 0L) stop_layout(file, sheet, "no columns for years")
  body <- x[seq_len(nrow(x)) > top & !is.na(x[[1L]]), ]
  text <- unlist(body[at], use.names = FALSE)
  status <- c("-" = "nil", ".." = "rounds to zero", "*" = "unquantifiable", "nfp" = "not for publication")[text]
  value <- suppressWarnings(as.numeric(gsub(",", "", text, fixed = TRUE)))
  value[status %in% c("nil", "rounds to zero")] <- 0
  status[is.na(status) & !is.na(value)] <- "estimate"
  if (anyNA(status)) stop_layout(file, sheet, paste("an unknown mark:", text[is.na(status)][1L]))
  df <- data.frame(code = rep(body[[1L]], times = length(at)), title = rep(squish(body[[2L]]), times = length(at)),
                   year = rep(income_year(head[at]), each = nrow(body)), revenue_forgone_million = value,
                   status = unname(status), statement = year)
  df <- df[order(rep(seq_len(nrow(body)), times = length(at))), ]
  file$year <- year
  new_ato_tbl(df, file, title)
}
