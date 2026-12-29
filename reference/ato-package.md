# ato: tables of the Australian Taxation Office

Reads the tables that the Australian Taxation Office (ATO) publishes on
data.gov.au into data frames.

## Where to start

- People:
  [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
  for the headline figures, then by
  [postcode](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)
  and
  [occupation](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md).

- Companies:
  [`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md)
  by industry, size and type, and
  [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)
  by name.

- Any other table:
  [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md)
  lists the ATO's datasets and files, and
  [`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)
  reads one.

- Real terms and per head:
  [`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
  and
  [`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md).
  They need no internet.

## Before you use the numbers

- Amounts are in the dollars of their own year.

- An income year runs from 1 July to 30 June. `"2023-24"` ends on 30
  June 2024, and its tables came out in 2026.

- To protect privacy the ATO leaves out small groups or adds them to
  others, in rows such as `"NSW other"`.

- The ATO revises earlier years. A table that covers many years has
  newer figures for 2021-22 than the release for 2021-22 does.

## Downloads

Each file is downloaded once and saved. In every session the package
asks data.gov.au whether the ATO has changed the file since, and if so
downloads it again. If data.gov.au does not answer, you get the saved
copy, or else the Internet Archive's newest good copy, with a warning
that gives its date. If there is neither, you get an error.

Files are saved in `tools::R_user_dir("ato", "cache")`. For another
folder use `options(ato.cache_dir = "data/ato")`.
[`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md)
deletes them.

Every data frame has the address of the file it came from in
`attr(x, "source")`.

## See also

Useful links:

- <https://charlescoverdale.github.io/ato/>

- <https://github.com/charlescoverdale/ato>

- Report bugs at <https://github.com/charlescoverdale/ato/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
