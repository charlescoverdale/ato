# Reference tables: postcodes, industries, prices, population and the budget

These come with the package, so they need no download. Printing one
shows where it came from and when it was made.

## Usage

``` r
ato_crosswalk(name = c("anzsic", "anzsco", "postcode", "cpi", "erp", "budget"))
```

## Source

Australian Taxation Office, Taxation Statistics 2023-24 (postcodes and
industries); Australian Bureau of Statistics (occupations, prices and
population); the Treasury, Final Budget Outcome (receipts).

## Arguments

- name:

  Which table: see above.

## Value

A data frame.

## Details

- `"postcode"`:

  Every postcode in the ATO's table for 2023-24, with its `state` and
  `sa4` (Statistical Area Level 4). Where a postcode spans several areas
  the ATO puts it in the one with most of it. Postcodes with few
  taxpayers are not in the table.

- `"anzsic"`:

  The industry codes used on tax returns: the five-digit `industry_code`
  and its name `industry`, and the `group` (three digits) and `division`
  (a letter) it belongs to in the Australian and New Zealand Standard
  Industrial Classification (ANZSIC) 2006.

- `"anzsco"`:

  The eight major groups of the Australian and New Zealand Standard
  Classification of Occupations (ANZSCO). They are the first digit of
  the ATO's occupation codes. The groups are the same in the editions of
  2013, 2021 and 2022; codes within them changed.

- `"cpi"`:

  The consumer price index by financial year: the mean of the four
  quarters, all groups, eight capital cities, with 2011-12 as 100.
  `base_2011_12` is the same with 2011-12 as 1.

- `"erp"`:

  Estimated resident population at 30 June, the last day of the
  financial year, in thousands.

- `"budget"`:

  Tax receipts from the Final Budget Outcome of each year from 2019-20,
  in billions of Australian dollars, with the table each came from.
  [`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md)
  uses it.

## See also

Other helpers:
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md),
[`ato_harmonise()`](https://charlescoverdale.github.io/ato/reference/ato_harmonise.md),
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md),
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md),
[`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md)

## Examples

``` r
pc <- ato_crosswalk("postcode")
pc[pc$postcode %in% c("0800", "3000"), ]
#> # Title:     Postcodes with their state and Statistical Area Level 4, from Individuals Table 6B, 2023-24
#> # Source:    https://data.gov.au/data/dataset/taxation-statistics-2023-24
#> # Licence:   CC BY 2.5 AU
#> # Retrieved: 2026-12-26
#> # SHA-256:   aa58053fef5e460d...
#> # Size:      2 rows, 3 columns
#> 
#>     postcode state               sa4
#> 1       0800    NT            Darwin
#> 694     3000   VIC Melbourne - Inner
tail(ato_crosswalk("cpi"))
#> # Title:     Consumer price index, all groups, eight capital cities, average of the four quarters, 2011-12 = 100
#> # Source:    https://data.api.abs.gov.au/rest/data/ABS,CPI,2.0.0/1.10001.10.50.Q
#> # Licence:   CC BY 4.0
#> # Retrieved: 2026-10-31
#> # SHA-256:   07a067819acc1613...
#> # Size:      6 rows, 3 columns
#> 
#>    financial_year cpi_all_groups_australia base_2011_12
#> 27        2020-21                    117.5        1.175
#> 28        2021-22                    122.8        1.228
#> 29        2022-23                    131.4        1.314
#> 30        2023-24                    136.9        1.369
#> 31        2024-25                    140.2        1.402
#> 32        2025-26                    145.4        1.454
```
