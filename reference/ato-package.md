# ato: data of the Australian Taxation Office

Reads the tables that the Australian Taxation Office (ATO) publishes on
data.gov.au into data frames, from Taxation Statistics to the tax paid
by each large company.

## Where to start

- People:
  [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
  and by
  [postcode](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md),
  [occupation](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md),
  [age](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md),
  [sex](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md)
  and
  [state](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md).
  Study loans:
  [`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md).

- Companies:
  [`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md),
  [`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md),
  and by name in
  [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md),
  [`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md)
  and
  [`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md).
  Dealings with related parties abroad:
  [`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md).
  Small business benchmarks:
  [`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md).

- Superannuation funds and charities:
  [`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md),
  [`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md).

- Single taxes:
  [`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md),
  [`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
  [`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
  [`ato_excise()`](https://charlescoverdale.github.io/ato/reference/ato_excise.md),
  [`ato_fuel_tax_credits()`](https://charlescoverdale.github.io/ato/reference/ato_fuel_tax_credits.md),
  [`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md),
  [`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md).

- What is not collected:
  [`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)
  and
  [`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md).

- Anything else:
  [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md),
  [`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md)
  and
  [`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md).

## Before you use the numbers

- Amounts are in the dollars of their own year.
  [`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
  converts them.

- An income year runs from 1 July to 30 June. `"2023-24"` ends on 30
  June 2024, and most tables for it came out in 2026.

- To protect privacy the ATO leaves out small groups or adds them to
  others, and adds rows such as `"NSW other"`. Rows add up to the total,
  but a small group's own row can miss people.

- The ATO revises earlier years. A table that covers many years has
  newer figures for 2019-20 than the release for 2019-20 does.

- The ATO can replace a file after it is published.
  [`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md)
  and
  [`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md)
  record which file a result came from, and when it was read.

## Options

- `ato.cache_dir`: where downloaded files are kept. See
  [`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md).

- `ato.base_url`: where to look for data.gov.au. While that site is
  down, the Internet Archive has copies of many of its files:
  `options(ato.base_url = "https://web.archive.org/web/2026id_/https://data.gov.au")`.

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
