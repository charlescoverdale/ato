# Saying exactly what you used

The ATO adds and replaces files after a release comes out. The release
of Taxation Statistics for 2023-24 was first published in April 2026 and
last changed in November. So “downloaded from data.gov.au” is not enough
for someone else to repeat your work. This guide shows how to record
which files you used, and how to keep them.

The addresses below are those of the Internet Archive, because
data.gov.au was down when this page was made. Usually you will see
data.gov.au’s own.

## Every table knows its source

``` r

library(ato)
ato_manifest_clear()

gst <- ato_gst("2023-24")
print(gst[1:3, ])
#> # Title:     GST, wine equalisation tax and luxury car tax by year, 2023-24
#> # Source:    https://web.archive.org/web/2026id_/https://data.gov.au/data/dataset/faea4485-f407-457d-97f8-3f0822ccd654/resource/b2374549-6ca0-4783-8e6e-6c21656ea0ec/download/ts24gst01gstwetlctbyyearmonth.xlsx
#> # Licence:   CC BY 2.5 AU
#> # Retrieved: 2026-12-26
#> # SHA-256:   acd0c8b2b7a1c3f0...
#> # Size:      3 rows, 6 columns
#> 
#>      year                                section                             item unit
#> 1 2023-24 GST > Tax Office processed liabilities                Gross GST payable   $m
#> 2 2023-24 GST > Tax Office processed liabilities                Input tax credits   $m
#> 3 2023-24 GST > Tax Office processed liabilities Deferred GST payments on imports   $m
#>    value row
#> 1 441023   1
#> 2 402342   2
#> 3  40608   3
```

`SHA-256` is a digest of the file: change one byte of the file and the
digest is different. If your digest and a colleague’s are the same, you
have the same file.

[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md)
writes the reference:

``` r

ato_cite(gst)
#> [1] "Australian Taxation Office. GST, wine equalisation tax and luxury car tax by year, 2023-24. Retrieved 2026-12-26 from https://web.archive.org/web/2026id_/https://data.gov.au/data/dataset/faea4485-f407-457d-97f8-3f0822ccd654/resource/b2374549-6ca0-4783-8e6e-6c21656ea0ec/download/ts24gst01gstwetlctbyyearmonth.xlsx. Licensed under CC BY 2.5 AU. SHA-256 acd0c8b2b7a1c3f0."
cat(ato_cite(gst, "bibtex"))
#> @misc{ato_gst_wine_equalisation_tax_and_luxury_car_tax_by_year_2023_24_20261226,
#>   author = {{Australian Taxation Office}},
#>   title = {{GST, wine equalisation tax and luxury car tax by year, 2023-24}},
#>   note = {Retrieved 2026-12-26; Licensed under CC BY 2.5 AU; SHA-256 acd0c8b2b7a1c3f0},
#>   url = {https://web.archive.org/web/2026id_/https://data.gov.au/data/dataset/faea4485-f407-457d-97f8-3f0822ccd654/resource/b2374549-6ca0-4783-8e6e-6c21656ea0ec/download/ts24gst01gstwetlctbyyearmonth.xlsx},
#>   urldate = {2026-12-26}
#> }
```

Joining or summarising a table makes a new one that does not have the
source. Cite the table you started with.

## The list of files behind a piece of work

The package keeps a list of every file that it read in the session.
Clear it at the top of a script, as above, and write it out at the end.

``` r

top <- ato_top_taxpayers("2023-24")

files <- ato_manifest()
data.frame(title = files$title, licence = files$licence, digest = substr(files$sha256, 1, 12), read = files$retrieved)
#>                                                                                title
#> 1 Taxation Statistics 2023-24, GST, wine equalisation tax and luxury car tax by year
#> 2                                          Report of entity tax information, 2023-24
#>        licence       digest                 read
#> 1 CC BY 2.5 AU acd0c8b2b7a1 2026-12-26T21:11:53Z
#> 2 CC BY 3.0 AU 6b47837efab9 2026-12-26T21:16:14Z
```

``` r

path <- file.path(tempdir(), "files.csv")
ato_manifest_write(path)
```

The name decides the format: `.csv`, `.yaml` or `.json`.

`ato_snapshot("2026-12-01")` adds a date of your choice to the list and
to citations, such as the date you froze the data for a paper. It is
only a label. It does not fetch the files as they were on that day.

## Has the file changed?

To check later, or on another computer, get the data again and compare
digests:

``` r

before <- utils::read.csv(path)
now <- ato_manifest()
all(before$sha256 == now$sha256[match(before$url, now$url)])
#> [1] TRUE
```

The package keeps downloaded files and uses them until the catalogue
says that the ATO has changed them.
[`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md)
makes sure that you get fresh copies.

## Keeping the files

The licences let you share the files if you say where they come from.
The best safeguard is to deposit them with your paper.
[`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md)
puts the files that you used, and the list of them, in a draft on
[Zenodo](https://zenodo.org), which gives the deposit a DOI. Without
`upload = TRUE` it sends nothing and shows what it would send:

``` r

deposit <- ato_deposit_zenodo()
basename(deposit$files$name)
#> [1] "ts24gst01gstwetlctbyyearmonth.xlsx"                     
#> [2] "2023-24-corporate-report-of-entity-tax-information.xlsx"
#> [3] "manifest.csv"
cat(strwrap(deposit$payload$metadata$description, 88), sep = "\n")
#> Files published by the Australian Taxation Office, as downloaded 2026-12-26: Taxation
#> Statistics 2023-24, GST, wine equalisation tax and luxury car tax by year (CC BY 2.5
#> AU); Report of entity tax information, 2023-24 (CC BY 3.0 AU). The manifest gives the
#> address, licence, time of download and SHA-256 digest of each file. Collected with the
#> R package ato, version 0.1.2.9000.
```

To make the draft you need an account and a token from Zenodo, in the
environment variable `ZENODO_TOKEN`:

``` r

deposit <- ato_deposit_zenodo(
  title = "Tax data for my paper",
  creators = list(list(name = "Smith, Jane")),
  upload = TRUE
)
deposit$url
```

The draft is private until you publish it on Zenodo’s site. Then cite it
with its DOI, `ato_cite(gst, doi = deposit$doi)`.
