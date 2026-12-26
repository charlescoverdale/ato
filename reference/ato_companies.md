# Companies

The Companies tables of Taxation Statistics:

- `"industry"`:

  All items of the company tax return, by industry (ANZSIC group, three
  digits).

- `"sub_industry"`:

  The same by business activity (five digits). Activities with few
  companies are put together.

- `"snapshot"`:

  All items for all companies.

- `"industry_by_year"`:

  A few main items by industry, for every year from 2009-10. In releases
  since 2017-18.

- `"net_tax"`:

  All items, by type of company and range of net tax.

- `"entity_type"`:

  All items, by type of company (private, public, strata title, other),
  taxable status and range of taxable income.

- `"taxable_status"`:

  All items, by taxable status, type and size.

- `"size"`:

  All items, by size and range of taxable income. In releases since
  2022-23.

- `"ratios"`:

  Return on assets, profit margin and other ratios, by size, taxable
  status and industry.

- `"international"`:

  Dealings with related parties abroad, by year.

## Usage

``` r
ato_companies(
  year = "latest",
  table = c("industry", "sub_industry", "snapshot", "industry_by_year", "net_tax",
    "entity_type", "taxable_status", "size", "ratios", "international"),
  industry = NULL,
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

- industry:

  Text to look for in the names of industries, such as `"mining"`, for
  the tables by industry.

- history:

  `TRUE` for every year in the release, not just `year`. For
  `"snapshot"`, `"industry_by_year"` and `"international"`.

## Value

A data frame. For tables of all items there is one row per group, and
for each item the number of companies with it, in a column that ends in
`_no`, and its amount in Australian dollars of the year. `"snapshot"`
and `"international"` have one row per item instead: see
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
for the columns.

## Details

The ATO renumbers these tables from year to year, so the package finds
each by the name of its file. Size is the ATO's grouping by total
business income.

Up to version 0.1.2 five of these labels gave a table other than the one
they named. `"key_items_by_size"`, `"industry_by_size"`, `"source"` and
`"expenses"` stand for tables the ATO does not publish and are gone.

## References

Australian Taxation Office (annual). *Taxation Statistics*.
<https://www.ato.gov.au/about-ato/research-and-statistics/in-detail/taxation-statistics/>

Australian Bureau of Statistics (2013). *Australian and New Zealand
Standard Industrial Classification (ANZSIC), 2006 (Revision 2.0)*.
Catalogue 1292.0.

## See also

Other companies:
[`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md),
[`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md),
[`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md),
[`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md),
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md),
[`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  mining <- ato_companies("2023-24", industry = "mining")
  mining[, c("fine_industry", "companies_no", "total_income", "net_tax")]
})
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■                 
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
