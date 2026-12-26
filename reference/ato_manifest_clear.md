# Forget the files used so far

Empties
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md).
Downloaded files stay where they are: to delete those, use
[`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md).

## Usage

``` r
ato_manifest_clear()
```

## Value

`NULL`, invisibly.

## See also

Other reproducibility:
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md),
[`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md),
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
[`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md),
[`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md),
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)

## Examples

``` r
ato_manifest_clear()
```
