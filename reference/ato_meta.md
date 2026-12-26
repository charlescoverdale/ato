# One dataset: what it is and which files it has

One dataset: what it is and which files it has

## Usage

``` r
ato_meta(x)
```

## Arguments

- x:

  The name of a dataset, such as `"taxation-statistics-2023-24"` (see
  [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md)),
  or a table from this package.

## Value

A list: `id`, `title`, `notes`, `licence`, `metadata_modified` (when the
entry last changed), `n_resources`, `resource_urls` (the addresses of
the files) and `files`, a data frame with their names, addresses and
when each was last changed.

## See also

Other catalogue:
[`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md),
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(head(ato_meta("taxation-statistics-2023-24")$files$name))
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
