# The ATO's datasets on data.gov.au, and the files in each

Finds the names that
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)
needs.

## Usage

``` r
ato_catalog(q = NULL, dataset = NULL)
```

## Source

[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
While that site is down, the files of a dataset can be read from the
Internet Archive, but the list of datasets cannot.

## Arguments

- q:

  Words to look for in the names and descriptions of the ATO's datasets,
  whatever the case. A dataset must have all of them. `NULL` (the
  default) gives every dataset.

- dataset:

  The name of one dataset, to list its files instead.

## Value

For the datasets, a data frame with one row for each: `id` (the name to
use), `title`, `notes` (the first 200 characters of the description),
`licence`, `n_resources` (how many files it has) and `modified` (when
its entry last changed). For the files of one dataset: `name`, `file`
(the file's own name), `modified` and `url`. Times are in UTC.

## See also

Other downloads:
[`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md),
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)

## Examples

``` r
if (FALSE) { # interactive()
ato_catalog("superannuation")[, c("id", "title")]
head(ato_catalog(dataset = "taxation-statistics-2023-24")[, c("name", "file")])
}
```
