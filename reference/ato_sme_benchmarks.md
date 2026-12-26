# Small business benchmarks

For about a hundred kinds of small business, the range that costs
usually fall in as a share of turnover. The ATO uses them to pick out
returns that look unusual.

## Usage

``` r
ato_sme_benchmarks(year = "latest")
```

## Source

Australian Taxation Office, Small business benchmarks, on
[data.gov.au](https://data.gov.au/data/dataset/small-business-benchmarks).

## Arguments

- year:

  Income year, such as `"2022-23"`, or `"latest"`. A number is the year
  it starts in. The first is 2015-16. Give several for a panel.

## Value

A data frame with one row per business type, ratio and size: `year`,
`business_type`, `ratio` (`"Total expenses"`, `"Cost of sales"` and, in
older years, `"Labour"`, `"GST-free sales"` and
`"Non-capital purchases"`), `turnover` (`"low"`, `"medium"` or
`"high"`), `turnover_range` (what that means for this business), and
`minimum` and `maximum`, the ends of the range as a share of turnover:
0.54 is 54 per cent. 2015-16 also has the `average`. Where the ATO gives
no range there is no row.

## See also

Other companies:
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md),
[`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md),
[`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md),
[`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md),
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md),
[`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  b <- ato_sme_benchmarks("2022-23")
  b[grepl("coffee", b$business_type, ignore.case = TRUE), ]
})
#> Waiting 3s for retry backoff ■■■■■■■■■■■                     
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "small-business-benchmarks".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
