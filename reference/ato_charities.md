# Charities and gifts

The Charities tables of Taxation Statistics:

- `"gift_recipients"`:

  How many organisations can receive tax-deductible gifts, by kind.

- `"ancillary_funds"`:

  Private and public ancillary funds, which hold money to give to
  charities: their number, donations received, amounts given and assets,
  by year.

- `"employees"`:

  Employees of charities and hospitals with fringe benefits concessions,
  by kind of employer and pay.

- `"franking_credits"`:

  Franking credits refunded to charities and other exempt entities, by
  year.

## Usage

``` r
ato_charities(
  year = "latest",
  table = c("gift_recipients", "ancillary_funds", "employees", "franking_credits"),
  history = FALSE
)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. A number is the year
  it starts in. Give several for a panel.

- table:

  Which table: see above.

- history:

  `TRUE` for every year in the release named `year`. For
  `"ancillary_funds"` and `"franking_credits"`.

## Value

A data frame. The tables by year have one row per item: see
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
for the columns. `"gift_recipients"` has `as_at` (the date of the count,
more than a year after the income year that the release is named for),
`dgr_type` and `number`. `"employees"` has one row per kind of employer
and range of pay.

## Details

None of these gives the income or expenses of charities. The Australian
Charities and Not-for-profits Commission publishes those.

## See also

Other single taxes:
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
[`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
[`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(ato_charities("2023-24"))
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
