# Companies

The Companies tables of Taxation Statistics:

- `"industry"`:

  All items of the company tax return, by industry group (three digits
  of the ANZSIC industry classification).

- `"sub_industry"`:

  The same by business activity (five digits), from 2015-16. Activities
  with few companies are put together. The first three releases have few
  items, and net tax is in it from 2018-19.

- `"snapshot"`:

  All items for all companies.

- `"industry_by_year"`:

  A few main items by industry group, for every year from 2009-10. In
  releases from 2017-18, and with net tax from 2022-23. Each year is as
  it was first counted, so the amounts are up to 8 per cent, and the
  numbers of companies up to 9 per cent, below those in `"snapshot"`,
  which has later returns too.

- `"net_tax"`:

  All items, by type of company and range of net tax.

- `"entity_type"`:

  All items, by type of company (private, public, strata title, other),
  taxable status and range of taxable income.

- `"taxable_status"`:

  All items, by taxable status, type and size.

- `"size"`:

  All items, by size and range of taxable income. In releases from
  2022-23.

- `"ratios"`:

  Return on assets, profit margin and other ratios, by size, taxable
  status and industry.

- `"international"`:

  Dealings with related parties abroad, for every year from 2012-13. In
  releases from 2013-14.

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
Industries: Australian Bureau of Statistics, Australian and New Zealand
Standard Industrial Classification (ANZSIC) 2006.

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. The first is
  `"2011-12"`. A number is the year it starts in. Give several to put
  the years on top of each other.

- table:

  Which table: see above.

- industry:

  Keep industries whose name contains this text, such as `"mining"`, for
  the tables by industry.

- history:

  `TRUE` for every year in the release, not just `year`. For
  `"snapshot"`, `"industry_by_year"` and `"international"`.

## Value

A data frame. For most tables there is one row per group, and for each
item the number of companies with it, in a column that ends in `_no`,
and its amount in Australian dollars of the year. `"snapshot"` and
`"international"` have one row per item instead, with the columns of
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md).
Their `unit` is `NA` where the ATO gives none.

## Details

The ATO renumbers these tables from year to year, so the package finds
each by the name of its file. A release that does not have a table gives
an error. Size is the ATO's grouping by total income: micro companies
have under AUD 2 million, and very large ones AUD 250 million or more.

## See also

Other companies:
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)

## Examples

``` r
if (FALSE) { # interactive()
mining <- ato_companies("2023-24", industry = "mining")
mining[, c("fine_industry", "companies_no", "total_income", "net_tax")]
}
```
