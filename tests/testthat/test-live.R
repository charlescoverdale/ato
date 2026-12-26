# The real site, against figures the ATO has published. Off CRAN only, and
# skipped while data.gov.au does not answer. To read the Internet Archive's
# copies instead, set the environment variable ATO_TEST_BASE_URL to
# https://web.archive.org/web/2026id_/https://data.gov.au

local_live <- function(env = parent.frame()) {
  skip_on_cran()
  skip_if_offline("data.gov.au")
  local_empty_cache(env)
  base <- Sys.getenv("ATO_TEST_BASE_URL")
  if (nzchar(base)) local_options_free(list(ato.base_url = base), env)
  tryCatch(ato_dataset("taxation-statistics-2023-24"), ato_unavailable = function(e) skip("data.gov.au does not answer"))
}

test_that("people and companies in 2023-24 add up to the ATO's totals", {
  local_live()
  people <- quiet(ato_individuals_state("2023-24"))
  expect_equal(sum(people$individuals_no), 16584287)
  expect_equal(sum(people$net_tax), 329513865188, tolerance = 1e-9)
  companies <- quiet(ato_companies("2023-24"))
  expect_equal(sum(companies$companies_no), 1317013)
  expect_equal(sum(companies$net_tax), 144581584420, tolerance = 1e-9)
})

test_that("the newest release is at least 2023-24", {
  local_live()
  x <- quiet(ato_companies("latest", "snapshot"))
  expect_gte(unique(x$year), "2023-24")
})
