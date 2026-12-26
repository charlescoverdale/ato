# Fringe benefits tax

Fringe benefits tax returns of employers. The tax has its own year, from
1 April to 31 March: 2023-24 is the year to 31 March 2024.

## Usage

``` r
ato_fbt(
  year = "latest",
  table = c("overview", "industry", "size"),
  history = FALSE
)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Year, such as `"2023-24"`, or `"latest"`. A number is the year it
  starts in. Give several for a panel.

- table:

  `"overview"` (the default) for all items by year, `"industry"` for
  items by industry and taxable status, or `"size"` by range of tax
  payable.

- history:

  `TRUE` for every year in the release named `year`. Only for
  `"overview"`.

## Value

A data frame. `"overview"` has one row per item: see
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
for the columns. The others have one row per group, with counts in
columns that end in `_no` and amounts in Australian dollars of the year.
In `"industry"` the employers with no tax to pay are one row for all
industries, and Australian Government departments are another.

## References

Commonwealth of Australia. *Fringe Benefits Tax Assessment Act 1986*;
*Treasury Laws Amendment (Electric Car Discount) Act 2022*, which
exempts some electric cars from 1 July 2022.

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
[`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
[`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(head(ato_fbt("2023-24")))
#> Waiting 4s for retry backoff ■■■■■■■■                        
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■        
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
