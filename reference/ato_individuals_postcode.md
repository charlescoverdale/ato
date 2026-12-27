# Individuals by postcode

The number of people who lodged a tax return in each postcode, and the
number and total amount for every kind of income, deduction, offset and
tax (Individuals Table 6).

## Usage

``` r
ato_individuals_postcode(
  year = "latest",
  state = NULL,
  postcode = NULL,
  detail = FALSE
)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. Give several for a
  panel. A number is the year it starts in.

- state:

  Keep these states and territories, such as `"NSW"` or
  `c("VIC", "QLD")`.

- postcode:

  Keep these postcodes. Text such as `"0800"`, or numbers.

- detail:

  `FALSE` (the default) for one row per postcode. `TRUE` for two, people
  who paid tax and people who did not, in `taxable_status`.

## Value

A data frame with one row per postcode: `state`, `postcode` and, from
2022-23, `sa4` (the ABS region the postcode is in), then a column for
each item. Names that end in `_no` are numbers of people. The others are
total amounts in Australian dollars of the year. With several years
there is a `year` column.

## Details

Postcodes with few people are left out or put together by the ATO, so
small places are missing.

For an average, divide an amount by its count:
`salary_or_wages / salary_or_wages_no` is the average among people with
a salary, and `taxable_income_or_loss / individuals_no` the average over
everybody who lodged.

## See also

Other individuals:
[`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md),
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
[`ato_individuals_age()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md),
[`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  x <- ato_individuals_postcode("2023-24", state = "ACT")
  x[1:5, c("postcode", "individuals_no", "taxable_income_or_loss")]
})
#> Waiting 3s for retry backoff ■■■■■■■■■■                      
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■                  
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
