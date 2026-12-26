# Tax gaps

The ATO's estimates of the difference between the tax it would collect
if everybody complied fully and the tax it does collect, by tax and kind
of taxpayer.

## Usage

``` r
ato_tax_gaps(published = "latest", subsets = FALSE, sheet = NULL)
```

## Source

Australian Taxation Office, Australian tax gaps, on
[data.gov.au](https://data.gov.au/data/dataset/australian-tax-gaps).

## Arguments

- published:

  The year in which the ATO published the estimates, such as 2024, or
  several. `"latest"` (the default) is the newest in the file. `"all"`
  gives every set.

- subsets:

  `TRUE` to include estimates for parts of a population. The column
  `data_type` tells them apart.

- sheet:

  No longer used. The file has one table, and never had a sheet for each
  kind of taxpayer.

## Value

A data frame with one row per estimate: `population`, `program_type`,
`tax`, `data_type` (`"Main"` or `"Subset"`), `publish_year`,
`reliability` (the ATO's own rating), `year` (the financial year the
estimate is for), `taxpayers` (how many), then amounts in millions of
Australian dollars, in names that end in `_million`, and shares of the
tax that should be paid, in names that end in `_share`: 0.05 is 5 per
cent. The gross gap is before the ATO's compliance work and the net gap
is after it.

## Details

The ATO's file holds every estimate it has published since 2011, so the
same tax and year is there many times, once for each time it was
estimated. By default this returns the newest set of estimates, and only
the ATO's headline populations. Its subsets are parts of those, so do
not add them up together.

## References

Australian Taxation Office (annual). *Australian tax gaps: overview*.

## See also

Other single taxes:
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
[`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
[`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
[`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  gaps <- ato_tax_gaps()
  newest <- gaps[ave(gaps$year, gaps$population, FUN = max) == gaps$year, ]
  newest[, c("population", "year", "net_gap_million", "net_gap_share")]
})
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■                   
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■   
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■ 
#> Error : Could not look up the dataset "australian-tax-gaps".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
