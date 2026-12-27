# Pay as you go: tax withheld and instalments

Tax that employers and others withhold from wages and other payments,
and instalments that businesses and investors pay towards their own
income tax. By kind of entity, broad industry and, for withholding, the
size of the withholder.

## Usage

``` r
ato_payg(
  year = "latest",
  table = c("withholding", "instalments"),
  history = FALSE
)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. A number is the year
  it starts in. Give several for a panel.

- table:

  `"withholding"` (the default) or `"instalments"`.

- history:

  `TRUE` for every year in the release named `year`.

## Value

A data frame with one row per group: `year`, `entity_type`,
`broad_industry`, `withholder_type` for withholding, `clients_no` (the
number of withholders or payers), and `paygw` or `paygi`, the tax in
Australian dollars of the year.

## Details

The industry is that of the business that withholds or pays. The ATO
publishes no breakdown by state.

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md),
[`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
[`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
[`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  payg <- ato_payg("2023-24")
  tapply(payg$paygw, payg$entity_type, sum)
})
#> Waiting 4s for retry backoff ■■■■■■■■■                       
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■     
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
