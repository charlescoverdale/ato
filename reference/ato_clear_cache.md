# Delete the files this package has downloaded

Downloaded files are kept until data.gov.au says that the ATO has
changed them, which the package checks once in each session. So there is
no need to clear them to get the newest data, only to free the space.
For another folder use `options(ato.cache_dir = "data/ato")`.

## Usage

``` r
ato_clear_cache()
```

## Value

`NULL`, invisibly.

## Details

Only files that this package wrote are deleted. Anything else in the
folder is left alone.

## See also

Other configuration:
[`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md)

## Examples

``` r
op <- options(ato.cache_dir = file.path(tempdir(), "ato"))
ato_clear_cache()
#> Deleted 0 downloaded files from /tmp/RtmpUVtFr3/ato.
options(op)
```
