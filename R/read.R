# Reading the ATO's workbooks.
#
# Nearly all of them hold a sheet of notes and then one or more tables, each
# with its title in the first row. There are two layouts:
#   - a list of items down the side with income years across the top
#     (read_by_year)
#   - categories in the first columns and one column per item (read_wide).
# Every cell is read as text and converted here, so that a code such as
# postcode 0800 stays as it is and nothing is turned into NA unseen.

# What the ATO writes for a figure it leaves out: not available or not
# published. "?" marks an amount for which no taxpayer reported anything.
NOT_AVAILABLE <- c("na", "n/a", "n.a.", "nil", "np", "n.p.", "n/p", "-", "--", "\u2013", "\u2014", ".", "..", "...",
                   "*", "**", "?", "\u2020", "\u2021", "#n/a", "not available", "not applicable")

# A sheet of a workbook as text, one column per column. Rows and columns with
# nothing in them are kept, since blank rows separate the parts of a table.
sheet_text <- function(path, sheet) {
  x <- suppressMessages(readxl::read_excel(path, sheet = sheet, col_names = FALSE, col_types = "text",
                                           .name_repair = "minimal", trim_ws = TRUE))
  x <- as.data.frame(x, stringsAsFactors = FALSE)
  names(x) <- paste0("c", seq_along(x))
  x[] <- lapply(x, squish)
  x
}

# Single spaces, no line breaks, and NA for an empty cell.
squish <- function(x) {
  x <- trimws(gsub("[[:space:]\u00a0]+", " ", x))
  x[!nzchar(x)] <- NA_character_
  x
}

# Sheets that hold a table, not notes or a contents page.
data_sheets <- function(path) {
  sheets <- readxl::excel_sheets(path)
  notes <- "\\b(notes?|title|information|info|cover|contents?|index|explanatory|version ?control|about|disclaimer|glossary|metadata)\\b"
  table <- sheets[!grepl(notes, sheets, ignore.case = TRUE, perl = TRUE)]
  if (length(table) == 0L) sheets else table
}

# The name of the sheet that matches `pattern`, or the first table. A file with
# two tables has sheets such as "Table 4A" and "Company Table 4B ". The number
# is not always that of the file (company table 7 of 2015-16 is in sheet 8), so
# the pattern for those is only "A" or "B".
pick_sheet <- function(path, pattern = NULL) {
  sheets <- data_sheets(path)
  if (is.null(pattern)) return(sheets[1L])
  sheets <- readxl::excel_sheets(path)
  if (pattern %in% sheets) return(pattern)
  lettered <- pattern %in% c("A", "B")
  if (lettered) pattern <- paste0("[0-9]", pattern, "\\s*$")
  hit <- grep(pattern, sheets, ignore.case = TRUE, perl = TRUE)
  if (length(hit) > 0L) return(sheets[hit[1L]])
  # Older workbooks have one table, called "table 1" or anything else, where
  # newer ones have 1A and 1B.
  data <- data_sheets(path)
  if (lettered && startsWith(pattern, "[0-9]A") && length(data) == 1L) data else NA_character_
}

# Numbers. `bad` collects anything that is neither a number nor one of the
# ATO's marks for a missing figure.
as_number <- function(x) {
  x <- gsub(",", "", x, fixed = TRUE)
  # "<5" stands for a number the ATO keeps back.
  x[tolower(x) %in% NOT_AVAILABLE | grepl("^< ?[0-9.]+$", x)] <- NA_character_
  out <- suppressWarnings(as.numeric(x))
  bad <- is.na(out) & !is.na(x)
  # "$1,234" and "12.5%" as text.
  y <- sub("^(-?)\\$", "\\1", x[bad])
  percent <- grepl("%$", y)
  y <- suppressWarnings(as.numeric(sub("%$", "", y)))
  out[bad] <- ifelse(percent, y / 100, y)
  attr(out, "bad") <- unique(x[is.na(out) & !is.na(x)])
  out
}

looks_numeric <- function(x) {
  x <- x[!is.na(x)]
  length(x) > 0L && length(attr(as_number(x), "bad")) == 0L
}

# The row of column headings: the first with text in at least two cells. The
# title stands alone in its row, though some title rows have stray numbers
# in them, which do not count.
header_row <- function(x, look = 25L) {
  for (i in seq_len(min(nrow(x), look))) {
    cells <- unlist(x[i, ], use.names = FALSE)
    if (sum(!is.na(cells) & is.na(suppressWarnings(as.numeric(cells)))) >= 2L) return(i)
  }
  NA_integer_
}

# "2023-24" from a heading such as "2023\u201324", "1999\u20132000" or "1987\u2013882",
# where the last 2 is a footnote. NA if it is not an income year.
income_year <- function(x) {
  m <- regmatches(x, regexec("^([12][0-9]{3}) ?[-\u2013\u2014/] ?([0-9]{2,5})( |$)", x))
  vapply(m, function(p) {
    if (length(p) < 3L) return(NA_character_)
    start <- as.integer(p[2L])
    end <- sprintf("%02d", (start + 1L) %% 100L)
    # The year ends in "00" and "2000" alike, perhaps followed by a footnote.
    ok <- startsWith(p[3L], end) || startsWith(p[3L], as.character(start + 1L))
    if (ok) paste0(start, "-", end) else NA_character_
  }, "")
}

# Remove the footnote numbers at the end of a label: "Net rent2,3" is
# "Net rent". Numbers that belong to the name stay.
strip_notes <- function(x) {
  keep <- grepl("\\b(SA[1-4]|Level [0-9]|COVID-19|[A-Z][0-9])$", x, perl = TRUE)
  out <- sub("(?<=[[:alpha:])%.\u2019'])[0-9]{1,2}(, ?[0-9]{1,2})*$", "", x, perl = TRUE)
  ifelse(keep, x, trimws(out))
}

# A heading split into its label and its unit: "Net rent2 $" is "Net rent"
# in "$". The ATO writes the unit last.
UNITS <- "(no\\.?|hrs|\\$ ?m(illion)?|\\$ ?billion|\\$|%|per cent|ML|LALs?|kL|kg|litres?|megalitres?|ratio)"

split_unit <- function(x) {
  # The unit can carry a footnote of its own: "GST records no.3".
  pattern <- paste0("^(.*[^[:space:]])[[:space:]]*(?<![[:alpha:]])\\(?", UNITS, "\\)?([0-9]{1,2}(, ?[0-9]{1,2})*)?$")
  has <- grepl(pattern, x, perl = TRUE)
  unit <- ifelse(has, sub(pattern, "\\2", x, perl = TRUE), NA_character_)
  label <- ifelse(has, sub(pattern, "\\1", x, perl = TRUE), x)
  # Some headings are a unit and nothing else.
  bare <- grepl("^no\\.?[0-9, ]*$", x, ignore.case = TRUE)
  label[bare] <- "number"
  unit[bare] <- "number"
  bare <- grepl("^\\$[0-9, ]*$", x)
  label[bare] <- "amount"
  unit[bare] <- "$"
  data.frame(label = strip_notes(label), unit = sub("\\.$", "", unit))
}

snake_case <- function(x) {
  x <- gsub("&", " and ", x, fixed = TRUE)
  x <- gsub("['\u2018\u2019]", "", x)
  gsub("^_+|_+$", "", gsub("[^a-z0-9]+", "_", tolower(x)))
}

# Column names: counts end in "_no". Amounts in dollars have no ending.
column_names <- function(x) {
  part <- split_unit(x)
  name <- snake_case(part$label)
  count <- part$unit %in% "no"
  name[count] <- paste0(name[count], "_no")
  percent <- part$unit %in% c("%", "per cent")
  name[percent] <- paste0(name[percent], "_pct")
  million <- grepl("^\\$ ?m", part$unit) & !is.na(part$unit)
  name[million] <- paste0(name[million], "_million")
  blank <- is.na(name) | !nzchar(name)
  name[blank] <- paste0("x", which(blank))
  make.unique(name, sep = "_")
}

# The ATO's changing names for the columns that say what a row is about, and
# the one name this package uses for each.
CATEGORY_COLUMNS <- c(
  year = "^(income|financial)_?year$",
  lodgment_method = "^lodge?ment_method$",
  sex = "^(sex|gender)$",
  taxable_status = "^tax(able)?_status$",
  state = "^(state|state_or_territory|state_territory|state_and_territory|state_territories)$",
  sa4 = "^(statistical_area_level_4.*|sa4|sa4_name|region)$",
  postcode = "^post_?code[0-9]*$",
  age_range = "^age_?(range|group)?s?$",
  taxable_income_range = "^(taxable|net)_(or_net_)?income_(or_loss_)?(range|ranges|band)s?$|^ranged_taxable_income$|^taxable_income_range$",
  tax_bracket_code = "^tax_bracket$",
  tax_bracket = "^taxable_income_ranges?_tax_brackets?$",
  broad_industry = "^broad_industry$",
  fine_industry = "^fine_industry$",
  occupation_unit_group = "^occupation_unit_group$",
  company_size = "^company_size(_by_total_income)?$",
  net_tax_range = "^net_tax_ranges?$",
  fbt_payable_range = "^(net_)?fbt_payable(_ranges?)?$",
  residency_status = "^residen(t|cy)_status$",
  business_status = "^busiess_status$",
  withholder_type = "^type_of_withholder$",
  fund_type = "^(fund_type|type_of_fund)$"
)

standard_category <- function(name) {
  for (new in names(CATEGORY_COLUMNS)) {
    name[grepl(CATEGORY_COLUMNS[[new]], name) & !(new %in% name)] <- new
  }
  name
}

# A table with one row per category and one column per item.
#
# Codes stay text. Everything after the last category column is numeric:
# a column that holds something else is an error, because it would mean that
# the table is not what this code takes it for.
read_wide <- function(file, sheet = NULL) {
  name <- pick_sheet(file$path, sheet)
  if (is.na(name)) return(NULL)
  x <- sheet_text(file$path, name)
  top <- header_row(x)
  if (is.na(top)) stop_layout(file, name, "no row of column headings")
  head <- unlist(x[top, ], use.names = FALSE)
  body <- x[-seq_len(top), , drop = FALSE]
  used <- !is.na(head) | vapply(body, function(col) any(!is.na(col)), NA)
  body <- body[, used, drop = FALSE]
  head <- head[used]

  # "Number of companies" was the heading of what is now "Companies no."
  head <- sub("^number of (fbt )?([a-z]+)( no\\.?)?([0-9, ]*)$", "\\2 no.", head, ignore.case = TRUE)
  head <- sub("^number of individuals with (private health insurance)( no\\.?)?$", "People with \\1 no.", head, ignore.case = TRUE)
  # Other headings that changed while the thing counted did not.
  head <- sub("^value of claims\\b", "Claims", head, ignore.case = TRUE)
  head <- sub("^total (employees|remuneration)", "\\1", head, ignore.case = TRUE)
  part <- split_unit(head)
  names <- column_names(head)
  measure <- !is.na(part$unit)
  # A column without a unit is still an amount if it holds only numbers,
  # comes after the first column with a unit, and is not a code.
  first <- which(measure)[1L]
  if (!is.na(first)) {
    late <- which(!measure & seq_along(measure) > first)
    measure[late] <- vapply(late, function(j) looks_numeric(body[[j]]), NA)
  }
  names[!measure] <- standard_category(names[!measure])
  names(body) <- make.unique(names, sep = "_")

  # A row with no figures is a note or a gap.
  if (any(measure)) {
    body <- body[rowSums(!is.na(body[measure])) > 0L, , drop = FALSE]
  }
  for (j in which(measure)) {
    value <- as_number(body[[j]])
    if (length(attr(value, "bad")) > 0L) {
      stop_layout(file, name, paste0("text in the column of figures '", head[j], "': ", attr(value, "bad")[1L]))
    }
    body[[j]] <- as.numeric(value)
  }
  # The one category that is a number. As text, "20" would come after "100".
  if ("percentile" %in% names(body)) body$percentile <- as.numeric(as_number(body$percentile))
  if ("postcode" %in% names(body)) body$postcode <- pad_code(body$postcode, 4L)
  if ("industry_code" %in% names(body)) body$industry_code <- pad_code(body$industry_code, 5L)
  if ("broad_industry" %in% names(body)) {
    body <- body[!is_industry_total(body$broad_industry, body[["fine_industry"]]), , drop = FALSE]
  }
  for (column in intersect(c("broad_industry", "industry"), names(body))) body[[column]] <- tidy_industry(body[[column]])
  if ("fine_industry" %in% names(body)) body$fine_industry <- tidy_group(body$fine_industry)
  if ("industry_code" %in% names(body)) body <- place_activities(body)
  if ("withholder_type" %in% names(body)) {
    body$withholder_type <- paste0(toupper(substr(body$withholder_type, 1L, 1L)), substring(body$withholder_type, 2L))
  }
  if ("year" %in% names(body)) {
    year <- income_year(body$year)
    body$year <- ifelse(is.na(year), body$year, year)
  }
  rownames(body) <- NULL
  attr(body, "title") <- clean_title(sheet_title(x, top))
  body
}

# The divisions of ANZSIC 2006.
ANZSIC_DIVISIONS <- c(
  A = "Agriculture, Forestry and Fishing", B = "Mining", C = "Manufacturing",
  D = "Electricity, Gas, Water and Waste Services", E = "Construction", F = "Wholesale Trade",
  G = "Retail Trade", H = "Accommodation and Food Services", I = "Transport, Postal and Warehousing",
  J = "Information Media and Telecommunications", K = "Financial and Insurance Services",
  L = "Rental, Hiring and Real Estate Services", M = "Professional, Scientific and Technical Services",
  N = "Administrative and Support Services", O = "Public Administration and Safety",
  P = "Education and Training", Q = "Health Care and Social Assistance",
  R = "Arts and Recreation Services", S = "Other Services"
)

# One name for each industry division. The ATO writes "a. Agriculture",
# "A.Agriculture", "Agriculture" with no letter, and "Z. Other" with the digit
# of a footnote, sometimes in one workbook. The groups that are not ANZSIC
# divisions keep the ATO's letter, because their meaning changed with it.
tidy_industry <- function(x) {
  letter <- ifelse(grepl("^[A-Za-z]\\. ?[A-Za-z]", x), toupper(substr(x, 1L, 1L)), NA_character_)
  name <- strip_notes(sub("^[A-Za-z]\\. ?", "", x))
  plain <- function(s) gsub("[^a-z]", "", gsub("&", "and", tolower(s), fixed = TRUE))
  bare <- is.na(letter)
  letter[bare] <- names(ANZSIC_DIVISIONS)[match(plain(name[bare]), plain(ANZSIC_DIVISIONS))]
  known <- letter %in% names(ANZSIC_DIVISIONS)
  name[known] <- ANZSIC_DIVISIONS[letter[known]]
  name[name %in% c("OTHER", "other")] <- "Other"
  ifelse(is.na(letter), name, paste0(letter, ". ", name))
}

# The three-digit groups of ANZSIC 2006, each with its division.
industry_groups <- function() {
  x <- unique(as.data.frame(ato_crosswalk("anzsic"))[c("group", "group_name", "division")])
  # Not in the table of 2023-24, which joins them to others.
  rbind(x, data.frame(group = c("633", "755"), group_name = c("Superannuation Funds", "Government Representation"),
                      division = c("K", "O")))
}

# One name for each industry group. Up to 2013-14 the ATO left out the number,
# "Mushroom and Vegetable Growing" for "012 Mushroom and Vegetable Growing", so
# the same group would not match across years. Rows that join two groups
# have no number and keep the ATO's words.
tidy_group <- function(x) {
  groups <- industry_groups()
  plain <- function(s) gsub("[^a-z]", "", gsub("&", "and", tolower(s), fixed = TRUE))
  x <- sub("([A-Za-z])[0-9]$", "\\1", x)
  number <- ifelse(grepl("^[0-9]{3} ", x), substr(x, 1L, 3L), groups$group[match(plain(x), plain(groups$group_name))])
  name <- groups$group_name[match(number, groups$group)]
  division <- unname(ANZSIC_DIVISIONS)[match(plain(x), plain(ANZSIC_DIVISIONS))]
  out <- ifelse(is.na(name), ifelse(is.na(division), x, division), paste(number, name))
  out[out %in% "OTHER"] <- "Other"
  out
}

# The tables by business activity do not all say which industry each activity
# belongs to: 2015-16 has only the code, and 2020-21 no broad industry. The code
# starts with the number of the group.
place_activities <- function(body) {
  groups <- industry_groups()
  given <- body[["fine_industry"]]
  if (is.null(given)) given <- rep(NA_character_, nrow(body))
  if ("business_description" %in% names(body)) {
    body$business_description <- sub("([A-Za-z])[0-9]$", "\\1", body$business_description)
  }
  text <- !is.na(body$industry_code) & !grepl("^[0-9]+$", body$industry_code)
  given[text & is.na(given)] <- body$industry_code[text & is.na(given)]
  body$industry_code[text] <- NA
  at <- match(ifelse(is.na(body$industry_code), substr(given, 1L, 3L), substr(body$industry_code, 1L, 3L)), groups$group)
  fine <- ifelse(is.na(at), given, paste(groups$group, groups$group_name)[at])
  letter <- groups$division[at]
  broad <- ifelse(is.na(letter), ifelse(fine %in% "Other", "Z. Other", NA), paste0(letter, ". ", ANZSIC_DIVISIONS[letter]))
  if ("broad_industry" %in% names(body)) broad <- ifelse(is.na(body$broad_industry), broad, body$broad_industry)
  body$broad_industry <- unname(broad)
  body$fine_industry <- fine
  first <- c("industry_code", "broad_industry", "fine_industry", "business_description")
  body[c(intersect(first, names(body)), setdiff(names(body), first))]
}

# Older tables by industry have rows of totals among the industries: "TOTAL",
# "B. Mining Total", "Total Mining", "Grand Total". Left in, they double any sum. The row "All
# Industries" of the fringe benefits table is not one of them: it holds the
# employers with no tax to pay.
is_industry_total <- function(broad, fine = NULL) {
  whole <- "^(grand )?total( all industries)?$"
  out <- grepl(whole, broad, ignore.case = TRUE) | grepl("^[A-Za-z]\\. ?.* total$", broad, ignore.case = TRUE)
  if (!is.null(fine)) out <- out | grepl(whole, fine, ignore.case = TRUE) | grepl("^total ", fine, ignore.case = TRUE)
  out
}

# Postcode 0800 and industry code 01110 lose their first zero when a sheet
# holds them as numbers.
pad_code <- function(x, width) {
  short <- !is.na(x) & grepl("^[0-9]+$", x) & nchar(x) < width
  x[short] <- paste0(strrep("0", width - nchar(x[short])), x[short])
  x
}

# A list of items with years across the top, as one row per item, unit and
# year. Columns:
#   section  the heading the item stands under, or headings joined by " > "
#            where one sits inside another
#   item     the ATO's name for it
#   detail   what else tells rows apart, where the table has it: who collects
#            an excise, or which of two taxes a column is about
#   unit     "no", "$", "$m" and so on
#   year     "2023-24"
#   value
#   row      the item's place in the ATO's table, since the ATO uses some
#            names more than once under the same heading
read_by_year <- function(file, sheet = NULL) {
  name <- pick_sheet(file$path, sheet)
  if (is.na(name)) return(NULL)
  x <- sheet_text(file$path, name)

  years <- NULL
  for (i in seq_len(min(nrow(x), 25L))) {
    y <- income_year(unlist(x[i, ], use.names = FALSE))
    if (any(!is.na(y)) && sum(!is.na(y)) > sum(!is.na(years))) {
      years <- y
      top <- i
    }
  }
  if (is.null(years)) stop_layout(file, name, "no row of income years")
  first <- which(!is.na(years))[1L]
  if (first == 1L) stop_layout(file, name, "no column of items")
  # One year can stand above several columns.
  at <- seq.int(first, ncol(x))
  years <- fill_down(years)[at]
  label_cols <- seq_len(first - 1L)

  # Rows of headings under the years: which tax, which unit.
  heads <- list()
  start <- top + 1L
  while (start <= nrow(x)) {
    cells <- unlist(x[start, at], use.names = FALSE)
    text <- cells[!is.na(cells)]
    if (length(text) == 0L || any(tolower(text) %in% NOT_AVAILABLE) ||
        any(!is.na(suppressWarnings(as.numeric(gsub(",", "", text)))))) break
    for (y in unique(years)) cells[years == y] <- fill_down(cells[years == y])
    heads <- c(heads, list(cells))
    start <- start + 1L
  }
  body <- x[seq_len(nrow(x)) >= start, , drop = FALSE]
  used <- !is.na(years) & vapply(body[at], function(col) any(!is.na(col)), NA)
  at <- at[used]
  years <- years[used]
  heads <- lapply(heads, `[`, used)

  item <- body[[1L]]
  labels <- if (length(label_cols) > 1L) body[label_cols[-1L]] else list()
  filled <- rowSums(!is.na(as.matrix(body[at]))) > 0L

  # Headings. A heading straight under another one belongs to it.
  section <- rep(NA_character_, nrow(body))
  stack <- character()
  after_data <- TRUE
  for (i in seq_len(nrow(body))) {
    if (filled[i]) {
      if (is.na(item[i]) && i > 1L) item[i] <- item[i - 1L]
      # A row called just "Total" adds up the whole block.
      inside <- if (identical(tolower(strip_notes(item[i])), "total")) utils::head(stack, 1L) else stack
      if (length(inside) > 0L) section[i] <- paste(inside, collapse = " > ")
      after_data <- TRUE
    } else if (is.na(item[i])) {
      stack <- character()
      after_data <- TRUE
    } else {
      if (after_data && length(stack) > 0L) stack <- stack[-length(stack)]
      stack <- c(stack, strip_notes(sub(":$", "", item[i])))
      after_data <- FALSE
    }
  }

  rows <- which(filled)
  n <- length(rows)
  k <- length(at)
  value <- lapply(at, function(j) as_number(body[[j]][rows]))
  unit <- NULL
  detail <- NULL
  if (length(heads) > 0L) {
    unit <- rep(heads[[length(heads)]], each = n)
    if (length(heads) > 1L) detail <- rep(heads[[length(heads) - 1L]], each = n)
  } else if (length(labels) > 0L) {
    unit <- rep(labels[[length(labels)]][rows], times = k)
  }
  if (is.null(detail) && length(labels) > 1L) detail <- rep(labels[[1L]][rows], times = k)

  out <- data.frame(section = rep(section[rows], times = k),
                    item = rep(strip_notes(sub("^[-\u2013] ?", "", item[rows])), times = k))
  if (!is.null(detail)) out$detail <- strip_notes(detail)
  out$unit <- if (is.null(unit)) NA_character_ else sub("\\.$", "", unit)
  out$year <- rep(years, each = n)
  out$value <- unlist(lapply(value, as.numeric))
  out$row <- rep(seq_along(rows), times = k)
  attr(out, "text") <- unique(unlist(lapply(value, attr, "bad")))
  attr(out, "title") <- clean_title(sheet_title(x, top))
  out
}

# Carry the last value forward over gaps.
fill_down <- function(x) {
  seen <- cumsum(!is.na(x))
  c(NA_character_, x[!is.na(x)])[seen + 1L]
}

sheet_title <- function(x, top) {
  if (top < 2L) return(NA_character_)
  title <- unlist(x[1L, ], use.names = FALSE)
  title[!is.na(title)][1L]
}

clean_title <- function(x) {
  if (length(x) != 1L || is.na(x)) return(NA_character_)
  strip_notes(sub("([0-9]{4}[\u2013-][0-9]{2})[0-9](,[0-9])*$", "\\1", x))
}

# The ATO has laid a table out in a way this package does not know.
stop_layout <- function(file, sheet, problem) {
  cli::cli_abort(c("Could not read the sheet {.val {sheet}} of {file$title}.",
                   "x" = "It has {problem}.",
                   "i" = "The ATO may have changed the file. Please report this at {.url https://github.com/charlescoverdale/ato/issues}."),
                 class = "ato_layout", call = NULL)
}
