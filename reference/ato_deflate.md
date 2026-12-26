# Convert amounts to the prices of one year

Multiplies each amount by the price index of the base year over that of
its own year. The ATO's amounts are all in the dollars of their own
year.

## Usage

``` r
ato_deflate(x, year, base = "2022-23", cpi = NULL)
```

## Arguments

- x:

  Amounts.

- year:

  The income year of each amount, such as `"2017-18"`, or one year for
  all of them. A number is the year it starts in.

- base:

  The year whose prices to use.

- cpi:

  Your own index: a data frame with the columns `financial_year` and
  `cpi_all_groups_australia`, whatever the index is. `NULL` (the
  default) uses the package's.

## Value

A numeric vector. An amount from a year without an index is `NA`, with a
warning.

## Details

The index that comes with the package is the consumer price index, as
the mean of the four quarters of each financial year, to one decimal
place. See
[`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md).
It measures what households buy. For another index, such as the GDP
deflator or wages, give your own as `cpi`.

## References

Australian Bureau of Statistics (quarterly). *Consumer Price Index,
Australia*. Catalogue 6401.0.

## See also

Other helpers:
[`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md),
[`ato_harmonise()`](https://charlescoverdale.github.io/ato/reference/ato_harmonise.md),
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md),
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md),
[`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md)

## Examples

``` r
# AUD 100 of 2012-13 and of 2017-18, in prices of 2022-23
ato_deflate(c(100, 100), c("2012-13", "2017-18"), base = "2022-23")
#> [1] 128.5714 117.0080
```
