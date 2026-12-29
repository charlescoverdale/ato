# Individuals by occupation

People who lodged a tax return by occupation, sex and tax bracket: how
many there are, and their salaries, other income, deductions and tax
(Taxation Statistics, Individuals Table 14, or 13 before 2013-14).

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

  Income year, such as `"2023-24"`, or `"latest"`. The first is
  `"2011-12"`. A number is the year it starts in. Give several to put
  the years on top of each other.

- occupation:

  Keep occupations whose name contains this text, whatever the case:
  `"economist"`, or several.

- sex:

  `"all"` (the default), `"male"` or `"female"`. `"all"` keeps the rows
  for both. It does not add them up.

## Value

A data frame with one row per occupation, sex and tax bracket: `year`,
`occupation`, `sex`, `tax_bracket` (the range of taxable income, in the
brackets of that year, or `"All"` where the ATO does not split a small
occupation) and a column for each item. Names that end in `_no` are
numbers of people. The others are total amounts in Australian dollars of
the year.

## Details

Occupations are the unit groups of the standard classification of the
Australian Bureau of Statistics, with four-digit codes. The occupation
is what people enter in their return. Many leave it blank, and they are
counted under `"0000 Occupation blank"` (`"* Blank"` up to 2015-16). The
rows add up to the ATO's total, except where the ATO rounded the numbers
of people, as it did in 2011-12. The ATO counts a person whose sex it
does not know as male.

## See also

Other individuals:
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
[`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)

## Examples

``` r
if (FALSE) { # interactive()
x <- ato_individuals_occupation("2023-24", occupation = "economist")
x[, 2:5]
}
```
