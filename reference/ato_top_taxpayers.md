# Tax of large companies, by name

The ATO's yearly report of the total income, taxable income and tax
payable of every large company, which section 3C of the Taxation
Administration Act 1953 requires. It covers Australian public and
foreign-owned companies with total income of AUD 100 million or more,
and Australian-owned private companies with AUD 200 million or more up
to 2021-22 and AUD 100 million or more from 2022-23.

## Usage

``` r
ato_top_taxpayers(year = "latest", sheet = c("income_tax", "prrt"))
```

## Source

Australian Taxation Office, Corporate tax transparency, on
[data.gov.au](https://data.gov.au/data/dataset/corporate-transparency).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. The first is
  `"2013-14"`. A number is the year it starts in. Give several to put
  the years on top of each other.

- sheet:

  `"income_tax"` (the default) or `"prrt"` for the companies with
  petroleum resource rent tax to pay.

## Value

A data frame with one row per company. For income tax: `name`, `abn`
(the Australian Business Number, text of 11 digits, `NA` for the few
without one), `total_income`, `taxable_income`, `tax_payable`
(Australian dollars of the year) and `year`. For petroleum resource rent
tax: `name`, `abn`, `prrt_payable` and `year`.

## Details

**Blank is not missing.** The law does not let the ATO publish an amount
of zero or less, so it leaves those blank, and they are `NA` here. A
company with `NA` for `tax_payable` had no company tax to pay for the
year. Do not drop those companies: `sum(x$tax_payable, na.rm = TRUE)` is
right for a total, and `mean(is.na(x$tax_payable))` is the share with no
tax to pay.

Each report also lists companies that lodged too late for an earlier
report. They are left out, with a message that says how many.

The report does not say which companies are public, private or foreign.
It goes by the entity that lodges a return, which for a consolidated
group is its head company, and takes no account of groups beyond that.

## See also

Other companies:
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md)

## Examples

``` r
if (FALSE) { # interactive()
x <- ato_top_taxpayers("2023-24")
head(x[order(-x$tax_payable), c("name", "total_income", "tax_payable")])
# The share of large companies with no tax to pay
mean(is.na(x$tax_payable))
}
```
