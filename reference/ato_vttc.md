# Companies' own tax reports under the voluntary code

A list of the reports that companies have published under the Voluntary
Tax Transparency Code, with links. It has no tax figures: those are in
the reports. For figures see
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md).

## Usage

``` r
ato_vttc(year = "latest")
```

## Source

Australian Taxation Office, Voluntary Tax Transparency Code, on
[data.gov.au](https://data.gov.au/data/dataset/voluntary-tax-transparency-code).

## Arguments

- year:

  Income year in which the company's year ends, such as `"2023-24"`: any
  date from 1 July 2023 to 30 June 2024. `"latest"` (the default) gives
  the whole list. Give several years for more.

## Value

A data frame with one row per company and year: `name`, `abn`,
`business_size`, `year_ending` (a date), `parent_origin` (Australia or
foreign), `disclosure` (which parts of the code the report covers),
`last_updated`, `first_notified` and `report` (the text the company
gave: usually an address, sometimes only the name of a file).

## Details

Companies report on their own income years, which can end in any month.

## See also

Other companies:
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md),
[`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md),
[`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md),
[`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md),
[`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md),
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(head(ato_vttc("2023-24")[, c("name", "year_ending", "report")]))
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■                  
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■    
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "voluntary-tax-transparency-code".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
