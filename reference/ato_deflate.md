# Convert amounts to the prices of one year

Multiplies each amount by the price index of the base year over that of
its own year. The ATO's amounts are all in the dollars of their own
year.

## Usage

``` r
ato_deflate(x, year, base = "2022-23", cpi = NULL)
```

## Source

Australian Bureau of Statistics, Consumer Price Index, Australia,
licensed under CC BY 4.0. Downloaded on 31 October 2026.

## Arguments

- x:

  Amounts, as numbers.

- year:

  The income year of each amount, such as `"2017-18"`, or one year for
  all of them. A number is the year it starts in.

- base:

  The year whose prices to use, such as `"2024-25"`.

- cpi:

  Your own index: a data frame with the columns `financial_year` (such
  as `"2017-18"`) and `cpi_all_groups_australia`, whatever the index is.
  `NULL` (the default) uses the package's.

## Value

A numeric vector. An amount from a year without an index is `NA`, with a
warning.

## Details

The index comes with the package, so this needs no internet. It is the
consumer price index of the Australian Bureau of Statistics (all groups,
eight capital cities), as the mean of the four quarters of each
financial year, with 2011-12 as 100, from 1994-95 to 2025-26. It has one
decimal, so a converted amount can be out by about 0.1 per cent. It
measures what households buy. For another index, such as the GDP
deflator or wages, give your own as `cpi`. To see the index:
`read.csv(system.file("extdata", "abs_cpi_annual.csv", package = "ato"))`.

## See also

Other prices and population:
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md)

## Examples

``` r
# AUD 100 of 2012-13 and of 2017-18, in prices of 2022-23
ato_deflate(c(100, 100), c("2012-13", "2017-18"), base = "2022-23")
#> [1] 128.5714 117.0080
```
