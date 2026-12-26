# R&D tax incentive: spending claimed, by company

Every company that claimed the research and development tax incentive,
with the spending it claimed. The ATO has published this since 2021-22.
It gives neither the tax offset that a company received nor its industry
or size.

## Usage

``` r
ato_rdti(year = "latest", amended = FALSE)
```

## Source

Australian Taxation Office, Research and development tax incentive, on
[data.gov.au](https://data.gov.au/data/dataset/research-and-development-tax-incentive).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. A number is the year
  it starts in. Give several for a panel.

- amended:

  `TRUE` to add rows from later reports.

## Value

A data frame with one row per claim: `name`, `abn` (the Australian
Business Number, or company number of 9 digits where there is none, as
text), `rd_expenditure` (notional deductions less feedstock adjustments,
in Australian dollars of the year), `amended_rd_expenditure` (`NA` where
nothing was amended) and `year`.

## Details

Companies can amend a claim later. Then the next report has another row
for the earlier year, with the amended amount. This function returns the
claims of the year asked for from its own report, and with
`amended = TRUE` the rows on that year in later reports too, marked by
`report`.

## References

Commonwealth of Australia. *Income Tax Assessment Act 1997*, Division
355 (research and development); *Taxation Administration Act 1953*,
section 3H, under which the data are published.

Australian Taxation Office (annual). *R&D tax incentive transparency
report*. <https://www.ato.gov.au/rdtaxtransparency>

Ferris, B., Finkel, A. and Fraser, J. (2016). *Review of the R&D Tax
Incentive*. Australian Government, 4 April 2016.
<https://www.industry.gov.au/publications/2016-review-rd-tax-incentive>

## See also

Other companies:
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md),
[`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md),
[`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md),
[`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md),
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md),
[`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  rd <- ato_rdti("2023-24")
  head(rd[order(-rd$rd_expenditure), c("name", "rd_expenditure")])
})
#> Error : Could not look up the dataset "research-and-development-tax-incentive".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
