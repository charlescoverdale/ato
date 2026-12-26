# Tax of large companies, by name

The ATO's yearly report of the total income, taxable income and tax
payable of every large company, which section 3C of the Taxation
Administration Act 1953 requires. It covers Australian public and
foreign-owned companies with total income of AUD 100 million or more,
and Australian-owned private companies with AUD 200 million or more up
to 2021-22 and AUD 100 million or more from 2022-23.

## Usage

``` r
ato_top_taxpayers(
  year = "latest",
  sheet = c("income_tax", "prrt"),
  late = FALSE,
  entity_type = NULL
)
```

## Source

Australian Taxation Office, Corporate tax transparency, on
[data.gov.au](https://data.gov.au/data/dataset/corporate-transparency).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. The first is 2013-14.
  Give several for a panel. A number is the year it starts in.

- sheet:

  `"income_tax"` (the default) or `"prrt"` for the companies with
  petroleum resource rent tax to pay.

- late:

  `TRUE` to add companies that lodged late.

- entity_type:

  No longer used. The ATO's files have never had the type of company, so
  this never worked.

## Value

A data frame with one row per company. For income tax: `name`, `abn`
(text of 11 digits), `total_income`, `taxable_income`, `tax_payable`
(Australian dollars of the year) and `year`. For petroleum resource rent
tax: `name`, `abn`, `prrt_payable` and `year`.

## Details

**Blank is not missing.** The law does not let the ATO publish an amount
of zero or less, so it leaves those blank, and they are `NA` here. A
company with `NA` for `tax_payable` paid no company tax for the year. Do
not drop those companies: `sum(x$tax_payable, na.rm = TRUE)` is right
for a total, and `mean(is.na(x$tax_payable))` is the share that had no
tax to pay.

**Late lodgers.** Each report also lists companies that lodged too late
for the reports of earlier years. With `late = TRUE` those that appear
in later reports are added to the year asked for, and `report` says
where each row comes from.

The report does not say which companies are public, private or foreign.
It goes by the entity that lodges a return, which for a consolidated
group is its head company, and takes no account of groups beyond that.

## References

Commonwealth of Australia. *Taxation Administration Act 1953*, section
3C, under which the data are published.

The Treasury (2013). *Improving the transparency of Australia's business
tax system*. Discussion paper, 3 April 2013.
<https://treasury.gov.au/consultation/improving-the-transparency-of-australias-business-tax-system>

## See also

Other companies:
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md),
[`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md),
[`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md),
[`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md),
[`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md),
[`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  x <- ato_top_taxpayers("2023-24")
  head(x[order(-x$tax_payable), c("name", "total_income", "tax_payable")])
  # The share of large companies with no tax to pay
  mean(is.na(x$tax_payable))
})
#> Waiting 3s for retry backoff ■■■■■■■■■■■■                    
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "corporate-transparency".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
