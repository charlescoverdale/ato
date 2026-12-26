# Writes inst/extdata/sources.csv: where each bundled table came from, when it
# was built and its checksum. Run it last, after any of the other scripts:
#   Rscript data-raw/sources.R
#
# `built` changes only for a file that has changed.

taxstats <- "https://data.gov.au/data/dataset/taxation-statistics-2023-24"
about <- data.frame(
  file = c("postcodes.csv", "industries.csv", "occupations.csv", "abs_cpi_annual.csv", "abs_erp_annual.csv", "budget_reference_totals.csv"),
  title = c("Postcodes with their state and Statistical Area Level 4, from Individuals Table 6B, 2023-24",
            "Business industry codes and the ANZSIC 2006 groups and divisions they belong to, from Companies Table 4B, 2023-24",
            "Major groups of the Australian and New Zealand Standard Classification of Occupations",
            "Consumer price index, all groups, eight capital cities, average of the four quarters, 2011-12 = 100",
            "Estimated resident population of Australia at 30 June, thousands",
            "Tax receipts, cash, from the Final Budget Outcomes 2019-20 to 2025-26"),
  url = c(taxstats, taxstats,
          "https://www.abs.gov.au/statistics/classifications/anzsco-australian-and-new-zealand-standard-classification-occupations",
          "https://data.api.abs.gov.au/rest/data/ABS,CPI,2.0.0/1.10001.10.50.Q",
          "https://data.api.abs.gov.au/rest/data/ABS,ERP_Q,1.0.0/1.3.TOT.AUS.Q",
          "https://archive.budget.gov.au"),
  # The Final Budget Outcomes changed licence with the one for 2023-24.
  licence = c("CC BY 2.5 AU", "CC BY 2.5 AU", "CC BY 4.0", "CC BY 4.0", "CC BY 4.0", "CC BY 3.0 AU up to 2022-23, then CC BY 4.0"),
  publisher = c("Australian Taxation Office", "Australian Taxation Office", rep("Australian Bureau of Statistics", 3L), "The Treasury")
)
path <- file.path("inst/extdata", about$file)
stopifnot(file.exists(path), setequal(about$file, setdiff(list.files("inst/extdata"), "sources.csv")))
about$sha256 <- vapply(path, cli::hash_file_sha256, "", USE.NAMES = FALSE)
old <- tryCatch(utils::read.csv("inst/extdata/sources.csv", colClasses = "character"), error = function(e) NULL)
same <- match(paste(about$file, about$sha256), paste(old$file, old$sha256))
about$built <- ifelse(is.na(same), format(Sys.Date()), old$built[same])
write.csv(about[c("file", "title", "url", "licence", "publisher", "built", "sha256")], "inst/extdata/sources.csv", row.names = FALSE)
