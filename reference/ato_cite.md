# Cite a table or a file

Cite a table or a file

## Usage

``` r
ato_cite(x, style = c("text", "bibtex", "apa"), doi = NULL)
```

## Arguments

- x:

  A table from this package, or the address of a file or page.

- style:

  `"text"` (the default), `"bibtex"` or `"apa"`.

- doi:

  The DOI of a copy you have deposited, for example with
  [`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md).
  Leave it out if there is none.

## Value

Text. For a table it gives the day the file was downloaded, the start of
its SHA-256 digest, and the date set with
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)
if any. For an address it gives today's date as the day of access. A
table made from several files is cited with the address of the first and
the number of files.
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md)
lists them all.

## See also

Other reproducibility:
[`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md),
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
[`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md),
[`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md),
[`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md),
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)

## Examples

``` r
ato_cite(ato_crosswalk("budget"))
#> [1] "The Treasury. Tax receipts, cash, from the Final Budget Outcomes 2019-20 to 2025-26. Retrieved 2026-10-31 from https://archive.budget.gov.au. Licensed under CC BY 3.0 AU up to 2022-23, then CC BY 4.0. SHA-256 5f028ef45fe90d56."
ato_cite("https://data.gov.au/data/dataset/taxation-statistics-2023-24", style = "apa")
#> [1] "Australian Taxation Office. (n.d.). taxation-statistics-2023-24 [Data set]. Retrieved 2026-12-26, from https://data.gov.au/data/dataset/taxation-statistics-2023-24"
```
