# Individuals by occupation

People who lodged a tax return by occupation, sex and taxable income:
how many there are, and their salaries, other income, deductions and tax
(Individuals Table 14, or 13 before 2013-14).

## Usage

``` r
ato_individuals_occupation(
  year = "latest",
  occupation = NULL,
  sex = c("all", "male", "female")
)
```

## Source

Australian Taxation Office, Taxation Statistics, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. Give several for a
  panel. A number is the year it starts in.

- occupation:

  Keep occupations whose name contains this text, whatever the case:
  `"economist"`, or several.

- sex:

  `"all"` (the default), `"male"` or `"female"`.

## Value

A data frame with one row per occupation, sex and band of taxable
income, and a column for each item. Names that end in `_no` are numbers
of people. The others are total amounts in Australian dollars of the
year. With several years there is a `year` column.

## Details

Occupations are the unit groups of the ABS's classification of
occupations, with four-digit codes. The occupation is what people enter
in their return. Many leave it blank, and they are counted under
`"0000 Occupation blank"`.

## See also

Other individuals:
[`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md),
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
[`ato_individuals_age()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md),
[`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  x <- ato_individuals_occupation("2023-24", occupation = "economist")
  x[, 1:4]
})
#> Waiting 4s for retry backoff ■■■■■■■■                        
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■                 
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
