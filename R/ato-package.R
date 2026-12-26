#' ato: data of the Australian Taxation Office
#'
#' Reads the tables that the Australian Taxation Office (ATO) publishes on
#' data.gov.au into data frames, from Taxation Statistics to the tax paid by
#' each large company.
#'
#' @section Where to start:
#' * People: [ato_individuals()], and by [postcode][ato_individuals_postcode()],
#'   [occupation][ato_individuals_occupation()], [age][ato_individuals_age()],
#'   [sex][ato_individuals_sex()] and [state][ato_individuals_state()]. Study
#'   loans: [ato_help()].
#' * Companies: [ato_companies()], [ato_industry()], and by name in
#'   [ato_top_taxpayers()], [ato_rdti()] and [ato_vttc()]. Dealings with
#'   related parties abroad: [ato_irpd()]. Small business benchmarks:
#'   [ato_sme_benchmarks()].
#' * Superannuation funds and charities: [ato_super_funds()],
#'   [ato_charities()].
#' * Single taxes: [ato_gst()], [ato_fbt()], [ato_payg()], [ato_excise()],
#'   [ato_fuel_tax_credits()], [ato_prrt()], [ato_medicare_levy()].
#' * What is not collected: [ato_tax_gaps()] and [ato_tax_expenditures()].
#' * Anything else: [ato_catalog()], [ato_meta()] and [ato_download()].
#'
#' @section Before you use the numbers:
#' * Amounts are in the dollars of their own year. [ato_deflate()] converts
#'   them.
#' * An income year runs from 1 July to 30 June. `"2023-24"` ends on 30 June
#'   2024, and most tables for it came out in 2026.
#' * To protect privacy the ATO leaves out small groups or adds them to others,
#'   and adds rows such as `"NSW other"`. Rows add up to the total, but a small
#'   group's own row can miss people.
#' * The ATO revises earlier years. A table that covers many years has newer
#'   figures for 2019-20 than the release for 2019-20 does.
#' * The ATO can replace a file after it is published. [ato_manifest()] and
#'   [ato_cite()] record which file a result came from, and when it was read.
#'
#' @section Options:
#' * `ato.cache_dir`: where downloaded files are kept. See [ato_cache_info()].
#' * `ato.base_url`: where to look for data.gov.au. While that site is down,
#'   the Internet Archive has copies of many of its files:
#'   `options(ato.base_url = "https://web.archive.org/web/2026id_/https://data.gov.au")`.
#'
#' @keywords internal
"_PACKAGE"
