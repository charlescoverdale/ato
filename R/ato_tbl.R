# Data frames that know which file they came from.

SOURCE_ATTRIBUTES <- c("ato_title", "ato_source", "ato_licence", "ato_publisher", "ato_retrieved", "ato_sha256",
                       "ato_snapshot_date", "ato_dataset", "ato_year")

# `file` is what ato_file() returns, or a list with the same names.
new_ato_tbl <- function(df, file, title) {
  rownames(df) <- NULL
  for (a in setdiff(names(attributes(df)), c("names", "row.names", "class"))) attr(df, a) <- NULL
  attr(df, "ato_title") <- title
  attr(df, "ato_source") <- file$url
  attr(df, "ato_licence") <- file$licence
  attr(df, "ato_publisher") <- file$publisher
  attr(df, "ato_retrieved") <- file$retrieved
  attr(df, "ato_sha256") <- file$sha256
  attr(df, "ato_snapshot_date") <- ato_snapshot_str()
  attr(df, "ato_dataset") <- file$dataset
  attr(df, "ato_year") <- file$year
  class(df) <- unique(c("ato_tbl", class(df)))
  df
}

# `out`, made from the table `about`, with the source of `about`.
keep_source <- function(out, about) {
  rownames(out) <- NULL
  for (a in SOURCE_ATTRIBUTES) attr(out, a) <- attr(about, a)
  class(out) <- unique(c("ato_tbl", class(out)))
  out
}

# `out`, stacked from the tables in `parts`, with all their sources.
joined_tbl <- function(out, parts, title) {
  each <- function(a) unlist(lapply(parts, function(p) attr(p, a) %||% NA_character_))
  first <- !duplicated(each("ato_source"))
  if (sum(first) == 1L) {
    out <- keep_source(out, parts[[1L]])
    attr(out, "ato_title") <- title
    return(out)
  }
  rownames(out) <- NULL
  attr(out, "ato_title") <- title
  attr(out, "ato_source") <- each("ato_source")[first]
  attr(out, "ato_licence") <- paste(unique(stats::na.omit(each("ato_licence"))), collapse = ", ")
  attr(out, "ato_publisher") <- paste(unique(stats::na.omit(each("ato_publisher"))), collapse = " and ")
  attr(out, "ato_retrieved") <- do.call(c, lapply(parts[first], attr, "ato_retrieved"))
  attr(out, "ato_sha256") <- each("ato_sha256")[first]
  attr(out, "ato_snapshot_date") <- ato_snapshot_str()
  class(out) <- unique(c("ato_tbl", class(out)))
  out
}

#' Print a table with its source
#'
#' The package's functions return data frames of class `ato_tbl`, which print
#' with where the data came from: the address of the file, its licence, when it
#' was downloaded and the start of its SHA-256 digest. In every other way they
#' are ordinary data frames. A selection of rows keeps the header; most other
#' operations drop it. A table made from several files says how many, and
#' `attr(x, "ato_source")` has all the addresses.
#'
#' @param x An `ato_tbl`.
#' @param ... Passed on to the method for data frames.
#' @return `x`, invisibly.
#' @export
#' @examples
#' ato_crosswalk("cpi")[1:3, ]
print.ato_tbl <- function(x, ...) {
  line <- function(label, value) {
    if (length(value) == 1L && !is.na(value) && nzchar(value)) {
      cat("# ", formatC(label, width = -11), value, "\n", sep = "")
    }
  }
  source <- attr(x, "ato_source")
  retrieved <- attr(x, "ato_retrieved")
  sha <- attr(x, "ato_sha256")
  if (!is.null(attr(x, "ato_title"))) {
    line("Title:", attr(x, "ato_title"))
    line("Source:", if (length(source) > 1L) paste(length(source), "files, the first", source[1L]) else source)
    line("Licence:", attr(x, "ato_licence"))
    line("Retrieved:", if (!is.null(retrieved)) paste(unique(format(range(retrieved), "%Y-%m-%d")), collapse = " to "))
    line("Snapshot:", attr(x, "ato_snapshot_date"))
    line("SHA-256:", if (length(sha) == 1L && !is.na(sha)) paste0(substr(sha, 1L, 16L), "..."))
    line("Size:", sprintf("%s rows, %d columns", format(nrow(x), big.mark = ","), ncol(x)))
    cat("\n")
  }
  y <- x
  class(y) <- setdiff(class(y), "ato_tbl")
  print(y, ...)
  invisible(x)
}

# --- Tables that come with the package ---------------------------------------

# Where each one came from and when it was built. Written by data-raw/, never
# by hand.
bundled_path <- function(name) {
  path <- system.file("extdata", name, package = "ato")
  if (!nzchar(path)) {
    cli::cli_abort("The package's {.file {name}} is missing. Reinstall {.pkg ato}.", call = NULL)
  }
  path
}

bundled_read <- function(name) {
  utils::read.csv(bundled_path(name), colClasses = "character", check.names = FALSE,
                  na.strings = "", encoding = "UTF-8")
}

bundled_tbl <- function(df, name) {
  about <- bundled_read("sources.csv")
  about <- about[about$file == name, ]
  new_ato_tbl(df, list(url = about$url, licence = about$licence, publisher = about$publisher,
                       retrieved = as.Date(about$built), sha256 = about$sha256), about$title)
}
