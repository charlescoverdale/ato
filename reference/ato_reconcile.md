# Compare a total with the Commonwealth's budget

Sets a total from the ATO's tables beside the tax receipts in the Final
Budget Outcome of the same year. It catches a sum over the wrong rows,
or millions taken for dollars. It is not a test of accuracy, because the
two measure different things:

## Usage

``` r
ato_reconcile(value, year, measure, sum_column = NULL, tolerance = 0.1)
```

## Arguments

- value:

  A total in Australian dollars, or a data frame to add up.

- year:

  Income year, such as `"2022-23"`.

- measure:

  Which receipts: one of the codes in the column `measure` of
  `ato_crosswalk("budget")`, such as `"individuals_income_tax_net"`,
  `"company_tax_net"`, `"superannuation_fund_taxes"`,
  `"fringe_benefits_tax"`, `"gst_net"` or `"taxation_receipts"`.

- sum_column:

  The column to add up, if `value` is a data frame. Not needed if it has
  only one column of numbers.

- tolerance:

  Warn if the difference is a larger share of the budget's figure than
  this. The default, 0.1, is 10 per cent.

## Value

A data frame with one row: `measure`, `year`, `value_aud`,
`reference_aud`, `diff_aud`, `pct_diff` (the difference as a share of
the budget's figure: 0.05 is 5 per cent), `definition` (what the
budget's figure covers) and `source`.

## Details

- The ATO's tables have the tax assessed on the income of a year. The
  budget has the cash received in that year, much of it on the income of
  another.

- The ATO counts the returns processed by 16 months after the year ends,
  and adds later ones in the next two releases. See
  [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md).

- The budget's line for individuals includes other withholding taxes.

In the release for 2023-24, for the years from 2019-20, the net tax of
individuals was between 0.6 per cent below and 8.1 per cent above the
budget's figure, and that of companies between 6.1 per cent below and
10.3 per cent above. For superannuation funds the ATO's figure was more
than twice the budget's in four of the five years.

## References

The Treasury (annual). *Final Budget Outcome*. Commonwealth of
Australia. <https://archive.budget.gov.au>

## See also

Other helpers:
[`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md),
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md),
[`ato_harmonise()`](https://charlescoverdale.github.io/ato/reference/ato_harmonise.md),
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md),
[`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md)

## Examples

``` r
# Net tax of individuals in Taxation Statistics 2023-24, Table 1
ato_reconcile(329513865188, "2023-24", "individuals_income_tax_net")
#>                      measure    year    value_aud reference_aud    diff_aud
#> 1 individuals_income_tax_net 2023-24 329513865188   3.31513e+11 -1999134812
#>       pct_diff
#> 1 -0.006030336
#>                                                                       definition
#> 1 Gross income tax withholding plus gross other individuals, less refunds (cash)
#>                                                                    source
#> 1 Final Budget Outcome 2023-24, Table 1.3 (cash receipts), Outcome column
```
