# SHA-256 digest of a file

SHA-256 digest of a file

## Usage

``` r
ato_sha256(file)
```

## Arguments

- file:

  Path of a file.

## Value

The digest as 64 characters, or `NA` if there is no such file.

## See also

Other reproducibility:
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md),
[`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md),
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
[`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md),
[`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md),
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)

## Examples

``` r
path <- tempfile()
writeBin(charToRaw("abc"), path)
ato_sha256(path)
#> [1] "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
unlink(path)
```
