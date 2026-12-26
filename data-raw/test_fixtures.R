# Cuts the small workbooks in tests/testthat/fixtures out of the ATO's own
# files, so that the tests meet its real headings, footnotes and merged cells
# without downloading anything.
#
#   Rscript data-raw/test_fixtures.R <folder>
#
# <folder> holds raw/<dataset>/<number>__<file name>, the files as downloaded,
# and urls.tsv, with the dataset, number, file name and address of each.
# <folder>/teis/2026.xlsx is the workbook of the Treasury's statement for
# 2026-27.
# Needs the openxlsx package.

from <- commandArgs(TRUE)[1L]
to <- "tests/testthat/fixtures"
unlink(to, recursive = TRUE)
dir.create(to, recursive = TRUE)

files <- utils::read.delim(file.path(from, "urls.tsv"), header = FALSE, quote = "", colClasses = "character",
                           col.names = c("dataset", "number", "file", "url"))
con <- gzfile(file.path(to, "files.csv.gz"), "w")
utils::write.csv(files[c("dataset", "url")], con, row.names = FALSE)
close(con)

# One workbook: of each sheet in `sheets`, the first `top` rows and those with
# a cell that matches `rows` (at most `most` of them), and the first `left`
# columns and those whose heading matches `cols`.
cut_book <- function(dataset, pattern, sheets = NULL, top = 14L, rows = NULL, most = 40L, left = 8L, cols = NULL, which = 1L) {
  hit <- files[files$dataset == dataset & grepl(pattern, files$file, ignore.case = TRUE), ][which, ]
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
cut_book(ts, "individual05", rows = "^z\\. |^Z\\. ", cols = "^Net tax", left = 6L)
cut_book(ts, "individual06", rows = "^(0800|800|2000)$", most = 400L, cols = "^Net tax", left = 6L)
cut_book(ts, "individual14", rows = "^Economists|^0000", cols = "^Net tax", left = 5L)
cut_book(ts, "company01", rows = "^(Net tax|Total income)$", cols = "^20(2[0-3])", left = 3L)
cut_book(ts, "company04", rows = "Coal Mining", cols = "^Net tax", left = 6L)
cut_book(ts, "company05", rows = "^2023.24$", most = 10L, cols = "^Net tax", left = 6L)
cut_book(ts, "gst01", top = 40L, cols = "^20(2[2-4])", left = 2L)
cut_book(ts, "gst04", rows = "^[Zz]\\. ", left = 8L)
cut_book(ts, "gst05|prrt", top = 40L, cols = "^20(2[2-4])", left = 2L)
cut_book(ts, "fbt02", rows = "^All Industries|^Australian Gov", left = 8L)
cut_book(ts, "payg01", rows = "^2023.24$", most = 10L, left = 8L)
cut_book(ts, "charities03|giftrecip", left = 8L)
cut_book("taxation-statistics-2011-12", "individual05", cols = "^Net tax", left = 6L)
cut_book("taxation-statistics-2013-14", "company4", rows = "Total$", cols = "^Net tax", left = 6L)
cut_book("taxation-statistics-2013-14", "individual05", rows = "Other", cols = "^Net tax", left = 6L)
# Tables whose headings the ATO has worded in more than one way.
cut_book("taxation-statistics-2014-15", "company06.*xlsx", left = 7L, top = 8L)
cut_book("taxation-statistics-2017-18", "company02", left = 6L, top = 8L)
cut_book("taxation-statistics-2017-18", "excise04ftc", rows = "^2017.18$", most = 6L, left = 6L, top = 6L)
cut_book("taxation-statistics-2016-17", "activitystatementratios5", left = 8L, top = 8L)
cut_book("taxation-statistics-2017-18", "payg01", rows = "^2017.18$", most = 6L, left = 8L, top = 6L)
cut_book("taxation-statistics-2017-18", "charities02", left = 6L, top = 8L)
cut_book("taxation-statistics-2011-12", "charities2", left = 6L, top = 12L)
cut_book("taxation-statistics-2012-13", "fbt3", left = 5L, top = 8L)
cut_book("taxation-statistics-2018-19", "fbt03", left = 5L, top = 8L)
cut_book("excise-data", "beer", c("Full Tariff Description", "2026-27", "2023-24", "2014-15 "), top = 60L, left = 12L)
cut_book("excise-data", "excise-rates", top = 12L, rows = "^(1005|1010)$", left = 9L)
cut_book("excise-data", "ftc-rates", top = 12L, left = 8L)
cut_book("corporate-transparency", "2023-24", rows = "^BHP GROUP LIMITED$", left = 8L)
for (i in 1:3) cut_book("research-and-development-tax-incentive", "report", rows = "^COCHLEAR|^AE CAPITAL", left = 8L, which = i)
cut_book("small-business-benchmarks", "2015-16", rows = "^Coffee shops", left = 40L, top = 8L)
cut_book("small-business-benchmarks", "2022-23", rows = "^Coffee shops", left = 40L, top = 8L)
cut_book("higher-education-loan-program-help", "^help", top = 22L, rows = "2024.{1,3}25", most = 12L, left = 50L)
cut_book("australian-tax-gaps", "gaps", top = 10L, left = 30L)
cut_book("international-related-party-dealings-2023-24", "table_1", top = 20L, left = 12L)

# The Treasury's statement: the first sheet only.
teis <- suppressMessages(readxl::read_excel(file.path(from, "teis", "2026.xlsx"), 1L, col_names = FALSE, col_types = "text", .name_repair = "minimal"))
teis <- teis[c(1:12, which(teis[[1L]] %in% c("C2", "C4", "E6"))), ]
openxlsx::write.xlsx(teis, file.path(to, "teis-2026-27.xlsx"), sheetName = "Revenue forgone estimates", colNames = FALSE)
