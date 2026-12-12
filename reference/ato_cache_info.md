# Inspect the local ato cache

Inspect the local ato cache

## Usage

``` r
ato_cache_info()
```

## Value

A list with `dir`, `n_files`, `size_bytes`, `size_human`, and `files`.

## See also

Other configuration:
[`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md),
[`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
ato_cache_info()
#> $dir
#> [1] "/tmp/RtmpfZdeiP"
#> 
#> $n_files
#> [1] 4
#> 
#> $size_bytes
#> [1] 50150
#> 
#> $size_human
#> [1] "49.0 KB"
#> 
#> $files
#>                                     name size_bytes            modified
#> 1                        file1cd3b087c3a      41524 2026-12-12 15:49:26
#> 2 bslib-212b6d9daf40e18d5f9f1b3279be9899       4096 2026-12-12 15:49:24
#> 3                                downlit       4096 2026-12-12 15:49:26
#> 4                       file1cd346a2bd73        434 2026-12-12 15:49:26
#> 
options(op)
# }
```
