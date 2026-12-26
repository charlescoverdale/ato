# Amounts per head of population

Divides each amount by the estimated resident population at 30 June, the
last day of the financial year. That counts everybody, children
included, not just taxpayers.

## Usage

``` r
ato_per_capita(x, year, erp = NULL)
```

## Arguments

- x:

  Totals.

- year:

  The income year of each total, such as `"2022-23"`, or one year for
  all of them.

- erp:

  Your own population: a data frame with the columns `financial_year`
  and `erp_june_australia_thousands`. `NULL` (the default) uses the
  package's. See
  [`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md).

## Value

A numeric vector, in the units of `x` per person. A total from a year
without a population is `NA`, with a warning.

## References

Australian Bureau of Statistics (quarterly). *National, State and
Territory Population*. Catalogue 3101.0.

## See also

Other helpers:
[`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md),
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md),
[`ato_harmonise()`](https://charlescoverdale.github.io/ato/reference/ato_harmonise.md),
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md),
[`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md)

## Examples

``` r
# Income tax and other withholding per person in 2022-23
ato_per_capita(296.658e9, "2022-23")
#> [1] 11127.46
```
