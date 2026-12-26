# The files used in this session

Every file that a function of this package has read since R was started,
or since
[`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md).
A file read several times is listed once.

## Usage

``` r
ato_manifest(format = c("df", "yaml", "json"))
```

## Arguments

- format:

  `"df"` for a data frame (the default), `"yaml"` or `"json"` for text.
  JSON needs the jsonlite package.

## Value

One row or entry per file: `url`, `title`, `publisher`, `resource_id`
and `package_id` (the identifiers of the file and its dataset on
data.gov.au), `licence`, `sha256`, `size_bytes`, `retrieved` (when it
was downloaded, in UTC), `snapshot_date` (see
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)),
`r_version` and `ato_version`.

## Details

The ATO corrects files after publication and overwrites some of them
each quarter or year, so an address alone does not say which data were
used. The SHA-256 digest does: two files with the same digest are the
same file. Keep the files themselves if you will need them again:
[`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md)
says where they are.

## See also

Other reproducibility:
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md),
[`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md),
[`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md),
[`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md),
[`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md),
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)

## Examples

``` r
ato_manifest()
#>  [1] url           title         publisher     resource_id   package_id   
#>  [6] licence       sha256        size_bytes    retrieved     snapshot_date
#> [11] r_version     ato_version  
#> <0 rows> (or 0-length row.names)
```
