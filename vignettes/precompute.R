# Build README.md and the guide, which use the ATO's files.
#
# R CMD check and GitHub cannot depend on data.gov.au, so these are knitted here
# and the results are committed. Run from the package's folder:
#
#   Rscript vignettes/precompute.R
#
# README.Rmd becomes README.md, with charts in man/figures/, and
# vignettes/several-years.Rmd.orig the .Rmd of the same name, with charts in
# vignettes/figures/. Commit them all.

if (!file.exists("DESCRIPTION")) stop("Run from the package's folder.")

pkgload::load_all(quiet = TRUE)
# A page must not be built from code that fails.
knitr::opts_chunk$set(error = FALSE)

message("Knitting README.Rmd")
readme <- knitr::knit("README.Rmd", output = "README.md", quiet = TRUE, envir = new.env())
text <- readLines(readme)
text <- text[-seq_len(which(text == "---")[2])]
writeLines(text[cumsum(nzchar(text)) > 0], readme)

message("Knitting the guide")
old <- setwd("vignettes")
knitr::knit("several-years.Rmd.orig", output = "several-years.Rmd", quiet = TRUE, envir = new.env())
setwd(old)
