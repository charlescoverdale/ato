#' ato: tables of the Australian Taxation Office
#'
#' Reads the tables that the Australian Taxation Office (ATO) publishes on
#' data.gov.au into data frames.
#'
#' @section Where to start:
#' * People: [ato_individuals()] for the headline figures, then by
#'   [postcode][ato_individuals_postcode()] and
#'   [occupation][ato_individuals_occupation()].
#' * Companies: [ato_companies()] by industry, size and type, and
#'   [ato_top_taxpayers()] by name.
#' * Any other table: [ato_catalog()] lists the ATO's datasets and files, and
#'   [ato_download()] reads one.
#' * Real terms and per head: [ato_deflate()] and [ato_per_capita()]. They need
#'   no internet.
#'
#' @section Before you use the numbers:
#' * Amounts are in the dollars of their own year.
#' * An income year runs from 1 July to 30 June. `"2023-24"` ends on 30 June
#'   2024, and its tables came out in 2026.
#' * To protect privacy the ATO leaves out small groups or adds them to others,
#'   in rows such as `"NSW other"`.
#' * The ATO revises earlier years. A table that covers many years has newer
#'   figures for 2021-22 than the release for 2021-22 does.
#'
#' @section Downloads:
#' Each file is downloaded once and saved. In every session the package asks
#' data.gov.au whether the ATO has changed the file since, and if so
#' downloads it again. If data.gov.au does not answer, you get the saved
#' copy, or else the Internet Archive's newest good copy, with a warning that
#' gives its date. If there is neither, you get an error.
#'
#' Files are saved in `tools::R_user_dir("ato", "cache")`. For another folder
#' use `options(ato.cache_dir = "data/ato")`. [ato_clear_cache()] deletes them.
#'
#' Every data frame has the address of the file it came from in
#' `attr(x, "source")`.
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom rlang abort
NULL

# What the package remembers during a session: the lists of files it has looked
# up, and which sites did not answer.
.ato_env <- new.env(parent = emptyenv())
.ato_env$datasets <- list()
.ato_env$down <- list()

`%||%` <- function(x, y) if (is.null(x)) y else x
