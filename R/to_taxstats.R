# Names of variables in the ATO's sample files of individual returns, as in
# Hugh Parsonage's taxstats package. Each pair was matched on the description
# of the variable that the ATO publishes with the sample file.

SAMPLE_FILE_NAMES <- c(
  salary_or_wages = "Sw_amt",
  allowances_earnings_tips_directors_fees_etc = "Alow_ben_amt",
  employment_termination_payments_taxable_component = "ETP_txbl_amt",
  gross_interest = "Grs_int_amt",
  dividends_unfranked = "Unfranked_Div_amt",
  dividends_franked = "Frk_Div_amt",
  dividends_franking_credit = "Dividends_franking_cr_amt",
  gross_rent = "Gross_rent_amt",
  rent_interest_deductions = "Rent_int_ded_amt",
  rent_capital_works_deductions = "Rent_cap_wks_amt",
  rent_other_rental_deductions = "Other_rent_ded_amt",
  net_rent = "Net_rent_amt",
  capital_gains_net_capital_gain = "Net_CG_amt",
  capital_gains_total_current_year_capital_gains = "Tot_CY_CG_amt",
  total_income_or_loss = "Tot_inc_amt",
  total_work_related_car_expenses = "WRE_car_amt",
  work_related_travel_expenses = "WRE_trvl_amt",
  total_work_related_uniform_clothing_expenses = "WRE_uniform_amt",
  total_work_related_self_education_expenses = "WRE_self_amt",
  other_work_related_expenses = "WRE_other_amt",
  interest_deductions = "Intrst_Ded_amt",
  dividend_deductions = "Div_Ded_amt",
  gifts_or_donations = "Gift_amt",
  personal_superannuation_contributions = "Non_emp_spr_amt",
  total_deductions = "Tot_ded_amt",
  reportable_employer_superannuation_contributions = "Rptbl_Empr_spr_cont_amt",
  taxable_income_or_loss = "Taxable_Income",
  help_debt_balance = "Help_debt",
  sex = "Gender",
  age_range = "age_range"
)

#' Use the variable names of the ATO's sample files
#'
#' The ATO also releases samples of individual tax returns without names, one
#' row per person. Hugh Parsonage's package taxstats has them. These functions
#' rename the columns of a table by group to match, or the other way round, so
#' that the same code can run on both.
#'
#' Only the names change, and the two are still different things. A column of
#' [ato_individuals_postcode()] is the total of a group, and the sample has one
#' person's amount. The codes differ too: the sample has `Gender` as 0 for male
#' and 1 for female, and `age_range` as 0 (70 and over) to 11 (under 20), where
#' the tables have words and other age groups. The sample files have no net
#' tax, Medicare levy, postcode or state, only a region code, so those columns
#' keep their names.
#'
#' @param df A data frame.
#' @param direction `"to_taxstats"` (the default), or `"from_taxstats"` to turn
#'   the sample file's names into this package's.
#' @return For `ato_to_taxstats()`, `df` with the new names. Other columns keep
#'   theirs. For `ato_schema_map()`, a data frame with the pairs of names:
#'   `ato_aggregate` and `taxstats_microdata`.
#' @references
#' Parsonage, H. \emph{taxstats}: R package of the ATO's sample files.
#'   \url{https://github.com/HughParsonage/taxstats}
#' @family helpers
#' @export
#' @examples
#' ato_to_taxstats(data.frame(postcode = "2000", salary_or_wages = 1e6, total_deductions = 5e4))
ato_to_taxstats <- function(df, direction = c("to_taxstats", "from_taxstats")) {
  direction <- match.arg(direction)
  if (!is.data.frame(df)) cli::cli_abort("{.arg df} must be a data frame.", call = NULL)
  map <- if (direction == "to_taxstats") SAMPLE_FILE_NAMES else stats::setNames(names(SAMPLE_FILE_NAMES), SAMPLE_FILE_NAMES)
  at <- match(names(df), names(map))
  names(df)[!is.na(at)] <- unname(map[at[!is.na(at)]])
  if (anyDuplicated(names(df)) > 0L) {
    cli::cli_abort("The table already has a column called {.field {names(df)[duplicated(names(df))]}}.", call = NULL)
  }
  df
}

#' @rdname ato_to_taxstats
#' @export
ato_schema_map <- function() {
  data.frame(ato_aggregate = names(SAMPLE_FILE_NAMES), taxstats_microdata = unname(SAMPLE_FILE_NAMES))
}
