# Petroleum resource rent tax

A tax of 40 per cent on the profits of offshore petroleum projects. This
gives the items of the return for all projects together. For the
companies that pay it see
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)
with `sheet = "prrt"`.

## Usage

``` r
ato_prrt(year = "latest", history = FALSE)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Year to 30 June, such as `"2023-24"`, or `"latest"`. A number is the
  year it starts in. Give several for a panel.

- history:

  `TRUE` for every year in the release named `year`. The table starts in
  1990-91.

## Value

A data frame with one row per item: see
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
for the columns.

## References

Commonwealth of Australia. *Petroleum Resource Rent Tax Assessment Act
1987*.

Callaghan, M. (2017). *Petroleum Resource Rent Tax Review: Final
Report*. The Treasury, 13 April 2017.
<https://treasury.gov.au/review/review-of-the-petroleum-resource-rent-tax/final-report>

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
[`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(ato_prrt("2023-24"))
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
