# Totals from the ATO's tables beside the budget's.

#' Compare a total with the Commonwealth's budget
#'
#' Sets a total from the ATO's tables beside the tax receipts in the Final
#' Budget Outcome of the same year. It catches a sum over the wrong rows, or
#' millions taken for dollars. It is not a test of accuracy, because the two
#' measure different things:
#'
#' * The ATO's tables have the tax assessed on the income of a year. The budget
#'   has the cash received in that year, much of it on the income of another.
#' * The ATO counts the returns processed by 16 months after the year ends, and
#'   adds later ones in the next two releases. See [ato_individuals()].
#' * The budget's line for individuals includes other withholding taxes.
#'
#' In the release for 2023-24, for the years from 2019-20, the net tax of
#' individuals was between 0.6 per cent below and 8.1 per cent above the
#' budget's figure, and that of companies between 6.1 per cent below and 10.3
#' per cent above. For superannuation funds the ATO's figure was more than
#' twice the budget's in four of the five years.
#'
#' @param value A total in Australian dollars, or a data frame to add up.
#' @param year Income year, such as `"2022-23"`.
#' @param measure Which receipts: one of the codes in the column `measure` of
#'   `ato_crosswalk("budget")`, such as `"individuals_income_tax_net"`,
#'   `"company_tax_net"`, `"superannuation_fund_taxes"`,
#'   `"fringe_benefits_tax"`, `"gst_net"` or `"taxation_receipts"`.
#' @param sum_column The column to add up, if `value` is a data frame. Not
#'   needed if it has only one column of numbers.
#' @param tolerance Warn if the difference is a larger share of the budget's
#'   figure than this. The default, 0.1, is 10 per cent.
#' @return A data frame with one row: `measure`, `year`, `value_aud`,
#'   `reference_aud`, `diff_aud`, `pct_diff` (the difference as a share of the
#'   budget's figure: 0.05 is 5 per cent), `definition` (what the budget's
#'   figure covers) and `source`.
#' @references
#' The Treasury (annual). \emph{Final Budget Outcome}. Commonwealth
#'   of Australia. \url{https://archive.budget.gov.au}
#' @family helpers
#' @export
#' @examples
#' # Net tax of individuals in Taxation Statistics 2023-24, Table 1
#' ato_reconcile(329513865188, "2023-24", "individuals_income_tax_net")
ato_reconcile <- function(value, year, measure, sum_column = NULL, tolerance = 0.1) {
  if (!is.numeric(tolerance) || length(tolerance) != 1L || is.na(tolerance) || tolerance < 0) {
    cli::cli_abort("{.arg tolerance} must be one share, such as 0.1 for 10 per cent.", call = NULL)
  }
  if (length(year) != 1L) cli::cli_abort("{.arg year} must be one income year.", call = NULL)
  year <- ato_year(year)
  if (is.data.frame(value)) {
    numbers <- names(value)[vapply(value, is.numeric, NA)]
    if (is.null(sum_column)) {
      if (length(numbers) != 1L) {
        cli::cli_abort(c("{.arg value} has {length(numbers)} columns of numbers.", "i" = "Name the one to add up in {.arg sum_column}."), call = NULL)
      }
      sum_column <- numbers
    }
    if (!is.character(sum_column) || length(sum_column) != 1L || !sum_column %in% numbers) {
      cli::cli_abort("{.arg sum_column} must be the name of one column of numbers in {.arg value}.", call = NULL)
    }
    if (nrow(value) == 0L || all(is.na(value[[sum_column]]))) {
      cli::cli_abort("The column {.field {sum_column}} has no numbers to add up.", call = NULL)
    }
    total <- sum(value[[sum_column]], na.rm = TRUE)
  } else {
    if (!is.numeric(value) || length(value) != 1L || is.na(value)) {
      cli::cli_abort("{.arg value} must be one number in Australian dollars, or a data frame.", call = NULL)
    }
    total <- as.numeric(value)
  }
  budget <- ato_crosswalk("budget")
  if (!is.character(measure) || length(measure) != 1L || !measure %in% budget$measure) {
    cli::cli_abort("{.arg measure} must be one of {.val {unique(budget$measure)}}.", call = NULL)
  }
  hit <- budget[budget$financial_year == year & budget$measure == measure, ]
  if (nrow(hit) == 0L) {
    cli::cli_abort(c("There is no budget figure for {year}.", "i" = "There are for {sort(unique(budget$financial_year))}."), call = NULL)
  }
  reference <- hit$value_aud_billion * 1e9
  share <- (total - reference) / reference
  if (abs(share) > tolerance) {
    cli::cli_warn(c("The total is {abs(round(100 * share, 1))} per cent {if (share > 0) 'above' else 'below'} the budget's figure.",
                    "i" = "Total: AUD {format(round(total / 1e9, 3), nsmall = 3, big.mark = ',')} billion. Budget: AUD {format(round(reference / 1e9, 3), nsmall = 3, big.mark = ',')} billion.",
                    "i" = "The two measure different things: see {.code ?ato_reconcile}."))
  }
  data.frame(measure = measure, year = year, value_aud = total, reference_aud = reference, diff_aud = total - reference,
             pct_diff = share, definition = hit$definition, source = hit$source)
}
