# Dealings with related parties abroad

What Australian companies, trusts and partnerships pay to and receive
from related parties abroad, from their International Dealings
Schedules. Banks are not included.

## Usage

``` r
ato_irpd(year = "latest", table = c("types", "countries"), history = FALSE)
```

## Source

Australian Taxation Office, International related party dealings, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. A number is the year
  it starts in. The first with a release is 2019-20. Give several for a
  panel, each from its own release.

- table:

  `"types"` (the default) for amounts by type of dealing, or
  `"countries"` for spending and revenue by country. The numbers 1 and 2
  also work.

- history:

  `TRUE` for every year in the release, not just `year`: from 2015-16 by
  type and 2016-17 by country.

## Value

A data frame. By type: one row per item, see
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
for the columns. By country: `year`, `country`, and the number and
Australian dollars of `expenditure` and `revenue`. A number under 5 is
`NA`, because the ATO keeps it back.

## Details

The ATO revises earlier years with each release, so the same year can
differ between releases.

## References

Organisation for Economic Co-operation and Development (2015). *Transfer
Pricing Documentation and Country-by-Country Reporting, Action 13: 2015
Final Report*. OECD/G20 Base Erosion and Profit Shifting Project, Paris.
[doi:10.1787/9789264241480-en](https://doi.org/10.1787/9789264241480-en)

Commonwealth of Australia. *Income Tax Assessment Act 1997*, Subdivision
815-B (transfer pricing); *Tax Laws Amendment (Combating Multinational
Tax Avoidance) Act 2015* (the multinational anti-avoidance law);
*Treasury Laws Amendment (Combating Multinational Tax Avoidance) Act
2017* (the diverted profits tax).

## See also

Other companies:
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md),
[`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md),
[`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md),
[`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md),
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md),
[`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  x <- ato_irpd("2023-24", "countries")
  head(x[order(-x$expenditure), ])
})
#> Waiting 4s for retry backoff ■■■■■■■■■                       
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■              
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset
#> "international-related-party-dealings-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
