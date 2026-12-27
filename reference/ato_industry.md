# Businesses by industry

Companies, and individuals with a business, by industry.

## Usage

``` r
ato_industry(
  year = "latest",
  entity = c("company", "individual", "all"),
  anzsic = NULL
)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. Give several for a
  panel.

- entity:

  `"company"` (the default), `"individual"` or `"all"`.

- anzsic:

  Text to look for in the names of industries.

## Value

A data frame. Columns that end in `_no` are counts and the others are
Australian dollars of the year. For `"all"` the first columns are
`year`, `entity` and `broad_industry`, and `entities_no` is the number
of companies or people.

## Details

For companies this is the ATO's table by industry group. For individuals
the ATO's table goes only as far as the broad industry, and by sex and
state. It covers people with a business, not all workers in an industry.
Releases up to 2018-19 also have everyone else, as
`"X. Other individuals"`, or in 2012-13 within `"U. Other"`: leave those
out to compare years.

With `entity = "all"` both are added up to broad industries and stacked,
with the columns that they share: a sole trader's tax return and a
company's have few items in common. Partnerships and trusts are not
included.

## See also

Other companies:
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md),
[`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md),
[`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md),
[`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md),
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md),
[`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(head(ato_industry("2023-24", "company", "manufacturing")))
#> Waiting 3s for retry backoff ■■■■■■■■■■                      
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■            
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
