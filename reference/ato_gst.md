# Goods and services tax

The GST tables of Taxation Statistics:

- `"overview"`:

  GST payable, input tax credits and net GST, with wine equalisation tax
  and luxury car tax, by year from 2000-01.

- `"industry"`:

  GST payable, credits and net GST by industry (ANZSIC group), for one
  year. In releases since 2015-16.

- `"net"`:

  Net GST by range of net amount, by year.

- `"wet_lct"`:

  Wine equalisation and luxury car tax by range of liability, by year.

- `"ratios"`:

  Activity statement ratios: GST to sales and wages to sales, by
  industry, for all kinds of business together. In releases since
  2015-16.

## Usage

``` r
ato_gst(
  year = "latest",
  table = c("overview", "industry", "net", "wet_lct", "ratios"),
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

  `TRUE` for every year in the release named `year`. Not for
  `"industry"` and `"ratios"`, which cover one year.

## Value

A data frame. The tables by year have one row per item: see
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
for the columns, and note that `unit` can be `"$m"`. `"industry"` has
one row per industry, with `gst_records_no` and amounts in Australian
dollars. `"ratios"` has one row per industry, ratio and group of
businesses, with the `number`, `average` and `median`.

## Details

The ATO publishes no GST by state. Up to version 0.1.2 `table = "state"`
returned another table without saying so.

A release of Taxation Statistics goes a year past its own name for GST:
the 2023-24 release has the figures for 2024-25. `year` is always the
year of the figures, and the package finds the release that has them.

## References

Australian Taxation Office (annual). *Taxation Statistics*.
<https://www.ato.gov.au/about-ato/research-and-statistics/in-detail/taxation-statistics/>

Commonwealth of Australia. *A New Tax System (Goods and Services Tax)
Act 1999*.

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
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
try({
  gst <- ato_gst("2023-24", "industry")
  head(gst[order(-gst$net_gst), ])
})
#> Waiting 4s for retry backoff ■■■■■■■■■                       
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■             
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2022-23".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
