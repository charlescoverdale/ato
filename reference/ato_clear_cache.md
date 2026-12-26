# Clear the ato cache

Deletes all locally cached files. The next call to any data function
will re-download.

## Usage

``` r
ato_clear_cache()
```

## Value

Invisibly returns `NULL`.

## Details

In a folder set with `options(ato.cache_dir = )`, only files that ato
downloaded are deleted. Anything else there is left alone.

## See also

Other configuration:
[`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md),
[`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = file.path(tempdir(), "ato"))
ato_clear_cache()
#> Removed 0 cached files from /tmp/RtmpyXgYoD/ato.
options(op)
# }
```
