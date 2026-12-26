# Individuals by age, sex or state

People who lodged a tax return, by age range, by sex, or by state or
territory, with the number and total amount for every kind of income,
deduction, offset and tax.

## Usage

``` r
ato_individuals_age(
  year = "latest",
  sex = c("all", "male", "female"),
  detail = FALSE
)

ato_individuals_sex(year = "latest", detail = FALSE)

ato_individuals_state(year = "latest", detail = FALSE)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. Give several for a
  panel. A number is the year it starts in.

- sex:

  `"all"` (the default), `"male"` or `"female"`.

- detail:

  `FALSE` (the default) for one row per age range, sex or state. `TRUE`
  for every row of the ATO's table.

## Value

A data frame with one row per age range (`age_range`), sex (`sex`) or
state (`state`) and a column for each item. Names that end in `_no` are
numbers of people. The others are total amounts in Australian dollars of
the year. With several years there is a `year` column.

## Details

The ATO's own tables cut the figures several ways at once: Individuals
Table 2 has a row for every combination of lodgment method, sex, taxable
status, state and age, Table 3 for sex, taxable status, age and taxable
income, and Table 4 for sex, taxable status, state and taxable income.
By default these functions add the rows up. The totals agree with the
ATO's headline figures in
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md).
Use `detail = TRUE` for the ATO's table as it is.

The ATO does not know the sex of some people (10,245 in 2023-24). They
are shown apart in
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
but these tables have only male and female, which add up to everybody.

## See also

Other individuals:
[`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md),
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
[`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md),
[`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  x <- ato_individuals_age("2023-24", sex = "female")
  x[, c("age_range", "individuals_no", "net_tax")]
  ato_individuals_sex("2023-24")[, c("sex", "individuals_no")]
  ato_individuals_state("2023-24")[, c("state", "individuals_no")]
})
#> Waiting 3s for retry backoff ■■■■■■■■■■■■                    
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
