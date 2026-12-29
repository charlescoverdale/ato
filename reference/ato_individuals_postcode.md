# Individuals by postcode

The number of people who lodged a tax return in each postcode, and the
number and total amount for every kind of income, deduction, offset and
tax (Taxation Statistics, Individuals Table 6B).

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

  Income year, such as `"2023-24"`, or `"latest"`. The first is
  `"2011-12"`. A number is the year it starts in. Give several to put
  the years on top of each other.

- state:

  Keep these states and territories, such as `"NSW"` or
  `c("VIC", "Queensland")`. `"Overseas"` works from 2016-17.

- postcode:

  Keep these postcodes. Text such as `"0800"`, or numbers.

- detail:

  `FALSE` (the default) for one row per postcode. `TRUE` for two, people
  who paid tax and people who did not, in `taxable_status` (Table 6A).

## Value

A data frame with one row per postcode: `year`, `state`, `postcode`
(text) and, from 2021-22, `sa4`, the region of the Australian Bureau of
Statistics that has most of the postcode. Then there is a column for
each item. Names that end in `_no` are numbers of people. The others are
total amounts in Australian dollars of the year.

## Details

The rows add up to the ATO's total for all people (in 2011-12 and
2012-13 the ATO rounded the numbers of people to the nearest 5).
Postcodes with few people have no row of their own: the ATO adds them up
in rows such as `"NSW other"`. People with an address abroad or none are
in rows such as `"Overseas"`.

For an average, divide an amount by its count:
`salary_or_wages / salary_or_wages_no` is the average among people with
a salary, and `taxable_income_or_loss / individuals_no` the average over
everybody who lodged.

## See also

Other individuals:
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
[`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md)

## Examples

``` r
if (FALSE) { # interactive()
x <- ato_individuals_postcode("2023-24", state = "ACT")
x[1:5, c("postcode", "individuals_no", "taxable_income_or_loss")]
}
```
