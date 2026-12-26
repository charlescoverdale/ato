# ato

[![CRAN
status](https://www.r-pkg.org/badges/version/ato)](https://CRAN.R-project.org/package=ato)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/ato)](https://CRAN.R-project.org/package=ato)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/ato)](https://CRAN.R-project.org/package=ato)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/license/MIT)

Data of the Australian Taxation Office (ATO) in R: people’s tax by
postcode, occupation, age and state, companies’ tax by industry and by
name, superannuation funds, GST, fuel, fringe benefits, study loans and
the tax that goes uncollected.

The ATO publishes these as workbooks on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).
Their addresses, table numbers, layouts and column names change from
year to year. `ato` finds the right file, reads the right sheet and
gives back a data frame with the same names whatever the year.

## Installation

``` r

install.packages("ato")

# Or the development version, which this page describes
# install.packages("pak")
pak::pak("charlescoverdale/ato")
```

The version on CRAN (0.1.2) has serious faults that the development
version corrects. [NEWS](https://charlescoverdale.github.io/ato/news/)
lists them.

## Where the highest incomes are

``` r

library(ato)

p <- ato_individuals_postcode("2023-24")
p$mean_income <- p$taxable_income_or_loss / p$individuals_no

top <- p[p$individuals_no >= 1000, ]
top <- top[order(-top$mean_income), c("state", "sa4", "postcode", "individuals_no", "mean_income")]
head(as.data.frame(top), 5)
#>      state                      sa4 postcode individuals_no mean_income
#> 1698   VIC        Melbourne - Inner     3142           9933    277708.0
#> 47     NSW Sydney - Eastern Suburbs     2023           7814    250899.2
#> 54     NSW Sydney - Eastern Suburbs     2030          10094    246731.6
#> 2284    WA            Perth - Inner     6011           7150    239012.9
#> 51     NSW Sydney - Eastern Suburbs     2027           5966    238954.0
```

## Large companies with no tax to pay

Every year the ATO names the large companies that lodged a return, with
their income and tax. A company with no tax to pay is blank in its
report, and `NA` here.

``` r

large <- ato_top_taxpayers("2023-24")

nrow(large)
#> [1] 4110
mean(is.na(large$tax_payable))
#> [1] 0.276399

head(as.data.frame(large)[order(-large$tax_payable), c("name", "total_income", "tax_payable")], 5)
#>                                    name total_income tax_payable
#> 3161                      RIO TINTO LTD  52750986603  6252268070
#> 590                   BHP GROUP LIMITED  62528557496  6007654291
#> 1452                      FORTESCUE LTD  28380243392  3934268084
#> 867  CHEVRON AUSTRALIA HOLDINGS PTY LTD  19430282295  3515275856
#> 960      COMMONWEALTH BANK OF AUSTRALIA  61492803786  3434894484
```

No tax to pay does not mean that a company has done something wrong: it
may have made a loss, or be using losses of earlier years.

## Tax by industry

``` r

firms <- ato_companies("2023-24")
tax <- aggregate(net_tax ~ broad_industry, firms, sum)
tax$share <- round(tax$net_tax / sum(tax$net_tax), 3)
head(tax[order(-tax$net_tax), ], 5)
#>                                        broad_industry     net_tax share
#> 2                                           B. Mining 47290613157 0.327
#> 11                K. Financial and Insurance Services 30281603331 0.209
#> 6                                  F. Wholesale Trade 10349826258 0.072
#> 13 M. Professional, Scientific and Technical Services  9395064652 0.065
#> 3                                    C. Manufacturing  8647133666 0.060
```

## Several years, in today’s money

Give several years to get them in one table.
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
takes out inflation.

``` r

loans <- as.data.frame(ato_help("help", "age"))
young <- loans[loans$age_range == "20-29", ]
young <- aggregate(cbind(debt, debtors_no) ~ year, young, sum)
young$mean_debt <- young$debt / young$debtors_no
young$real <- ato_deflate(young$mean_debt, young$year, base = "2024-25")
young[young$year %in% c("2005-06", "2014-15", "2024-25"), c("year", "mean_debt", "real")]
#>       year mean_debt     real
#> 1  2005-06  12556.97 20858.85
#> 10 2014-15  21626.72 28390.14
#> 20 2024-25  31726.50 31726.50
```

## What there is

| Topic | Functions |
|----|----|
| People | [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md), [`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md), [`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md), [`ato_individuals_age()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md), [`ato_individuals_sex()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md), [`ato_individuals_state()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md), [`ato_medicare_levy()`](https://charlescoverdale.github.io/ato/reference/ato_medicare_levy.md) |
| Study loans | [`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md) |
| Companies by group | [`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md), [`ato_industry()`](https://charlescoverdale.github.io/ato/reference/ato_industry.md), [`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md), [`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md) |
| Companies by name | [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md), [`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md), [`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md) |
| Funds and charities | [`ato_super_funds()`](https://charlescoverdale.github.io/ato/reference/ato_super_funds.md), [`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md) |
| Single taxes | [`ato_gst()`](https://charlescoverdale.github.io/ato/reference/ato_gst.md), [`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md), [`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md), [`ato_excise()`](https://charlescoverdale.github.io/ato/reference/ato_excise.md), [`ato_fuel_tax_credits()`](https://charlescoverdale.github.io/ato/reference/ato_fuel_tax_credits.md), [`ato_prrt()`](https://charlescoverdale.github.io/ato/reference/ato_prrt.md) |
| Tax not collected | [`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md), [`ato_tax_expenditures()`](https://charlescoverdale.github.io/ato/reference/ato_tax_expenditures.md) (from the Treasury) |
| Any other file | [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md), [`ato_meta()`](https://charlescoverdale.github.io/ato/reference/ato_meta.md), [`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md) |
| Real terms, per head, checks | [`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md), [`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md), [`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md), [`ato_crosswalk()`](https://charlescoverdale.github.io/ato/reference/ato_crosswalk.md) |
| Column names | [`ato_harmonise()`](https://charlescoverdale.github.io/ato/reference/ato_harmonise.md), [`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md), [`ato_schema_map()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md) |
| Records of what was used | [`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md), [`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md), [`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md), [`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md), [`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md), [`ato_deposit_zenodo()`](https://charlescoverdale.github.io/ato/reference/ato_deposit_zenodo.md) |
| Saved files | [`ato_cache_info()`](https://charlescoverdale.github.io/ato/reference/ato_cache_info.md), [`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md) |

Tables from Taxation Statistics start in 2011-12, the first release with
a file for each table. Not every table is in every release: a missing
one is an error that says so.

## Before you use the numbers

- **Amounts are in the dollars of their year.** Use
  [`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
  before comparing years.
- **The ATO hides small groups.** It leaves them out, or puts them in
  rows such as “NSW other”.
- **The ATO revises old years.** A table that covers many years has
  newer figures for 2019-20 than the 2019-20 release has.
- **These are not the budget’s totals.** They follow the income year
  that a return is for, and the budget counts cash as it comes in.
  [`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md)
  shows the two side by side.

## If data.gov.au is down

Files that you have already used are kept on your computer, and still
work. For others, the Internet Archive has copies of many:

``` r

options(ato.base_url = "https://web.archive.org/web/2026id_/https://data.gov.au")
```

The results on this page were made that way, in December 2026, when
data.gov.au was not answering.

## Guides

- [Three questions the data can
  answer](https://charlescoverdale.github.io/ato/articles/canonical-replications.html):
  incomes by area, companies’ tax rates, and the tax gap
- [Several years at
  once](https://charlescoverdale.github.io/ato/articles/panel-and-reconcile.html):
  changes of names and definitions, inflation, population, and the
  budget
- [Saying exactly what you
  used](https://charlescoverdale.github.io/ato/articles/reproducibility.html):
  citations, digests, and a deposit on Zenodo
- [How the package reads the ATO’s
  files](https://charlescoverdale.github.io/ato/articles/methodology.html),
  and how it was checked
- [Working with samples of individual
  returns](https://charlescoverdale.github.io/ato/articles/interop-grattan-taxstats.html)

## Related packages

| Package | What it does |
|----|----|
| [`grattan`](https://CRAN.R-project.org/package=grattan) | Calculates Australian income tax and transfers |
| [`taxstats`](https://github.com/HughParsonage/taxstats) | The ATO’s samples of individual returns |
| [`readabs`](https://CRAN.R-project.org/package=readabs) | Data of the Australian Bureau of Statistics |
| [`readrba`](https://CRAN.R-project.org/package=readrba) | Data of the Reserve Bank of Australia |
| [`hmrc`](https://github.com/charlescoverdale/hmrc) | The same idea for the United Kingdom’s tax statistics |
| [`inequality`](https://github.com/charlescoverdale/inequality) | Measures of inequality and poverty |

## Licence and citation

The ATO publishes the data under Creative Commons Attribution licences,
2.5 Australia or 3.0 Australia. Each table says which when it is
printed.
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md)
writes the reference.

The package is not made or endorsed by the ATO. Its code is under the
MIT licence. To cite it, see `citation("ato")`.

Please report problems at
<https://github.com/charlescoverdale/ato/issues>.
