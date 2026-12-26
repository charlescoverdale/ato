# Names of columns that the ATO has changed over the years.

# What this package calls a column, and what else it has been called.
COLUMN_NAMES <- list(
  state = c("state_territory", "state_or_territory"),
  postcode = "post_code",
  sex = "gender",
  industry = c("industry_description", "anzsic_industry"),
  entity_type = c("tax_entity_type", "company_type"),
  occupation = "occupation_description",
  total_income_or_loss = "total_income",
  taxable_income_or_loss = "taxable_income",
  salary_or_wages = c("salary_wages", "salary_and_wages")
)

#' Give columns the same names across years
#'
#' The ATO renames columns now and then: `gender` became `sex`, for example.
#' The functions of this package already allow for the changes found in
#' Taxation Statistics from 2011-12. This is for tables that you read yourself,
#' with [ato_download()] or in another way, and want to stack.
#'
#' A column is only renamed if the table does not already have one of the new
#' name. The matching column of counts, which ends in `_no`, is renamed too.
#'
#' @param df A data frame.
#' @return `df` with the new names. Nothing is dropped.
#' @family helpers
#' @export
#' @examples
#' ato_harmonise(data.frame(gender = "Female", total_income_no = 2, total_income = 100))
ato_harmonise <- function(df) {
  if (!is.data.frame(df)) cli::cli_abort("{.arg df} must be a data frame.", call = NULL)
  for (new in names(COLUMN_NAMES)) {
    for (end in c("", "_no")) {
      old <- intersect(paste0(COLUMN_NAMES[[new]], end), names(df))
      name <- paste0(new, end)
      if (length(old) == 0L) next
      if (name %in% names(df) || length(old) > 1L) {
        both <- intersect(c(name, old), names(df))
        cli::cli_warn("The table has more than one column for {.field {name}}: {.field {both}}. They keep their names.")
        next
      }
      names(df)[names(df) == old] <- name
    }
  }
  df
}
