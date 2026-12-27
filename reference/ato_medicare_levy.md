# Medicare levy and surcharge

The levy of 2 per cent on most taxable incomes, and the surcharge on
people with higher incomes and no private hospital cover. By sex,
taxable status, age, taxable income and tax bracket, from the ATO's
detailed table of individuals.

## Usage

``` r
ato_medicare_levy(
  year = "latest",
  component = c("levy", "surcharge", "total"),
  detail = FALSE
)
```

## Source

Australian Taxation Office, Taxation Statistics, Individuals, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. A number is the year
  it starts in. Give several for a panel.

- component:

  `"levy"` (the default), `"surcharge"`, or `"total"` for both added up
  by the ATO.

- detail:

  `TRUE` for every group. `FALSE` (the default) adds up to one row per
  range of taxable income.

## Value

A data frame with one row per group: the columns that define it,
`individuals_no` (everybody in the group), and the number of people who
pay the levy or surcharge, and its amount in Australian dollars of the
year.

## References

Commonwealth of Australia. *Medicare Levy Act 1986*; *A New Tax System
(Medicare Levy Surcharge – Fringe Benefits) Act 1999*.

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
[`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
[`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(ato_medicare_levy("2023-24", component = "surcharge"))
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■                 
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■                   
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
