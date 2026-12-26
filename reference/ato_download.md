# Download any of the ATO's files

For the tables that have no function of their own. Taxation Statistics
has about a hundred files a year, on partnerships, trusts, capital
gains, rental property and more.

## Usage

``` r
ato_download(
  id,
  pattern = NULL,
  parse = c("auto", "raw", "none", "xlsx", "csv"),
  sheet = NULL
)
```

## Arguments

- id:

  The name of a dataset, such as `"taxation-statistics-2023-24"`. See
  [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md).

- pattern:

  A regular expression to look for in the names of the dataset's files,
  whatever the case. `NULL` (the default) takes the first file.
  `ato_meta(id)$files` lists them.

- parse:

  `"auto"` (the default) to read the file as a table, `"raw"` for the
  cells of a sheet or CSV file as text, with nothing interpreted, or
  `"none"` for the path of the downloaded file. `"xlsx"` and `"csv"` are
  the same as `"auto"`.

- sheet:

  The sheet to read: its name, the end of its name such as `"3A"`, or
  its number. `NULL` (the default) takes the first sheet of data,
  leaving out notes and indexes.

## Value

A data frame, or a path for `parse = "none"`.

## Details

The ATO's tables come in two layouts, and the package tells them apart.
A table with groups down the side and items across the top is returned
as it is, with one column per item. A table with years across the top is
returned with one row per item and year.

## See also

Other catalogue:
[`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md),
[`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  trusts <- ato_download("taxation-statistics-2023-24", "trusts04")
  head(trusts[, 1:4])
})
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■                 
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
