#' Functions that have been removed
#'
#' These stop with an explanation. None of them ever returned the figures it
#' promised.
#'
#' * `ato_state_tax()` always returned an empty table. The ATO does not collect
#'   state taxes. The Australian Bureau of Statistics publishes them in
#'   \emph{Taxation Revenue, Australia}.
#' * `ato_international()` returned five numbers typed into the package. Use
#'   `get_oecd_tax()` in the readoecd package.
#' * `ato_rba()` read a table of the Reserve Bank that has GDP and income, not
#'   tax. For the Commonwealth's tax receipts see `ato_crosswalk("budget")`.
#' * `ato_compliance()` looked for datasets that do not exist. For what the ATO
#'   thinks it fails to collect see [ato_tax_gaps()].
#' * `ato_division293()` always stopped. The ATO publishes no table of the
#'   extra tax on contributions of high earners.
#' * `ato_whm()` always stopped. Taxation Statistics has one item on working
#'   holiday makers, their net income, in [ato_individuals()].
#'
#' @param ... Ignored.
#' @return Nothing. They always stop.
#' @name ato-defunct
#' @keywords internal
NULL

removed <- function(name, why, instead) {
  cli::cli_abort(c("{.fn {name}} has been removed.", "x" = why, "i" = instead), class = "ato_removed", call = NULL)
}

#' @rdname ato-defunct
#' @export
ato_state_tax <- function(...) {
  removed("ato_state_tax", "It always returned an empty table: the ATO does not collect state taxes.",
          "The Australian Bureau of Statistics publishes them in {.emph Taxation Revenue, Australia}.")
}

#' @rdname ato-defunct
#' @export
ato_international <- function(...) {
  removed("ato_international", "It returned five numbers typed into the package.",
          "Use {.fn get_oecd_tax} in the {.pkg readoecd} package.")
}

#' @rdname ato-defunct
#' @export
ato_rba <- function(...) {
  removed("ato_rba", "The Reserve Bank's table that it read has GDP and income, not tax.",
          "{.code ato_crosswalk(\"budget\")} has the Commonwealth's tax receipts.")
}

#' @rdname ato-defunct
#' @export
ato_compliance <- function(...) {
  removed("ato_compliance", "The datasets it looked for do not exist.", "See {.fn ato_tax_gaps} for the ATO's estimates of uncollected tax.")
}

#' @rdname ato-defunct
#' @export
ato_division293 <- function(...) {
  removed("ato_division293", "The ATO publishes no table of Division 293 tax.",
          "{.fn ato_super_funds} has the tax that funds pay on contributions.")
}

#' @rdname ato-defunct
#' @export
ato_whm <- function(...) {
  removed("ato_whm", "The ATO publishes no table of working holiday makers.",
          "{.fn ato_individuals} has their net income, as the item {.val Working holiday maker net income}.")
}
