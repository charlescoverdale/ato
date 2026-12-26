# How the package reads the ATO's files

The ATO’s workbooks are made for people to read. This page says what the
package does to them, and how the result was checked.

## Finding the table

Taxation Statistics is a new dataset each year, with about a hundred
files. The numbers of the tables move: Table 5 of the Companies tables
was financial ratios in 2015-16 and is industries by year in 2023-24. So
the package looks for what a file’s name says it holds, never for a
number. If a release has no such table, you get an error and not the
nearest one.

Some tables are ahead of their release. The industry tables for GST and
fringe benefits in the release for 2023-24 are for 2024-25. The package
reads the year in the table’s own title, and that is the year in the
result.

## Reading the sheet

- **Headings.** The number signs of footnotes are taken off, and names
  are in lower case with underscores. A count ends in `_no`. An amount
  in dollars has no ending, and one in millions ends in `_million`.
- **Missing figures.** `na`, `n/a`, `*`, `-`, blank and “\<5” are `NA`.
  Any other text in a column of figures is an error, so that a change in
  the ATO’s layout cannot turn into missing values without notice.
- **Totals.** Older tables have rows such as “Total Mining” among the
  industries. They are left out of tables by industry, because they
  would double a sum.
  [`ato_help()`](https://charlescoverdale.github.io/ato/reference/ato_help.md)
  keeps the ATO’s totals, and says so.
- **Names.** Industries have one name in every year, that of the 2006
  standard classification.
- **Codes.** Postcodes, industry codes and Australian Business Numbers
  are text, so 0800 keeps its zero.

## Do the tables add up?

The ATO publishes a headline total for each year, and the other tables
split it up. So adding up a table by industry should give the headline
again. This adds up what the package returns:

``` r

library(ato)

add_up <- function(year) {
  headline <- function(x) x$value[x$item %in% "Net tax" & x$unit == "$"][1]
  data.frame(
    year = year,
    companies = headline(ato_companies(year, "snapshot")),
    by_industry = sum(ato_companies(year, "industry")$net_tax),
    by_type = sum(ato_companies(year, "entity_type")$net_tax),
    people = headline(ato_individuals(year)),
    by_state = sum(ato_individuals_state(year)$net_tax),
    by_business = sum(ato_industry(year, "individual")$net_tax)
  )
}
sums <- do.call(rbind, lapply(c("2011-12", "2013-14", "2015-16", "2023-24"), add_up))
cbind(year = sums$year, round(sums[-1] / 1e9, 3))
#>      year companies by_industry by_type  people by_state by_business
#> 1 2011-12    64.152      64.152  64.152 144.776  144.776     144.776
#> 2 2013-14    66.887      66.887  66.887 166.197  166.197     166.197
#> 3 2015-16    66.663      66.663  66.663 186.283  186.283     186.283
#> 4 2023-24   144.582     144.582 144.582 329.514  329.514      31.715
```

In AUD billion. The last column drops in 2023-24 because the ATO’s table
of people by industry had everyone in it up to 2018-19, and now has only
people with some business income or expenses. Where the ATO holds back
the figures of its smallest groups, as in the table by state for
2012-13, the sums are a little low, and the package says so when it adds
them up.

The package’s own tests check these and other totals against numbers
from the ATO’s files, for every group of functions.

## The arithmetic

**Real terms.**
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
multiplies by the ratio of two price indexes, each the average of the
four quarters of a financial year:

``` r

cpi <- ato_crosswalk("cpi")
index <- setNames(cpi$cpi_all_groups_australia, cpi$financial_year)
100 * index[["2022-23"]] / index[["2012-13"]]
#> [1] 128.5714
ato_deflate(100, "2012-13", base = "2022-23")
#> [1] 128.5714
```

**Per head.**
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md)
divides by the estimated resident population at 30 June, the last day of
the financial year.

**Beside the budget.**
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md)
gives the difference and its share of the budget’s figure, which is the
cash received as reported in the Final Budget Outcome.

## Tables that come with the package

``` r

for (name in c("anzsic", "anzsco", "postcode", "cpi", "erp", "budget")) {
  x <- ato_crosswalk(name)
  cat(sprintf("%-9s %5d rows  %s\n", name, nrow(x), attr(x, "ato_title")))
}
#> anzsic      562 rows  Business industry codes and the ANZSIC 2006 groups and divisions they belong to, from Companies Table 4B, 2023-24
#> anzsco        8 rows  Major groups of the Australian and New Zealand Standard Classification of Occupations
#> postcode   2618 rows  Postcodes with their state and Statistical Area Level 4, from Individuals Table 6B, 2023-24
#> cpi          32 rows  Consumer price index, all groups, eight capital cities, average of the four quarters, 2011-12 = 100
#> erp          32 rows  Estimated resident population of Australia at 30 June, thousands
#> budget       56 rows  Tax receipts, cash, from the Final Budget Outcomes 2019-20 to 2025-26
```

The scripts in
[`data-raw`](https://github.com/charlescoverdale/ato/tree/main/data-raw)
build each of them from the publisher’s file.
[`print()`](https://rdrr.io/r/base/print.html) shows the address, the
licence and the day.
