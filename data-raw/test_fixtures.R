# Cuts the small workbooks in tests/testthat/fixtures out of the ATO's own
# files, so that the tests meet its real headings, footnotes and merged cells
# without downloading anything.
#
#   Rscript data-raw/test_fixtures.R <folder>
#
# <folder> holds raw/<dataset>/<number>__<file name>, the files as downloaded,
# pages/<dataset>.html, the page of each dataset, and urls.tsv, with the dataset,
# number, file name and address of each file.
# Needs the openxlsx package.

from <- commandArgs(TRUE)[1L]
to <- "tests/testthat/fixtures"
unlink(to, recursive = TRUE)
dir.create(to, recursive = TRUE)

files <- utils::read.delim(file.path(from, "urls.tsv"), header = FALSE, quote = "", colClasses = "character",
                           col.names = c("dataset", "number", "file", "url"))
con <- gzfile(file.path(to, "files.csv.gz"), "w")
utils::write.csv(files[grepl("^taxation-statistics-20(1[1-9]|2)|^corporate-transparency$", files$dataset), c("dataset", "url")],
                 con, row.names = FALSE)
close(con)

# One workbook: of each sheet in `sheets`, the first `top` rows and those with
# a cell that matches `rows` (at most `most` of them), and the first `left`
# columns and those whose heading matches `cols`.
cut_book <- function(dataset, pattern, sheets = NULL, top = 14L, rows = NULL, most = 40L, left = 8L, cols = NULL) {
  hit <- files[files$dataset == dataset & grepl(pattern, files$file, ignore.case = TRUE), ]
  stopifnot(nrow(hit) == 1L)
  path <- file.path(from, "raw", dataset, sprintf("%03d__%s", as.integer(hit$number), hit$file))
  book <- openxlsx::createWorkbook()
  for (sheet in intersect(readxl::excel_sheets(path), if (is.null(sheets)) readxl::excel_sheets(path) else sheets)) {
    x <- suppressMessages(readxl::read_excel(path, sheet, col_names = FALSE, col_types = "text", .name_repair = "minimal", trim_ws = FALSE))
    x <- as.matrix(as.data.frame(x))
    openxlsx::addWorksheet(book, sheet)
    if (length(x) == 0L) next
    keep_row <- seq_len(nrow(x)) <= top
    if (!is.null(rows)) {
      hits <- which(!keep_row & apply(x, 1L, function(r) any(grepl(rows, r, perl = TRUE))))
      keep_row[utils::head(hits, most)] <- TRUE
    }
    keep_col <- seq_len(ncol(x)) <= left
    if (!is.null(cols)) keep_col <- keep_col | apply(x[seq_len(min(8L, nrow(x))), , drop = FALSE], 2L, function(r) any(grepl(cols, r, perl = TRUE)))
    x <- x[keep_row, keep_col, drop = FALSE]
    # Numbers go in as numbers, as they are in the ATO's files, except codes.
    for (j in seq_len(ncol(x))) {
      number <- suppressWarnings(as.numeric(x[, j]))
      code <- grepl("^0[0-9]", x[, j])
      for (i in which(!is.na(x[, j]))) {
        value <- if (is.na(number[i]) || code[i]) x[i, j] else number[i]
        openxlsx::writeData(book, sheet, value, startCol = j, startRow = i, colNames = FALSE)
      }
    }
  }
  # Some names are too long for a package.
  out <- file.path(to, paste0(cli::hash_md5(hit$url), ".xlsx"))
  openxlsx::saveWorkbook(book, out, overwrite = TRUE)
  cat(sprintf("%-75s %6.1f kB\n", hit$file, file.size(out) / 1024))
}

ts <- "taxation-statistics-2023-24"
cut_book(ts, "individual01", rows = "^(Net tax|Taxable income or loss|Medicare levy)", cols = "^20(2[0-3])", left = 3L)
cut_book(ts, "individual06", rows = "^(0800|800|2000)$", most = 400L, cols = "^Net tax", left = 6L)
cut_book(ts, "individual14", rows = "^[0-9]* ?Economist|^0000", cols = "^Net tax", left = 5L)
cut_book(ts, "company01", rows = "^(Net tax|Total income)$", cols = "^20(2[0-3])", left = 3L)
cut_book(ts, "company04", rows = "Coal Mining", cols = "^Net tax", left = 6L)
cut_book(ts, "company05", rows = "^2023.24$", most = 10L, cols = "^Net tax", left = 6L)
cut_book("taxation-statistics-2013-14", "company4", rows = "Total$", cols = "^Net tax", left = 6L)
# The one release with a workbook of its own for postcodes, and the one that has
# addresses abroad twice.
cut_book("taxation-statistics-2011-12", "individual06aselected", rows = "^(0800|800)$", cols = "^Net tax", left = 6L)
# The one whose sheets are named in words.
cut_book("taxation-statistics-2012-13", "individual06", rows = "^NT$", most = 100L, cols = "^Net tax", left = 6L, top = 6L)
cut_book("taxation-statistics-2014-15", "individual06.*xlsx", rows = "^(NA|Overseas or unknown)$", cols = "^Net tax", left = 6L, top = 6L)
# Tables whose headings the ATO has worded in more than one way.
cut_book("taxation-statistics-2014-15", "company06.*xlsx", left = 7L, top = 8L)
cut_book("taxation-statistics-2017-18", "company02", left = 6L, top = 8L)
cut_book("corporate-transparency", "2023-24", rows = "^BHP GROUP LIMITED$", left = 8L)
# Income tax and petroleum tax on one sheet.
cut_book("corporate-transparency", "2015-16", rows = "PRRT|^WOODSIDE|^Name$|^Entity Name$|^ESSO", left = 8L)

# The start of a dataset's page, with its first two files.
page <- paste(readLines(file.path(from, "pages", paste0(ts, ".html")), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
parts <- strsplit(page, "<li class=\"resource-item\"", fixed = TRUE)[[1L]]
title <- regmatches(page, regexpr("<title>.*?</title>", page, perl = TRUE))
writeLines(c("<!DOCTYPE html><html><head>", title, "</head><body><ul>", paste0("<li class=\"resource-item\"", parts[2:3]), "</ul></body></html>"),
           file.path(to, "page.html"), useBytes = TRUE)
