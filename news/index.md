# Changelog

## ato (development version)

### Corrected references

Every reference in the help pages was looked up. These were wrong:

- The Corporate Tax Transparency data are published under section 3C of
  the Taxation Administration Act 1953. The help and README said “Part
  5-25”.
- [`ato_fuel_tax_credits()`](https://charlescoverdale.github.io/ato/reference/ato_fuel_tax_credits.md)
  gave the wrong authors for “Fossil fuel subsidies in Australia”. It is
  by Campbell, Littleton and Armistead.
- [`ato_whm()`](https://charlescoverdale.github.io/ato/reference/ato_whm.md)
  cited a “Working Holiday Maker Reform Act 2016”. The rate is set by
  the Income Tax Rates Amendment (Working Holiday Maker Reform) Act
  2016. 
- [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)
  called Treasury’s 2013 discussion paper an exposure draft.
- Reports that say nothing about the function citing them are gone,
  among them Productivity Commission inquiries on migration and health.

ANZSIC, the industry classification, has no 2020 edition.
[`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md)
no longer warns that releases from 2022-23 use one, and the help for
`ato_crosswalk("anzsic")` says that its two sets of columns are the
same.

### Bug fixes

- [`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md)
  deletes only files that ato downloaded. If you had pointed
  `options(ato.cache_dir = )` at a folder that held your own work, it
  deleted everything in it, including subfolders. The default cache
  folder was never affected.
  [`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md)
  counts the same files.

- `ato_crosswalk("erp")` now includes 30 June 2026 (2025-26: 27,991
  thousand), from the ABS’s June 2026 estimated resident population
  release. Per-capita calculations for 2025-26 previously had no
  population to divide by. Earlier years are unchanged.

- When data.gov.au’s search index is down, `year = "latest"` now says
  how to carry on: pass an explicit year such as `"2023-24"`. On
  2026-12-15 the index listed one ATO package of dozens while every
  Taxation Statistics release still opened by name, so the error left
  users with no way forward although their data was available.

- A failed request to data.gov.au is no longer reported as a missing
  dataset. `ato_ckan_package()`, behind every function that reads a
  Taxation Statistics release, said “Package not found” for any non-200
  response, so a server error or gateway timeout while data.gov.au was
  degraded looked like a renamed dataset. Only a 404 now gives that
  message; other statuses report the HTTP status and suggest retrying.

- The same applies to every lookup that falls back when a dataset is
  missing. On 2026-12-14 `year = "latest"` failed with “Could not find
  any Taxation Statistics packages” while data.gov.au was down, and
  [`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md),
  [`ato_compliance()`](https://charlescoverdale.github.io/ato/reference/ato_compliance.md)
  and
  [`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)
  caught any search failure and reported the dataset as not published.
  An outage (no connection, a timeout, a non-200 status, or a search
  that returns nothing at all) now gives an error saying data.gov.au may
  be temporarily unavailable, with class `ato_unavailable`; a missing
  package has class `ato_not_found`. When the catalogue answers but has
  no `taxation-statistics-YYYY-YY` release, the error now says the ATO
  may have renamed its releases.

- Requests no longer hang for many minutes while data.gov.au is
  degraded. Retries honoured any `Retry-After` header in full, and one
  [`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md)
  call ran for over 30 minutes on 2026-12-14. Waits between retries are
  now capped at 60 seconds in total, and a connection that takes over 20
  seconds to open is abandoned.

## ato 0.1.2

CRAN release: 2026-11-01

Data-correctness release. The three reference tables bundled for
deflating, per-capita conversion and reconciliation did not match the
sources they cited. Each is now built by a script in `data-raw/` from
the published source, and covers more years.

- **CPI**
  ([`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)):
  the bundled financial-year CPI was not the ABS series. 2011-12, the
  stated base, read 99.2 rather than 100, and 2022-23 read 132.9 against
  the ABS’s 131.4, so real-terms conversions were off by up to about 1.5
  per cent (more before 2000). It is now the mean of the four quarterly
  All groups CPI index numbers (weighted average of eight capital
  cities) from the ABS Data API, referenced to 2011-12 = 100, and runs
  to 2025-26 (previously 2023-24).

- **Population**
  ([`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md)):
  estimated resident population is now the ABS’s current series, which
  includes the revisions after the 2021 Census; several years moved by
  30,000 to 70,000 people. It runs to June 2025 (previously June 2024).

- **Budget reference totals**
  ([`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md)):
  the bundled values did not match the Final Budget Outcome tables they
  cited (company tax 2023-24: 129.2 against the FBO’s 141.2 billion;
  individuals 2022-23: 316.4 against 296.7 billion). They are now read
  from each FBO’s cash receipts table, 2019-20 to 2025-26, with the
  edition and table number in the `source` column. Measures:
  `individuals_income_tax_net`, `company_tax_net`, `gst_net`,
  `fringe_benefits_tax`, `superannuation_fund_taxes`,
  `fuel_excise_and_customs`, `excise_and_customs_duty` and
  `taxation_receipts`. `fuel_excise_net` (net of fuel tax credits) is
  replaced by `fuel_excise_and_customs`: the FBO reports fuel excise
  gross, and fuel tax credits are payments, not receipts. The
  `superannuation_guarantee_contribution` row, an unsourced indicative
  figure, is removed.

### Wide tables are usable without cleanup

The year-by-year tables (for example
[`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md)
and
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md))
came back with problems carried over from the spreadsheets:

- Footnote markers stuck to year headers, so “2000-01” with note 2
  became the column `2000_012`. They are now stripped.
- The label and unit columns had empty names, which tibbles and dplyr
  reject. They are now `x1`, `x2` and so on, by position.
- Year columns were text, because the ATO’s lowercase `"na"` (not
  available) was not among the suppression tokens converted to `NA`. It
  now is, and year columns whose entries are all numbers are numeric.
  Identifier columns such as postcodes are left as text, keeping their
  leading zeros.

**Results change** for
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md),
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md)
and
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md);
the old values were wrong.

## ato 0.1.1

CRAN release: 2026-09-08

Bug-fix release. Version 0.1.0 could not reach the current ATO release,
and several functions returned the wrong table without saying so.
Everything below is a fix; no user-facing arguments changed except where
noted.

### Examples now fail gracefully when Zenodo is unreachable

Every `\donttest{}` example that reaches Zenodo is wrapped in
[`try()`](https://rdrr.io/r/base/try.html). 1 block was affected. CRAN
runs these in its additional-issues donttest check, on build machines
the upstream host routinely refuses or rate-limits, and an example that
could not reach it was an ERROR rather than a printed condition. The
`options(op)` cache restore stays outside the
[`try()`](https://rdrr.io/r/base/try.html) so it runs either way.

This is the CRAN Repository Policy requirement that a package using an
internet resource fail gracefully when the resource is unavailable. It
is the rule obr was archived under on 2026-08-22.

### Data currency

- The ATO published Taxation Statistics 2023-24 in June 2026.
  `year = "latest"` now resolves to it. Documentation that named 2022-23
  as the newest release has been updated, and the “latest” wording no
  longer hardcodes a year.

### Resolution fixes

- `ato_ckan_search()` joined the organisation filter and the query terms
  with a `+`, which `URLencode(reserved = TRUE)` escaped to `%2B`. Solr
  read that as a literal character, so every filtered catalogue search
  returned zero results. This broke `year = "latest"`, the default
  argument on 27 exported functions, for every one of them. The terms
  are now joined with a space.

- `ato_fetch_xlsx()` read sheet 1 of each workbook. Nearly every ATO
  workbook opens with a “Notes” or “Information” sheet and puts the
  table on the second, so most functions returned front matter rather
  than data. Front-matter sheets are now detected by name and skipped.
  [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
  returns 846 rows instead of 17;
  [`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md)
  3,771 instead of 16;
  [`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md)
  1,187 instead of 16.

- `ato_ckan_resolve()` returned the first resource matching a single
  regex, in package order. The Snapshot workbooks sit at positions 2 to
  8 of a Taxation Statistics package and their filenames contain
  “postcode” and “occupation”, so they shadowed the detailed Individuals
  tables at positions 20 to 47. It now accepts a priority vector of
  patterns plus an `exclude` regex. Affected functions and the tables
  they were returning:

  | Function | Was | Now |
  |----|----|----|
  | [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md) | Snapshot 1 (historical tax rates) | Individuals 1 |
  | [`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md) | Snapshot 7 (49 rows) | Individuals 6 (5,254 rows) |
  | [`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md) | Snapshot 7 | Individuals 14 |
  | [`ato_individuals_sex()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_sex.md) | Individuals 2 (matched “…method**sex**…”) | Individuals 3 |
  | [`ato_individuals_state()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_state.md) | Snapshot 7 | Individuals 4 |
  | [`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md) | Individuals 1 (no Medicare columns) | Individuals 3 |

### Column matching

- `ato_find_col()` matched column names exactly, so ATO footnote markers
  defeated it: the postcode table’s state column is `state_territory1`,
  not `state_territory`. Filters therefore did nothing and returned
  unfiltered data with only a warning. Matching now also accepts a
  trailing footnote digit (`broad_industry2`) and the variant as a
  leading token (`occupation_unit_group1`).
  `ato_individuals_postcode(state = "NSW")` returns 1,250 rows rather
  than all 5,254.

- Column lookups now happen only when a filter is actually requested,
  and a requested filter that cannot be applied warns that the data is
  being returned unfiltered rather than reporting a missing column and
  continuing quietly.

### Datasets that moved

- [`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
  [`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md)
  and
  [`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md)
  searched for standalone packages that have never existed on
  data.gov.au. All three are table families inside Taxation Statistics
  and now resolve there.

- `ato_fuel_tax_credits(by = "industry")` looked in the Excise Data
  package, which has never carried the industry table. It now reads
  Excise Table 4 of Taxation Statistics. `by = "fuel"` and
  `by = "period"` read the historical FTC rate schedule from Excise
  Data.

- [`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)
  looked for a resource named after the year. The ATO has replaced the
  per-year workbooks with a single dated notifications register covering
  all signatories and years, which is now returned, with a message when
  a requested year cannot be honoured.

### Functions that never had a data source

These aborted or returned an unrelated table. They now abort with an
accurate explanation and a pointer to the real source, and are
candidates for removal in a later release.

- [`ato_whm()`](https://charlescoverdale.github.io/ato/reference/ato_whm.md):
  no Working Holiday Maker resource exists in any ATO package on
  data.gov.au, current or archived.
- [`ato_division293()`](https://charlescoverdale.github.io/ato/reference/ato_division293.md):
  Division 293 is not published as a labelled series. 0.1.0 fell back to
  Individuals Table 3 and titled the result “ATO Division 293”.
- [`ato_compliance()`](https://charlescoverdale.github.io/ato/reference/ato_compliance.md):
  the ATO annual report is a PDF on ato.gov.au, not open data.

### Back catalogue

- The front-matter sheet test matched the whole sheet name, so it caught
  “Notes” (28 workbooks) but not “Title & notes” (6) or “Individuals Tax
  Title & Notes” (2). Every release up to 2015-16 was therefore still
  parsing its title page instead of the data. Now matched as whole words
  anywhere in the name, which leaves genuine data sheets alone (the
  pre-2010 GST workbooks open on a sheet named for the income year,
  e.g. “2000-01”). `ato_individuals_postcode(year = "2011-12")` returns
  5,067 rows instead of 14.

- [`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md)
  matched `fund0[1-4]` only. Releases up to 2012-13 used a single
  unpadded digit (`taxstats2012fund1apraselecteditemsbyyear.xls`), so
  those two years errored. Both now return ~200 rows.

- Net effect: all six core series now resolve across every release from
  2011-12 to 2023-24, verified year by year.

### Corporate Tax Transparency

- [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)
  ignored its `year` argument when reading the workbook. Each CTT
  release carries late amendments for earlier income years alongside the
  headline year, so the 2023-24 request returned 4,198 rows spanning
  2023-24, 2022-23 and 2021-22. It now filters on `income_year` and
  returns the 4,110 rows the ATO published for 2023-24, reporting how
  many amendment rows were dropped.

### DESCRIPTION

- The package Description advertised Division 293, compliance, and
  Working Holiday Maker aggregates. Those are exactly the three series
  with no data source behind them, and they now abort. Removed from the
  Description, which had been promising data the package cannot supply.

### Metadata and links

- `Language` in DESCRIPTION was `en-US` while the prose is British
  English throughout. Set to `en-GB`, which clears 53 spurious
  spell-check hits (behaviour, catalogue, harmonisation, licence,
  modelling, organisation and similar). `inst/WORDLIST` refreshed
  against the remaining acronyms, surnames and package names;
  `spelling::spell_check_package()` is now clean.

- [`ato_international()`](https://charlescoverdale.github.io/ato/reference/ato_international.md)
  cited `oecd.org/tax/tax-policy/revenue-statistics.htm`, which OECD has
  since deleted (HTTP 410). Repointed at Revenue Statistics 2025. The
  410 was invisible to automated URL checking because oecd.org returns
  403 to every request from a non-browser client, valid path or not.

### README

- Every code example is now executed against live data before release.
  The postcode example referenced `number_of_individuals` and
  `taxable_income_average`, neither of which exists in Individuals Table
  6, so it could never have run; it now uses the real columns and
  derives the mean.
- Dataset count corrected from 42 to 43.
- Coverage corrected from “1994-95 - present” to “2011-12 - present”.
  The 2009-10 and 2010-11 packages ship only a PDF, an index and a ZIP,
  and 1994-95 to 2008-09 is a separate legacy bundle, so the
  detailed-table functions cannot reach any of them.

### Tests

- Added `test-resolution.R`. Most of it is offline: query encoding,
  resource-resolution priority and exclusion against a mocked package,
  and column matching. One live test asserts that `year = "latest"`
  resolves to a well-formed, current release slug. It is deliberately
  not behind `ATO_LIVE_TESTS`, because every existing live test pinned
  an explicit year and sat behind that opt-in gate, which is why none of
  them noticed that the default argument was broken.

## ato 0.1.0

CRAN release: 2026-04-28

Initial CRAN submission. First public release. Provides R access to
Australian Taxation Office public datasets via the data.gov.au
Comprehensive Knowledge Archive Network (CKAN) API, with
reproducibility, harmonisation, and interop tooling.

### Data-access functions

#### Discovery

- [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md):
  list all ATO datasets on data.gov.au with their resources, licences,
  and modification dates.
- [`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md):
  generic resource downloader with local cache.

#### Individuals

- [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md):
  Taxation Statistics Individual snapshot (Table 1).
- [`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md):
  individual tax return items by postcode and state (Individuals Table
  6). Accepts a vector of years (e.g. `year = 2018:2022`) and returns a
  stacked panel with a `year` column.
- [`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md):
  individual tax return items by occupation (ANZSCO), sex, and income
  range.
- [`ato_individuals_age()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md),
  [`ato_individuals_sex()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_sex.md),
  [`ato_individuals_state()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_state.md):
  demographic cuts.

#### Companies and superannuation

- [`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md):
  Company Taxation Statistics across all nine Company Tables via
  `table = ...`: snapshot, key_items_by_size, entity_type, industry
  (default), industry_by_size, sub_industry, taxable_status, source,
  expenses.
- [`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md):
  APRA-regulated superannuation fund and Self-Managed Superannuation
  Fund (SMSF) aggregates.

#### Other entities, transparency, and aggregates

- [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md):
  Corporate Tax Transparency release with sheet switch between
  `income_tax` and `prrt` (Petroleum Resource Rent Tax filers).
- [`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md):
  Goods and Services Tax tables and Activity Statement Ratios.
- [`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md):
  industry-level aggregates derived from Individual and Company tables.

#### Integrity, incentives, and international

- [`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md):
  annual Tax Gap estimates across tax heads (individuals, small
  business, large corporate, GST, excise, PRRT, superannuation
  guarantee). Treasury cites this series in every MYEFO.
- [`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md):
  Research and Development Tax Incentive claimants, expenditure, and
  offset data.
- [`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md):
  International Related Party Dealings across annual packages from
  2019-20 (Table 1 totals, Table 2 by jurisdiction, Table 3 chart-data
  index). Core BEPS and transfer-pricing dataset.

#### Excise, small business, and education loans

- [`ato_excise()`](https://charlescoverdale.github.io/ato/reference/ato_excise.md):
  excise rate schedule, Fuel Tax Credit rates, beer clearances, and
  spirits and other excisable beverages.
- [`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md):
  Small Business Benchmarks (industry-specific cost-to-turnover and
  related ratios).
- [`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md):
  Study and Training Support Loan statistics covering HELP, AASL
  (Australian Apprenticeship Support Loans), and VSL (VET Student
  Loans).

#### Extended coverage

- [`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md):
  Treasury Tax Expenditures and Insights Statement (TEIS).
- [`ato_fuel_tax_credits()`](https://charlescoverdale.github.io/ato/reference/ato_fuel_tax_credits.md):
  FTC claims and rates.
- [`ato_division293()`](https://charlescoverdale.github.io/ato/reference/ato_division293.md):
  Division 293 additional contributions tax data.
- [`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md):
  Petroleum Resource Rent Tax aggregates.
- [`ato_compliance()`](https://charlescoverdale.github.io/ato/reference/ato_compliance.md):
  ATO compliance activity statistics.
- [`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md):
  Medicare Levy Surcharge aggregates.
- [`ato_whm()`](https://charlescoverdale.github.io/ato/reference/ato_whm.md):
  Working Holiday Maker tax filings.

#### Sibling helpers

- [`ato_state_tax()`](https://charlescoverdale.github.io/ato/reference/ato_state_tax.md):
  ABS 5506.0 state and territory taxation.
- [`ato_international()`](https://charlescoverdale.github.io/ato/reference/ato_international.md):
  OECD Revenue Statistics.
- [`ato_rba()`](https://charlescoverdale.github.io/ato/reference/ato_rba.md):
  RBA H1 Commonwealth Government Receipts.

### Reproducibility spine

- [`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md):
  pin a session snapshot date, recorded in every `ato_tbl` provenance
  header, manifest entry, and citation.
- [`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md):
  SHA-256 digest of a file or in-memory object. Cached downloads carry a
  sidecar hash verified on every cache hit; drift warns with both hash
  prefixes.
- [`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
  [`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md),
  [`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md):
  session registry of every fetch (URL, CKAN IDs, SHA-256, size,
  timestamp, snapshot pin, R and ato versions). Output as data frame,
  YAML, JSON, or CSV for paper appendices.
- [`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md):
  stage a Zenodo deposit payload for the session manifest. Dry run by
  default; call with `upload = TRUE` and a `ZENODO_TOKEN` to mint a DOI.
- [`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md):
  citation helper producing plain text, BibTeX, or APA output from an
  `ato_tbl` or URL, with optional SHA-256 digest, snapshot date, and
  `doi =` argument.

### Harmonisation and reconciliation

- [`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md):
  bundled classification and reference tables (ANZSIC 2006 to 2020,
  ANZSCO 2013 to 2021, postcode-state anchors, ABS CPI annual, ABS ERP
  annual, Final Budget Outcome reference totals).
- [`ato_harmonise()`](https://charlescoverdale.github.io/ato/reference/ato_harmonise.md):
  rename columns to canonical names across multi-year panels using
  `ATO_COL_VARIANTS`.
- [`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md):
  compare an aggregate against the published Final Budget Outcome figure
  for the same year and measure; warns on gaps above 5 per cent.
- [`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md):
  nominal AUD to real AUD in a base year using bundled ABS CPI.
- [`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md):
  divide by ABS ERP.

### Microdata bridge

- [`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md):
  rename columns between ATO aggregate schema and the `taxstats` 2 per
  cent microdata sample schema, in either direction.
- [`ato_schema_map()`](https://charlescoverdale.github.io/ato/reference/ato_schema_map.md):
  return the full column-name mapping.

### Utilities

- [`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md),
  [`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md):
  cache management.

### Data handling

- ATO confidentiality-suppression tokens (`np`, `n.p.`, `*`, and others)
  are coerced to `NA` by `ato_fetch_csv()` and `ato_fetch_xlsx()` so
  numeric columns stay numeric.
- XLSX header auto-detection: scans up to 15 rows to find the
  column-header row, handling ATO workbooks that lead with a title,
  narrative, or Notes sheet.
- Every returned `ato_tbl` carries provenance attributes (source URL, CC
  licence, retrieval time, title) exposed via
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md).

### Vignettes

- Reproducibility workflow (snapshot, manifest, SHA-256, Zenodo
  deposit).
- Panels, harmonisation, reconciliation, real terms, per capita.
- Interop with `grattan` and `taxstats`: costing a hypothetical reform.
- Canonical replications: top 1 per cent income share, corporate ETR by
  industry, tax gap trend, HELP debt by age cohort.

### Data source

Data is published by the Australian Taxation Office on data.gov.au and
ato.gov.au. Most Taxation Statistics datasets are licensed under
Creative Commons Attribution 2.5 Australia; Corporate Tax Transparency
and the Voluntary Tax Transparency Code are licensed under Creative
Commons Attribution 3.0 Australia. All downloads are cached locally on
first use.
