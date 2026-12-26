# Build README.md and the guides, which use the ATO's files.
#
# R CMD check and GitHub cannot depend on data.gov.au, so these are knitted here
# and the results are committed. Run from the package's folder:
#
#   Rscript vignettes/precompute.R
#
# README.Rmd becomes README.md, and each vignettes/*.Rmd.orig the .Rmd of the
# same name, with charts in vignettes/figures/. Commit them all.
#
# While data.gov.au is down, set ATO_BASE_URL to
# https://web.archive.org/web/2026id_/https://data.gov.au. ATO_CACHE_DIR is a
# folder of files already downloaded.

if (!file.exists("DESCRIPTION")) stop("Run from the package's folder.")

pkgload::load_all(quiet = TRUE)
if (nzchar(Sys.getenv("ATO_BASE_URL"))) options(ato.base_url = Sys.getenv("ATO_BASE_URL"))
if (nzchar(Sys.getenv("ATO_CACHE_DIR"))) options(ato.cache_dir = normalizePath(Sys.getenv("ATO_CACHE_DIR")))
# A page must not be built from code that fails.
knitr::opts_chunk$set(error = FALSE)

message("Knitting README.Rmd")
readme <- knitr::knit("README.Rmd", output = "README.md", quiet = TRUE)
text <- readLines(readme)
text <- text[-seq_len(which(text == "---")[2])]
writeLines(text[cumsum(nzchar(text)) > 0], readme)

old <- setwd("vignettes")
for (orig in list.files(pattern = "\\.Rmd\\.orig$")) {
  message("Knitting ", orig)
  knitr::knit(orig, output = sub("\\.orig$", "", orig), quiet = TRUE)
}
setwd(old)
