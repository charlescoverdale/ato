# Save the session manifest

Save the session manifest

## Usage

``` r
ato_manifest_write(path, format = c("auto", "csv", "yaml", "json"))
```

## Arguments

- path:

  The file to write. It is replaced if it exists.

- format:

  `"csv"`, `"yaml"` or `"json"`, or `"auto"` (the default) to go by the
  end of the file name.

## Value

The full path of the file, invisibly.

## See also

Other reproducibility:
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md),
[`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md),
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
[`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md),
[`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md),
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)

## Examples

``` r
path <- tempfile(fileext = ".csv")
ato_manifest_write(path)
unlink(path)
```
