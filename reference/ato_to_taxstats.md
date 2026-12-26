# Use the variable names of the ATO's sample files

The ATO also releases samples of individual tax returns without names,
one row per person. Hugh Parsonage's package taxstats has them. These
functions rename the columns of a table by group to match, or the other
way round, so that the same code can run on both.

## Usage

``` r
ato_to_taxstats(df, direction = c("to_taxstats", "from_taxstats"))

ato_schema_map()
```

## Arguments

- df:

  A data frame.

- direction:

  `"to_taxstats"` (the default), or `"from_taxstats"` to turn the sample
  file's names into this package's.

## Value

For `ato_to_taxstats()`, `df` with the new names. Other columns keep
theirs. For `ato_schema_map()`, a data frame with the pairs of names:
`ato_aggregate` and `taxstats_microdata`.

## Details

Only the names change, and the two are still different things. A column
of
[`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)
is the total of a group, and the sample has one person's amount. The
codes differ too: the sample has `Gender` as 0 for male and 1 for
female, and `age_range` as 0 (70 and over) to 11 (under 20), where the
tables have words and other age groups. The sample files have no net
tax, Medicare levy, postcode or state, only a region code, so those
columns keep their names.

## References

Parsonage, H. *taxstats*: R package of the ATO's sample files.
<https://github.com/HughParsonage/taxstats>

## See also

Other helpers:
[`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md),
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md),
[`ato_harmonise()`](https://charlescoverdale.github.io/ato/reference/ato_harmonise.md),
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md),
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md)

## Examples

``` r
ato_to_taxstats(data.frame(postcode = "2000", salary_or_wages = 1e6, total_deductions = 5e4))
#>   postcode Sw_amt Tot_ded_amt
#> 1     2000  1e+06       50000
```
