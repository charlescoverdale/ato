# Give columns the same names across years

The ATO renames columns now and then: `gender` became `sex`, for
example. The functions of this package already allow for the changes
found in Taxation Statistics from 2011-12. This is for tables that you
read yourself, with
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)
or in another way, and want to stack.

## Usage

``` r
ato_harmonise(df)
```

## Arguments

- df:

  A data frame.

## Value

`df` with the new names. Nothing is dropped.

## Details

A column is only renamed if the table does not already have one of the
new name. The matching column of counts, which ends in `_no`, is renamed
too.

## See also

Other helpers:
[`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md),
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md),
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md),
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md),
[`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md)

## Examples

``` r
ato_harmonise(data.frame(gender = "Female", total_income_no = 2, total_income = 100))
#>      sex total_income_or_loss_no total_income_or_loss
#> 1 Female                       2                  100
```
