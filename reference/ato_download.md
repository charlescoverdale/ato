# Download any of the ATO's files

For the tables that have no function of their own. A release of Taxation
Statistics has about a hundred files: superannuation funds,
partnerships, trusts, capital gains, goods and services tax, fringe
benefits tax and more.

## Usage

``` r
ato_download(
  id,
  pattern = NULL,
  parse = c("auto", "raw", "none"),
  sheet = NULL
)
```

## Source

[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- id:

  The name of a dataset, such as `"taxation-statistics-2023-24"`.
  [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md)
  lists them.

- pattern:

  Text that picks out one file of the dataset by its name, such as
  `"company04"`. A regular expression, whatever the case. It can be left
  out if the dataset has one file. `ato_catalog(dataset = id)` lists the
  files. If several match, you get an error that names them.

- parse:

  `"auto"` (the default) to read the file as a table, `"raw"` for the
  cells of a sheet or CSV file as text, with nothing interpreted, or
  `"none"` for the path of the downloaded file, whatever it is.

- sheet:

  The sheet to read: its name, the end of its name such as `"3A"`, or
  its number. `NULL` (the default) takes the first sheet that is not
  notes, and a message says which if there are more.

## Value

A data frame, or a path for `parse = "none"`.

## Details

The ATO's tables come in two layouts, and the package tells them apart.
A table with groups down the side and items across the top is returned
with one column per item. A table with years across the top is returned
with one row per item and year, in the columns described in
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md).
Not every sheet has one of these layouts: look at the result before you
use it, and use `parse = "raw"` if it is not right.

## See also

Other downloads:
[`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md),
[`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md)

## Examples

``` r
if (FALSE) { # interactive()
# How many self-managed superannuation funds lodged a return?
funds <- ato_download("taxation-statistics-2023-24", "fund02", sheet = "2A")
tail(funds[funds$item == "Self managed super funds", c("year", "value")])
}
```
