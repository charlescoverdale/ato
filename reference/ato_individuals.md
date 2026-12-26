# Individuals: headline figures

The ATO's summary of all individual tax returns (Individuals Table 1):
how many people lodged, by sex, state, age and way of lodging, and the
number and total amount of every kind of income, deduction, offset and
tax.

## Usage

``` r
ato_individuals(year = "latest", history = FALSE)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"` for the newest
  release. A number is the year it starts in. Give several to put the
  headline figures of several releases together.

- history:

  `TRUE` for every year in the release, not just `year`.

## Value

A data frame with one row per item, unit and year:

- section:

  The heading it stands under in the ATO's table.

- item:

  The ATO's name for it, such as `"Salary or wages"`.

- unit:

  `"no"` for the number of people and `"$"` for the total amount in
  Australian dollars of the year.

- year:

  The income year.

- value:

  The figure. `NA` where the ATO gives none.

- row:

  The item's place in the ATO's table.

## Details

A release has figures for every year since 1978-79. Those for the newest
year count the returns processed by 31 October of the year after it
ended, so they are low. The ATO adds later returns in the next two
releases: net tax for 2022-23 was AUD 298.0 billion in the release for
that year and AUD 308.1 billion in the next. So a year read from its own
release is lower than the same year read from a later one with
`history = TRUE`. The ATO revises the figures of companies and
superannuation funds in the same way.

## See also

Other individuals:
[`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md),
[`ato_individuals_age()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md),
[`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md),
[`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  x <- ato_individuals("2023-24")
  x[x$item == "Net tax", ]
})
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
