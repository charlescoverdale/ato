# Individuals: headline figures

Reads Individuals Table 1A of Taxation Statistics, "Selected items, for
income years 1978-79 to" the year of the release. It adds up all
individual tax returns. (Releases up to 2013-14 call it Table 1.)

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
  release. The first is `"2011-12"`. A number is the year it starts in.
  Give several to put the figures of several releases together.

- history:

  `TRUE` for every year in the release, not just `year`.

## Value

A data frame with one row per item, unit and year:

- year:

  The income year.

- section:

  The heading that the item stands under in the ATO's table, `NA` at the
  top of the table.

- item:

  The ATO's name for the item, such as `"Salary or wages"`.

- unit:

  `"no"` for a number of people, `"$"` for a total in Australian dollars
  of the year.

- value:

  The figure. `NA` where the ATO gives none.

- row:

  The item's place in the ATO's table. The ATO uses some names more than
  once, and `section` and `row` tell them apart.

## Details

The rows are the items of that table, about 750 for 2023-24, in the
ATO's order: the number of people who lodged a return, by sex, state,
age and way of lodging, then every kind of income, deduction, offset and
tax. Most items have two rows, one for the number of people (`unit` is
`"no"`) and one for the total amount (`unit` is `"$"`). For tax itself
use the item `"Net tax"`, which is after tax offsets and includes the
Medicare levy.

Each release has every year since 1978-79. By default you get the year
asked for, from the release of that name. `history = TRUE` gives all the
years in the release.

**Recent years are not complete.** A release counts the returns
processed by 31 October of the year after its own, and the next two
releases add the later ones. Net tax for 2022-23 was AUD 298.0 billion
in the release for that year and AUD 308.1 billion in the next. To
compare years, take them from one release with `history = TRUE`, and
treat the last two as low.

Averages and medians are in Table 1B, which
`ato_download("taxation-statistics-2023-24", "individual01", sheet = "1B")`
reads.

## See also

Other individuals:
[`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md),
[`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)

## Examples

``` r
if (FALSE) { # interactive()
x <- ato_individuals("2023-24")
x[x$item == "Net tax", ]
}
```
