# Label a session with a date

Records a date that is then written into the header of every table, into
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md)
and into
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md).
Use it to say which edition of the data an analysis is meant to be based
on.

## Usage

``` r
ato_snapshot(date)
```

## Arguments

- date:

  A date, or text such as `"2026-04-24"`. `NULL` removes it. Leave it
  out to see the date set.

## Value

The date, or `NULL` if there is none. Invisibly when setting it.

## Details

It is only a label. It does not fetch the data as they were on that
date: the ATO does not publish old versions of its files. To be able to
repeat an analysis, keep the files (see
[`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md))
and the manifest.

## See also

Other reproducibility:
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md),
[`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md),
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
[`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md),
[`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md),
[`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md)

## Examples

``` r
ato_snapshot("2026-04-24")
ato_snapshot()
#> [1] "2026-04-24"
ato_snapshot(NULL)
```
