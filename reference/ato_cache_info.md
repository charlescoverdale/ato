# Files this package has downloaded

Files this package has downloaded

## Usage

``` r
ato_cache_info()
```

## Value

A list: `dir` (the folder), `n_files`, `size_bytes`, `size_human` (the
size as text) and `files`, a data frame with the `name`, `size_bytes`
and `modified` time of each file, largest first.

## See also

Other configuration:
[`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md)

## Examples

``` r
op <- options(ato.cache_dir = file.path(tempdir(), "ato"))
ato_cache_info()$n_files
#> [1] 0
options(op)
```
