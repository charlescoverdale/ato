# Builds inst/extdata/postcodes.csv and inst/extdata/industries.csv from the
# ATO's own tables, and inst/extdata/occupations.csv.
#
# Run from the package root with the package loaded:
#   Rscript -e 'devtools::load_all(); source("data-raw/classifications.R")'

release <- "2023-24"

# Table 6B has one row per postcode, with the state and the Statistical Area
# Level 4 that the ATO puts it in. Rows such as "NSW other" are not postcodes.
p <- as.data.frame(ato_individuals_postcode(release))
p <- p[grepl("^[0-9]{4}$", p$postcode), c("postcode", "state", "sa4")]
stopifnot(!anyDuplicated(p$postcode), nrow(p) > 2500L, !anyNA(p), "0800" %in% p$postcode)
write.csv(p[order(p$postcode), ], "inst/extdata/postcodes.csv", row.names = FALSE, quote = FALSE)

# Company Table 4B has one row per industry code: the five digits are an
# ANZSIC 2006 class and a digit of the ATO's own, the first three the group.
i <- as.data.frame(ato_companies(release, table = "sub_industry"))
i <- i[!is.na(i$industry_code), c("industry_code", "business_description", "fine_industry", "broad_industry")]
i$division <- substr(i$broad_industry, 1L, 1L)
i$division_name <- sub("^[A-Z]\\. ", "", i$broad_industry)
i$group <- substr(i$fine_industry, 1L, 3L)
i$group_name <- sub("^[0-9]{3} ", "", i$fine_industry)
i <- i[i$division != "Z", c("industry_code", "business_description", "group", "group_name", "division", "division_name")]
names(i)[2L] <- "industry"
stopifnot(!anyDuplicated(i$industry_code), all(substr(i$industry_code, 1L, 3L) == i$group), !anyNA(i),
          setequal(i$division, LETTERS[1:19]))
write.csv(i[order(i$industry_code), ], "inst/extdata/industries.csv", row.names = FALSE)
