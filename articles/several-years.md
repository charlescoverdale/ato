# Several years at once

``` r

library(ato)
```

## One release or many

There are two ways to get more than one year, and they do not give the
same figures.

Some tables cover many years by themselves. `history = TRUE` gives all
of them from one release. In most of them each year is as the ATO counts
it now:

``` r

now <- ato_individuals("2023-24", history = TRUE)
now <- now[now$item == "Net tax" & now$unit == "$", c("year", "value")]
tail(now, 4)
#>          year        value
#> 31758 2020-21 248482410562
#> 32513 2021-22 279940264938
#> 33268 2022-23 308085761939
#> 34023 2023-24 329513865188
```

Give several years, and the package reads the release of each year and
puts them on top of each other, as each was first published:

``` r

then <- ato_individuals(c("2020-21", "2021-22", "2022-23", "2023-24"))
then <- then[then$item == "Net tax" & then$unit == "$", c("year", "value")]
then
#>         year        value
#> 48   2020-21 236668755382
#> 801  2021-22 266710470587
#> 1550 2022-23 298010985918
#> 2303 2023-24 329513865188
```

Net tax for 2022-23 was AUD 298.0 billion when it first came out, and
AUD 308.1 billion a year later. A release counts the returns processed
by 31 October of the year after the income year ends, and the next two
releases add the later ones. So take all years from one release where
you can, do not mix the two, and treat the last two years as low.

## Tables of one year

Most tables cover one year. Several of them make a panel:

``` r

panel <- ato_companies(c("2013-14", "2018-19", "2023-24"))
#> ℹ 62 columns are not in every year. They are blank (`NA`) in the years that do not have
#>   them.
#> ℹ These are items that the ATO added, dropped or renamed:
#>   royalty_expenses_within_australia_no, royalty_expenses_within_australia,
#>   franking_account_balance_no, franking_account_balance, and
#>   deduction_for_certain_assets_costing_less_than_6_500_no and 57 more.
#> ! A renamed item has one column under each name. Look for both before you compare years.
table(panel$year)
#> 
#> 2013-14 2018-19 2023-24 
#>     198     213     213
```

The message is about columns. The ATO adds, drops and renames items, and
a column that a year does not have is `NA` for that year. 156 columns
are there in all three years. These are the first of them:

``` r

gaps <- sapply(panel, function(column) any(tapply(is.na(column), panel$year, all)))
head(names(panel)[!gaps], 10)
#>  [1] "year"                                    "broad_industry"                         
#>  [3] "fine_industry"                           "companies_no"                           
#>  [5] "other_sales_of_goods_and_services_no"    "other_sales_of_goods_and_services"      
#>  [7] "gross_distribution_from_partnerships_no" "gross_distribution_from_partnerships"   
#>  [9] "gross_distribution_from_trusts_no"       "gross_distribution_from_trusts"
```

Where the ATO reworded a heading, the item has one column under each
name. Gross rent by postcode is `rent_gross_rent` in 2016-17 and
`gross_rent` in 2023-24. So look for a second name before you say that
an item stopped or began.

Industries, states and the columns that say which group a row is have
the same names in every year. The package cannot undo changes in what
the ATO counts:

- **Other.** Industries A to S are those of the 2006 standard
  classification in every year. The rows called “Other” are not the same
  from year to year.
- **Privacy.** Before 2013-14 the ATO rounded many counts to the
  nearest 5. Later releases leave out small groups, or add them to
  others.
- **Tax brackets.** `tax_bracket` in
  [`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md)
  has the brackets of its own year.

## An example: how much company tax is mining?

`"industry_by_year"` has a few main items for each industry group since
2009-10, all from one release. It is the exception to the rule above:
each year is as it was first counted, with returns processed by 31
October of the following year. So its years can be compared with each
other, but its amounts are up to 8 per cent, and its numbers of
companies up to 9 per cent, below those in `"snapshot"`.
[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
puts the amounts in the prices of one year.

``` r

x <- ato_companies("2023-24", "industry_by_year", history = TRUE)
x$group <- ifelse(x$broad_industry == "B. Mining", "Mining",
                  ifelse(x$broad_industry == "K. Financial and Insurance Services", "Finance", "All others"))
x$real <- ato_deflate(x$net_tax, x$year, base = "2023-24")
tax <- tapply(x$real, list(x$year, x$group), sum, na.rm = TRUE) / 1e9

start <- as.integer(substr(rownames(tax), 1, 4))
show <- c("All others", "Mining", "Finance")
colours <- c("#7f7f7f", "#1f4e79", "#c0504d")
par(mar = c(2.5, 4, 2.5, 5), las = 1, bty = "l")
matplot(start, tax[, show], type = "l", lty = 1, lwd = 2, col = colours, ylim = c(0, 80), yaxs = "i",
        xaxt = "n", xlab = "", ylab = "AUD billion")
axis(1, start[start %% 2 == 1], rownames(tax)[start %% 2 == 1])
mtext(show, side = 4, at = tax[nrow(tax), show], line = 0.3, col = colours)
title("Net tax of companies, in 2023-24 prices", adj = 0, font.main = 1)
```

![Line chart of the net tax of companies in mining, finance and all
other industries, in 2023-24 prices, from 2009-10 to
2023-24.](figures/several-years-mining-1.png)

Mining’s share of company tax changes a lot from year to year: it was 9
per cent in 2015-16 and 39 per cent in 2022-23.

## For each resident

[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md)
divides by the population at 30 June, children included:

``` r

people <- now[now$year %in% c("2003-04", "2013-14", "2023-24"), ]
people$real <- ato_deflate(people$value, people$year, base = "2023-24")
people$per_head <- round(ato_per_capita(people$real, people$year))
people[, c("year", "per_head")]
#>          year per_head
#> 18923 2003-04     8678
#> 26473 2013-14     9644
#> 34023 2023-24    12117
```

The price index and the population come with the package. For an income
a wage index may suit better than prices, and you can give your own with
`cpi =` and `erp =`. The help pages say how.
