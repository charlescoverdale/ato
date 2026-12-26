# Superannuation funds

Income, deductions and tax of superannuation funds, from their tax
returns.

## Usage

``` r
ato_super_funds(
  year = "latest",
  type = c("apra", "smsf", "all"),
  history = FALSE
)
```

## Source

Australian Taxation Office, Taxation Statistics, Superannuation funds
tables 1 and 2, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
For assets, members and contributions of self-managed funds see
`ato_download("self-managed-superannuation-funds", "annual-overview")`.

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. A number is the year
  it starts in. Give several for a panel.

- type:

  `"apra"` (the default) for funds regulated by the Australian
  Prudential Regulation Authority, `"smsf"` for self-managed funds, or
  `"all"` for both, with a column that says which.

- history:

  `TRUE` for every year in the release, not just `year`: from 1989-90
  for APRA funds and 2000-01 for self-managed funds.

## Value

A data frame with one row per item and unit, in the order of the ATO's
table: see
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
for the columns. `fund_type` is there with `type = "all"`.

## References

Australian Taxation Office (annual). *Taxation Statistics*.
<https://www.ato.gov.au/about-ato/research-and-statistics/in-detail/taxation-statistics/>

Australian Prudential Regulation Authority (annual). *Annual
superannuation bulletin*. Covers the funds that APRA regulates.
<https://www.apra.gov.au/news-and-publications/annual-superannuation-bulletin>

Commonwealth of Australia. *Superannuation Industry (Supervision) Act
1993*; *Superannuation Guarantee (Administration) Act 1992*.

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
[`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  funds <- ato_super_funds("2023-24", type = "all")
  funds[grepl("contributions", funds$item, ignore.case = TRUE), ]
})
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■                 
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Waiting 3s for retry backoff ■■■■■■■■■■■                     
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
