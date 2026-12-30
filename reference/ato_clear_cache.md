# Delete the files this package has downloaded

Downloaded files are saved, and used again until data.gov.au says that
the ATO has changed them. So there is no need to delete them to get the
newest data, only to free the space. They are in
`tools::R_user_dir("ato", "cache")`, or in the folder set with
`options(ato.cache_dir = )`.

## Usage

``` r
ato_clear_cache()
```

## Value

The number of files deleted, invisibly.

## Details

Only files that this package saved are deleted. Anything else in the
folder is left alone.

## See also

Other downloads:
[`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md),
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)

## Examples

``` r
op <- options(ato.cache_dir = file.path(tempdir(), "ato"))
ato_clear_cache()
#> Deleted 0 downloaded files from /tmp/RtmpfV6DIn/ato.
options(op)
```
