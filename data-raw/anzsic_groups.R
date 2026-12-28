# Builds inst/extdata/anzsic_groups.csv, the three-digit groups of the industry
# classification ANZSIC 2006 with their divisions, from the ATO's own table.
#
# Run from the package's folder with the package loaded:
#   Rscript -e 'pkgload::load_all(); source("data-raw/anzsic_groups.R")'

# Company Table 4B has one row per business activity, with its group and
# division. Rows such as "Other" are not groups.
x <- unique(ato_companies("2023-24", "sub_industry")[c("fine_industry", "broad_industry")])
x <- x[grepl("^[0-9]{3} ", x$fine_industry), ]
x <- data.frame(group = substr(x$fine_industry, 1L, 3L), group_name = substring(x$fine_industry, 5L), division = substr(x$broad_industry, 1L, 1L))
# Not in the table of 2023-24, which joins them to others.
x <- rbind(x, data.frame(group = c("633", "755"), group_name = c("Superannuation Funds", "Government Representation"), division = c("K", "O")))
x <- x[order(x$group), ]
stopifnot(!anyDuplicated(x$group), !anyNA(x), setequal(x$division, LETTERS[1:19]))
write.csv(x, "inst/extdata/anzsic_groups.csv", row.names = FALSE)
