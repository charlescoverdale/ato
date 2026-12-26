# The ATO's datasets on data.gov.au

The ATO's datasets on data.gov.au

## Usage

``` r
ato_catalog(q = NULL)
```

## Source

[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- q:

  Words to search for. `NULL` (the default) gives all of them.

## Value

A data frame with one row per dataset: `id` (for
[`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md)
and
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)),
`title`, `notes` (the first 200 characters of the description),
`licence`, `n_resources` (how many files) and `modified`. The site's
search can lag behind: a dataset that is missing here may still open
with
[`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md).

## See also

Other catalogue:
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md),
[`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(ato_catalog("superannuation")[, c("id", "title")])
#> Waiting 4s for retry backoff ■■■■■■■■■                       
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■        
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not get the list of datasets.
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
