# Tax expenditures: revenue forgone through concessions

The Treasury's estimate of what each tax concession costs, from its
yearly Tax Expenditures and Insights Statement: about 300 concessions,
each for eight years, the later ones projected.

## Usage

``` r
ato_tax_expenditures(year = "latest")
```

## Source

The Treasury, *Tax Expenditures and Insights Statement*, data file,
under CC BY 4.0.

## Arguments

- year:

  The year in the title of the statement, such as `"2026-27"`, or
  `"latest"` for the newest that this version of the package knows:
  2026-27, published in December 2026. The first with a data file is
  2023-24. Give several to compare statements.

## Value

A data frame with one row per concession and year: `code` (which can
change from one statement to the next), `title`, `year` (the financial
year of the estimate), `revenue_forgone_million` (Australian dollars),
`status` and `statement`. `status` is `"estimate"`, `"nil"` (the figure
is 0), `"rounds to zero"` (also 0), `"unquantifiable"` or
`"not for publication"` (both `NA`).

## Details

The estimates compare the tax paid with what would be paid under a
benchmark that the Treasury chooses, if nobody changed what they do. So
they are not what the budget would gain from ending a concession. The
Treasury warns against adding them up without care, because concessions
overlap, and against comparing one year's statement with another's,
because the methods change. A negative figure is a rule that raises more
tax than the benchmark.

Nearly half have no figure. `status` says why, and the statement itself
gives an order of magnitude for those.

## References

The Treasury (2026). *2026-27 Tax Expenditures and Insights Statement*.
Commonwealth of Australia.
<https://treasury.gov.au/publication/p2026-831375>

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
[`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  te <- ato_tax_expenditures("2026-27")
  now <- te[te$year == "2026-27", ]
  head(now[order(-now$revenue_forgone_million), c("title", "revenue_forgone_million")])
})
#> ℹ Downloading Tax Expenditures and Insights Statement 2026-27.
#>                                                               title
#> 1821                                       Main residence exemption
#> 1285               Concessional taxation of superannuation earnings
#> 1269 Concessional taxation of employer superannuation contributions
#> 1885        Discount for capital gains accrued prior to 1 July 2027
#> 205      Exemption for National Disability Insurance Scheme amounts
#> 2493                                                           Food
#>      revenue_forgone_million
#> 1821                   75500
#> 1285                   38950
#> 1269                   33150
#> 1885                   26740
#> 205                    12860
#> 2493                   10300
options(op)
# }
```
