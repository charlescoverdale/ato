# Amounts per head of population

Divides each amount by the estimated resident population at 30 June, the
last day of the financial year. That counts everybody, children
included, not just taxpayers.

## Usage

``` r
ato_per_capita(x, year, erp = NULL)
```

## Source

Australian Bureau of Statistics, National, state and territory
population, licensed under CC BY 4.0. Downloaded on 17 December 2026.

## Arguments

- x:

  Totals, as numbers.

- year:

  The income year of each total, such as `"2022-23"`, or one year for
  all of them.

- erp:

  Your own population: a data frame with the columns `financial_year`
  and `erp_june_australia_thousands`. `NULL` (the default) uses the
  package's.

## Value

A numeric vector, in the units of `x` per person. A total from a year
without a population is `NA`, with a warning.

## Details

The population comes with the package, so this needs no internet. It
runs from 1994-95 to 2025-26. To see it:
`read.csv(system.file("extdata", "abs_erp_annual.csv", package = "ato"))`.

## See also

Other prices and population:
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)

## Examples

``` r
# The net tax of all people in 2023-24, for each resident
ato_per_capita(329513865188, "2023-24")
#> [1] 12117.15
```
