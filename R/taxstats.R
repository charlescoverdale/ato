# Finding and reading a table of Taxation Statistics, which is a new dataset
# with about a hundred files each year.
#
# The ATO renumbers its tables: Table 14 of Individuals is occupations since
# 2013-14 but percentiles before that, and Companies Table 5 has been both
# financial ratios and industries by year. So a table is looked up by what
# its file's name says it holds, never by its number alone. A test checks each
# pattern against the file list of every release.
#   sheet   the letter at the end of the sheet's name, in a file with several
#   named   what the sheet is called in the one release that has words there
#   years   TRUE for a table that covers many years
table_of <- function(pattern, what, sheet = NULL, years = FALSE, named = NULL) {
  list(pattern = pattern, what = what, sheet = sheet, years = years, named = named)
}

TABLES <- list(
  individuals = table_of("^individual.*(selecteditems|01)byyear$", "individuals: selected items by year", years = TRUE),
  postcode = table_of("^individual.*taxablestatus.*postcode", "individuals by postcode", "B", named = "postcode only"),
  postcode_status = table_of("^individual.*taxablestatus.*postcode", "individuals by postcode and taxable status", "A",
                             named = "postcode & taxable status"),
  # 2011-12 only: a file of its own.
  postcode_alone = table_of("^individual06aselecteditemsbystateandpostcode", "individuals by postcode"),
  occupation = table_of("^individual.*occupation.*(gender|sex).*taxableincome", "individuals by occupation, sex and taxable income"),
  industry = table_of("^company0?4(selecteditemsby)?industry([0-9]*incomeyear)?$", "companies by industry", "A"),
  sub_industry = table_of("^company0?4(selecteditemsby)?industry([0-9]*incomeyear)?$", "companies by business activity", "B"),
  snapshot = table_of("^company.*selecteditems(byyear|forincomeyears)", "companies: selected items by year", "A", years = TRUE),
  industry_by_year = table_of("^company.*industrybyyear", "companies: key items by industry and year", years = TRUE),
  net_tax = table_of("^company.*nettax", "companies by net tax and type"),
  entity_type = table_of("^company.*taxableincometaxablestatus", "companies by type, taxable status and taxable income", "A"),
  taxable_status = table_of("^company[0-9]*(selecteditemsby)?taxablestatus.*size$", "companies by taxable status, type and size", "A"),
  size = table_of("^company.*companysize(and)?taxableincome", "companies by size and taxable income"),
  ratios = table_of("^company.*financialratios", "financial ratios of companies", "A"),
  international = table_of("^company.*relatedpartydealings(multiyear|byyear|[0-9]+to)", "international related party dealings of companies by year",
                           years = TRUE)
)

# "ts24individual06taxablestatusstatesa4postcode.xlsx" is
# "individual06taxablestatusstatesa4postcode".
table_key <- function(file) {
  key <- tolower(sub("(\\.(xlsx?|csv|zip|pdf))+$", "", basename(file), ignore.case = TRUE))
  key <- gsub("[^a-z0-9]", "", key)
  sub("^(ts[0-9]{2}|taxstats([0-9]{4})?)", "", key)
}

# The rows of a release's list of files that hold `table`.
find_table <- function(files, table) {
  which(grepl(TABLES[[table]]$pattern, table_key(files$file), perl = TRUE) & grepl("\\.xlsx?$", files$file, ignore.case = TRUE))
}

# A release of Taxation Statistics: its income year and its files. "latest" asks
# for each year from the newest that could be out.
taxstats_release <- function(year) {
  find <- function(y) c(list(year = y), ato_dataset(paste0("taxation-statistics-", y)))
  if (!identical(year, "latest")) {
    return(tryCatch(find(year), ato_not_found = function(e) {
      cli::cli_abort(c("There is no {year} release of Taxation Statistics on data.gov.au.",
                       "i" = "They come out about two years after the income year ends. {.code year = \"latest\"} finds the newest."),
                     class = c("ato_not_found", "ato_download_error"), call = NULL)
    }))
  }
  newest <- as.integer(format(Sys.Date(), "%Y")) - 2L
  unsure <- NULL
  for (y in year_label(seq(newest, newest - 4L))) {
    out <- tryCatch(find(y), ato_not_found = function(e) NULL, ato_unavailable = function(e) e)
    if (inherits(out, "error")) {
      unsure <- unsure %||% list(year = y, error = out)
    } else if (!is.null(out)) {
      if (!is.null(unsure)) {
        cli::cli_warn("Could not check whether there is a release for {unsure$year}. Using the one for {y}.", class = "ato_old_copy")
      }
      return(out)
    }
  }
  if (!is.null(unsure)) stop(unsure$error)
  cli::cli_abort(c("Found no recent release of Taxation Statistics on data.gov.au.",
                   "i" = "The ATO may have renamed them. Try a year, such as {.code year = \"2023-24\"}."),
                 class = c("ato_not_found", "ato_download_error"), call = NULL)
}

# One table for one or more income years, stacked, with the income year in the
# first column. `history` gives every year in the one release asked for. `tidy`
# is applied to each year's table.
taxstats <- function(year, table, history = FALSE, tidy = identity) {
  year <- unique(check_year(year))
  check_flag(history, "history")
  if (history && !TABLES[[table]]$years) {
    cli::cli_abort("{.code history = TRUE} is not possible here: the ATO's table of {TABLES[[table]]$what} covers one year.", call = NULL)
  }
  if (history && length(year) > 1L) {
    cli::cli_abort("With {.code history = TRUE}, give one {.arg year}: the release to read.", call = NULL)
  }
  stack_years(lapply(sort(year), function(y) tidy(taxstats_table(taxstats_release(y), table, history))))
}

# One table of one release.
taxstats_table <- function(release, table, history = FALSE) {
  if (table == "postcode" && length(find_table(release$files, "postcode_alone")) > 0L) table <- "postcode_alone"
  spec <- TABLES[[table]]
  what <- paste0("Taxation Statistics ", release$year, ", ", spec$what)
  hint <- if (spec$years) {
    "The newest release covers many years: try {.code year = \"latest\", history = TRUE}."
  } else {
    "The ATO does not publish every table in every year. {.code ato_catalog(dataset = \"{release$id}\")} lists the release's files."
  }
  none <- function(why) cli::cli_abort(c(why, "i" = hint), class = "ato_no_table", call = NULL, .envir = parent.frame())
  hit <- find_table(release$files, table)
  if (length(hit) == 0L) none("The ATO's {release$year} release of Taxation Statistics has no table of {spec$what}.")
  if (length(hit) > 1L) stop_layout(what, "more than one file with this table", release$files$file[hit])
  file <- release$files[hit, ]
  path <- dataset_file(file, what)
  sheet <- pick_sheet(path, spec$sheet, spec$named)
  # A file with one table does not have a second. With several, it may be there
  # under a name that this package does not know.
  if (is.na(sheet) && length(data_sheets(path)) > 1L) stop_layout(what, "sheets whose names this package does not know", data_sheets(path))
  if (is.na(sheet)) none("The {release$year} release has no separate table of {spec$what}.")

  cells <- sheet_text(path, sheet)
  by_year <- has_years_across(cells)
  df <- if (by_year) read_by_year(cells, sheet, what) else read_wide(cells, sheet, what)
  if (spec$years) {
    if (!"year" %in% names(df)) stop_layout(what, "no column of years")
    if (!history) {
      df <- df[df$year %in% release$year, , drop = FALSE]
      if (nrow(df) == 0L) none("The ATO's {spec$what} has no figures for {release$year}.")
    }
  } else {
    # The table's own title says which year it is for.
    stated <- title_year(cells, path)
    if (by_year || (!is.na(stated) && stated != release$year)) {
      stop_layout(what, if (by_year) "years across the top" else paste("figures for", stated))
    }
    df$year <- rep(release$year, nrow(df))
  }
  df <- df[c("year", setdiff(names(df), "year"))]
  with_source(df, file$url)
}

# Tables of several years, one on top of the other. The ATO renames, adds and
# drops columns, so the result has every column that any of the years has, with
# NA where a year lacks it.
stack_years <- function(parts) {
  if (length(parts) == 1L) return(parts[[1L]])
  columns <- unique(unlist(lapply(parts, names)))
  some <- setdiff(columns, Reduce(intersect, lapply(parts, names)))
  rows <- lapply(parts, function(d) {
    d[setdiff(columns, names(d))] <- NA
    d[columns]
  })
  if (length(some) > 0L) {
    first <- utils::head(some, 5L)
    more <- length(some) - length(first)
    cli::cli_inform(c("i" = "{length(some)} column{?s} {?is/are} not in every year. {?It is/They are} blank ({.code NA}) in the years that do not have {?it/them}.",
                      "i" = "These are items that the ATO added, dropped or renamed: {.field {first}}{if (more > 0) paste(' and', more, 'more')}.",
                      "!" = "A renamed item has one column under each name. Look for both before you compare years."))
  }
  with_source(do.call(rbind, rows), unlist(lapply(parts, attr, "source")))
}

# Rows that match a filter. Nothing left is worth a warning, and so is a value that no
# row has, where `found` is the column that must equal one of the values. `state` is
# the one that the rows were cut down to before.
keep_rows <- function(df, keep, arg, value, found = NULL, state = NULL) {
  keep <- keep & !is.na(keep)
  lost <- if (is.null(found)) character() else setdiff(value, found)
  if (!any(keep)) lost <- value
  if (length(lost) > 0L) cli::cli_warn("No row{if (!is.null(state)) paste0(' in ', paste(state, collapse = ' or '))} has {.arg {arg}} {.val {lost}}{if ('year' %in% names(df)) paste(' in', df$year[1L])}.")
  with_source(df[keep, , drop = FALSE], attr(df, "source"))
}

# Does each of `x` contain any of the texts, whatever the case?
contains <- function(x, text) Reduce(`|`, lapply(text, function(t) grepl(t, tolower(x), fixed = TRUE)))
