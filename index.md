# ato

Read the Australian Taxation Office’s statistics on people and companies
into R.

## The ATO counts 16 million tax returns, then renumbers the tables

Every year the Australian Taxation Office (ATO) adds up the tax returns
of 16.6 million people and 1.3 million companies, and publishes the
result. You can look up the average income in your postcode, what
surgeons earn, how much tax mining pays, and the tax bill of every large
company by name. All of it is free.

The catch is that each year is a new set of about a hundred workbooks on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice),
and they do not stay still:

- **The addresses change.** They contain random codes, so last year’s
  link does not lead to this year’s file
- **The numbers of the tables change.** Occupations were Table 13 of the
  Individuals tables up to 2012-13 and have been Table 14 since. Table 5
  of the Companies tables held financial ratios in 2015-16 and has
  industries by year now
- **The headings change.** They pick up footnote numbers, new wording
  and the odd spelling mistake
- **Some tables count things three times.** Older ones have rows of
  totals among the industries. Add up the company tax in the 2013-14
  table and you get AUD 200.7 billion. Companies paid AUD 66.9 billion

`ato` finds the right file by what it holds, reads the right sheet,
leaves out the totals, and gives you a data frame with the same names
every year.

## How is this different from what already exists?

You can read the files yourself. For one table and one year that looks
like this:

``` r

# Without ato
api <- "https://data.gov.au/data/api/3/action/package_show?id=taxation-statistics-2023-24"
files <- jsonlite::fromJSON(api)$result$resources
url <- files$url[grepl("individual06.*postcode", files$url)]
download.file(url, "postcodes.xlsx", mode = "wb")
readxl::excel_sheets("postcodes.xlsx")              # which one is it?
x <- readxl::read_excel("postcodes.xlsx", sheet = 3, skip = 1)
# ... clean 160 column names, put the zero back in 0800, repeat for each year ...

# With ato
x <- ato_individuals_postcode("2023-24")
```

Hugh Parsonage’s packages do a different job.
[grattan](https://CRAN.R-project.org/package=grattan) calculates income
tax and works out what a change in policy would cost.
[taxstats](https://github.com/HughParsonage/taxstats) has the ATO’s
samples of single tax returns, and was last updated in 2019. Use those
to model a policy, and `ato` for the published totals.
[publicdataau](https://CRAN.R-project.org/package=publicdataau) is
general: it finds and downloads the Australian government data that
publicdata.au republishes.

## Installation

``` r

install.packages("ato")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/ato")
```

This page describes the development version. The [change
log](https://charlescoverdale.github.io/ato/news/) lists what differs
from the version on CRAN, which gives wrong tables in several places.

## Examples

Who pays tax in Australia? Each example adds a piece to the answer.

### 1. How much income tax is there for each Australian?

[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md)
has the headline figures. With `history = TRUE` it gives every year
since 1978-79.
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
takes out inflation and
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md)
divides by the population. Their tables start in 1994-95.

``` r

library(ato)

x <- ato_individuals("2023-24", history = TRUE)
tax <- x[x$item == "Net tax" & x$unit == "$" & x$year >= "1994-95", c("year", "value")]
tax$real <- ato_deflate(tax$value, tax$year, base = "2023-24")
tax$per_head <- ato_per_capita(tax$real, tax$year)

start <- as.integer(substr(tax$year, 1, 4))
par(mar = c(2.5, 4.5, 2.5, 1), las = 1, bty = "l")
plot(start, tax$per_head / 1000, type = "l", lwd = 2, col = "#1f4e79", ylim = c(0, 14), yaxs = "i",
     xlab = "", ylab = "AUD thousand", xaxt = "n")
axis(1, start[start %% 5 == 3], tax$year[start %% 5 == 3])
title("Net income tax for each resident, in 2023-24 prices", adj = 0, font.main = 1)
```

![Line chart of the net income tax of people in Australia for each
resident, in 2023-24 prices, from 1994-95 to
2023-24.](reference/figures/README-per-head-1.png)

After inflation, income tax comes to AUD 12,117 for each resident in
2023-24, against AUD 6,109 in 1994-95. That includes the Medicare levy.
Everybody counts as a resident here, children too.

### 2. Which postcodes have the highest incomes?

``` r

p <- ato_individuals_postcode("2023-24")
p$mean_income <- round(p$taxable_income_or_loss / p$individuals_no)

top <- p[p$individuals_no >= 1000, ]
top <- top[order(-top$mean_income), c("state", "sa4", "postcode", "individuals_no", "mean_income")]
head(top, 5)
#>      state                      sa4 postcode individuals_no mean_income
#> 1698   VIC        Melbourne - Inner     3142           9933      277708
#> 47     NSW Sydney - Eastern Suburbs     2023           7814      250899
#> 54     NSW Sydney - Eastern Suburbs     2030          10094      246732
#> 2284    WA            Perth - Inner     6011           7150      239013
#> 51     NSW Sydney - Eastern Suburbs     2027           5966      238954
```

The mean taxable income in the first of these is 3.6 times that of the
whole country, AUD 78,127. A mean is pulled up by a few very high
incomes.

### 3. Which jobs have the highest incomes?

``` r

jobs <- ato_individuals_occupation("2023-24")
jobs <- aggregate(cbind(individuals_no, taxable_income_or_loss) ~ occupation, jobs, sum)
jobs$mean_income <- round(jobs$taxable_income_or_loss / jobs$individuals_no)

jobs <- jobs[jobs$individuals_no >= 1000, c("occupation", "individuals_no", "mean_income")]
head(jobs[order(-jobs$mean_income), ], 5)
#>                            occupation individuals_no mean_income
#> 121                      2535 Surgeon           4280      519998
#> 118                 2532 Anaesthetist           3735      475455
#> 119 2533 Internal medicine specialist          10896      362120
#> 52              2222 Financial dealer           5148      347375
#> 120                 2534 Psychiatrist           3335      305282
```

This is income of every kind, not only pay: salaries were 43 per cent of
the total for surgeons. People write their occupation in the return
themselves.
`ato_individuals_occupation("2023-24", "nurse", sex = "female")` narrows
the table down.

### 4. How much of the tax comes from the top 1 per cent?

The ATO sorts everyone with tax to pay by taxable income and cuts the
line into 100 equal groups. That table has no function of its own, but
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)
reads any sheet of any file:

``` r

groups <- ato_download("taxation-statistics-2023-24", "individual16", sheet = "16A")
top <- groups$percentile == 100

c(share_of_income = sum(groups$taxable_income_or_loss[top]) / sum(groups$taxable_income_or_loss),
  share_of_tax = sum(groups$net_tax[top]) / sum(groups$net_tax))
#> share_of_income    share_of_tax 
#>       0.1020176       0.1679475
```

Among people with tax to pay, the top 1 per cent had 10 per cent of the
income and paid 17 per cent of the tax. Adults who had no tax to pay are
not in this table.

### 5. And companies?

``` r

firms <- ato_companies("2023-24")
tax <- aggregate(net_tax ~ broad_industry, firms, sum)
tax <- tax[order(tax$net_tax), ]
most <- tail(tax, 6)

par(mar = c(4, 20, 2.5, 1.5), las = 1)
barplot(most$net_tax / 1e9, names.arg = sub("^[A-Z]\\. ", "", most$broad_industry), horiz = TRUE,
        border = NA, col = "#1f4e79", xlim = c(0, 60), xlab = "AUD billion")
title("Net tax of companies by industry, 2023-24", adj = 0, font.main = 1)
```

![Bar chart of the net tax of companies in 2023-24 for the six
industries that paid most.](reference/figures/README-industries-1.png)

Mining and finance together paid 54 per cent of all company tax. The ATO
also names every large company and the tax it had to pay:

``` r

large <- ato_top_taxpayers("2023-24")
head(large[order(-large$tax_payable), c("name", "total_income", "tax_payable")], 5)
#>                                    name total_income tax_payable
#> 3161                      RIO TINTO LTD  52750986603  6252268070
#> 590                   BHP GROUP LIMITED  62528557496  6007654291
#> 1452                      FORTESCUE LTD  28380243392  3934268084
#> 867  CHEVRON AUSTRALIA HOLDINGS PTY LTD  19430282295  3515275856
#> 960      COMMONWEALTH BANK OF AUSTRALIA  61492803786  3434894484

# The share of large companies with no tax to pay
mean(is.na(large$tax_payable))
#> [1] 0.276399
```

A blank in this report means zero, because the law does not let the ATO
publish an amount of zero or less. It does not mean that a company has
done something wrong: it may have made a loss, or be using the losses of
earlier years.

## Functions

### People

| Function | Description |
|----|----|
| [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md) | Headline figures for all individual tax returns, every year since 1978-79 |
| [`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md) | Number of people, incomes, deductions and tax in each postcode |
| [`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md) | The same by occupation, sex and tax bracket |

### Companies

| Function | Description |
|----|----|
| [`ato_companies()`](https://charlescoverdale.github.io/ato/reference/ato_companies.md) | Income, expenses and tax by industry, size, type and more: ten tables |
| [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md) | Income and tax of each large company, by name |

### Any other table

| Function | Description |
|----|----|
| [`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md) | The ATO’s datasets on data.gov.au, and the files in each |
| [`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md) | Any of those files, as a data frame or as it is |

### Real terms and per head

| Function | Description |
|----|----|
| [`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md) | Amounts in the prices of one year. Needs no internet |
| [`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md) | Totals for each resident. Needs no internet |

### Saved files

| Function | Description |
|----|----|
| [`ato_clear_cache()`](https://charlescoverdale.github.io/ato/reference/ato_clear_cache.md) | Delete the downloaded files |

### Good to know

- **Years.** Tables start with 2011-12, the first release with a file
  for each table. `"2023-24"` is July 2023 to June 2024. As a number, a
  year is the one it starts in: `2023` is 2023-24. (In the
  [cer](https://github.com/charlescoverdale/cer) package it is the one
  it ends in.) The report on large companies starts with 2013-14
- **Late returns.** A release counts the returns that came in over about
  16 months. The next two releases add later ones, so the last two years
  are always a little low
- **Small groups.** To protect privacy the ATO adds small groups
  together, in rows such as “NSW other”
- **Money.** Amounts are in the dollars of their own year until you use
  [`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
- **Saved files.** Each file is downloaded once, and again if the ATO
  changes it. They are in `tools::R_user_dir("ato", "cache")`, and
  `options(ato.cache_dir = "path")` saves them elsewhere
- **When data.gov.au is down.** You get your saved copy, or else the
  Internet Archive’s newest good one, with a warning that gives its
  date. The Archive does not have every file. This happened in late
  December 2026

[Several years at
once](https://charlescoverdale.github.io/ato/articles/several-years.html)
is a short guide to comparing years.

## Academic references

- Atkinson, A. B. and Leigh, A. (2007). The Distribution of Top Incomes
  in Australia. *Economic Record*, 83(262), 247-261.
  [doi:10.1111/j.1475-4932.2007.00412.x](https://doi.org/10.1111/j.1475-4932.2007.00412.x).
  Uses taxation statistics to estimate the share of income held by top
  groups from 1921 to 2003.
- Burkhauser, R. V., Hahn, M. H. and Wilkins, R. (2015). Measuring top
  incomes using tax record data: a cautionary tale from Australia. *The
  Journal of Economic Inequality*, 13(2), 181-205.
  [doi:10.1007/s10888-014-9281-z](https://doi.org/10.1007/s10888-014-9281-z).
  Shows how a change in the law, the tax reform of 1985, altered such
  series. Read it before comparing years across a reform.
- Hoopes, J. L., Robinson, L. and Slemrod, J. (2018). Public tax-return
  disclosure. *Journal of Accounting and Economics*, 66(1), 142-162.
  [doi:10.1016/j.jacceco.2018.04.001](https://doi.org/10.1016/j.jacceco.2018.04.001).
  Studies the consequences for companies of publishing figures from
  their tax returns in Australia, as the report behind
  [`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)
  does.
- Abhayaratna, T., Carter, A. and Johnson, S. (2022). The ATO
  Longitudinal Information Files (ALife): Individuals. A New Dataset for
  Public Policy Research. *Australian Economic Review*, 55(4), 541-557.
  [doi:10.1111/1467-8462.12486](https://doi.org/10.1111/1467-8462.12486).
  Describes the 10 per cent sample of tax records that approved
  researchers can use when published totals are not enough.

## Related packages

| Package | What it adds |
|----|----|
| [ausbudget](https://github.com/charlescoverdale/ausbudget) | Australia’s federal budget: forecasts and outcomes for receipts and spending |
| [readaec](https://github.com/charlescoverdale/readaec) | Australian election results, by electorate and booth |
| [inequality](https://github.com/charlescoverdale/inequality) | Measures of inequality and poverty |
| [hmrc](https://github.com/charlescoverdale/hmrc) | The tax statistics of the United Kingdom |
| [readabs](https://CRAN.R-project.org/package=readabs) | Time series of the Australian Bureau of Statistics, by Matt Cowgill and others |

## Licence

The package is under the MIT licence. It is not made or endorsed by the
ATO.

The data are © Commonwealth of Australia (Australian Taxation Office),
published on data.gov.au under Creative Commons Attribution licences:
[2.5 Australia](https://creativecommons.org/licenses/by/2.5/au/) for
Taxation Statistics since 2014-15, and [3.0
Australia](https://creativecommons.org/licenses/by/3.0/au/) for earlier
releases and the report on large companies. If you use them, name the
ATO as the source. `attr(x, "source")` has the address of the file
behind any table. Prices and population are from the Australian Bureau
of Statistics, under [CC BY
4.0](https://creativecommons.org/licenses/by/4.0/).

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/ato/issues).

## Keywords

Australia, tax, income tax, company tax, Australian Taxation Office,
ATO, Taxation Statistics, taxable income, postcode, occupation,
corporate tax transparency, data.gov.au
