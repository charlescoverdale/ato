# Several years at once

``` r

library(ato)
```

## One long table, or many releases

There are two ways to get more than one year, and they give different
things.

Some tables cover many years by themselves. With `history = TRUE` you
get all of them from one release, as the ATO now counts them:

``` r

firms <- ato_companies("latest", "snapshot", history = TRUE)
range(firms$year)
#> [1] "1980-81" "2023-24"
net <- as.data.frame(firms[firms$item == "Net tax" & firms$unit == "$", c("year", "value")])
tail(net, 5)
#>          year        value
#> 16240 2019-20  91160053015
#> 16646 2020-21 108955736905
#> 17052 2021-22 130462435632
#> 17458 2022-23 141881682242
#> 17864 2023-24 144581584420
```

Other tables cover one year. Give several years, and the package reads
each year’s own release and puts them together:

``` r

panel <- ato_companies(c("2011-12", "2013-14", "2015-16", "2023-24"))
#> ℹ 128 columns are not in every year. They are blank (`NA`) in the years that do not have
#>   them.
#> ℹ These are items that the ATO added, dropped or renamed.
table(panel$year)
#> 
#> 2011-12 2013-14 2015-16 2023-24 
#>     199     198     214     213
```

The first message is about columns. The ATO adds and drops items from
year to year, and a column that a year does not have is `NA` for that
year. These are the first of the columns that every year has:

``` r

gaps <- sapply(panel, function(column) any(tapply(is.na(column), panel$year, all)))
sum(!gaps)
#> [1] 133
head(names(panel)[!gaps], 12)
#>  [1] "year"                                    "broad_industry"                         
#>  [3] "fine_industry"                           "companies_no"                           
#>  [5] "other_sales_of_goods_and_services_no"    "other_sales_of_goods_and_services"      
#>  [7] "gross_distribution_from_partnerships_no" "gross_distribution_from_partnerships"   
#>  [9] "gross_distribution_from_trusts_no"       "gross_distribution_from_trusts"         
#> [11] "gross_interest_no"                       "gross_interest"
```

## What changes from year to year

The package gives the same thing the same name in every year: a column,
an industry, a state. It cannot undo changes in what the ATO counts:

- **Industries.** Divisions A to S are those of the 2006 standard
  classification in all years. The rows “Other” are not the same from
  year to year.
- **Privacy.** In the releases for 2011-12 and 2012-13 the ATO rounded
  many counts to the nearest 5. Later ones leave out small groups, or
  add them to others.
- **Who is counted.** The table of people by industry had everyone in it
  up to 2018-19. Since 2019-20 it has only people with some business
  income or expenses.
- **Late returns.** A release counts the returns processed by 31 October
  of the year after its own, and the next two releases add the later
  ones. Net tax of people for 2022-23 was AUD 298.0 billion in its own
  release and AUD 308.1 billion a year later. So do not mix years read
  from their own release with years read with `history = TRUE`.

``` r

mining <- panel[panel$broad_industry == "B. Mining", ]
tax <- aggregate(cbind(companies_no, net_tax) ~ year, mining, sum)
tax
#>      year companies_no     net_tax
#> 1 2011-12         5420 15149433153
#> 2 2013-14         5674 12763302682
#> 3 2015-16         6554  5883391669
#> 4 2023-24         8073 47290613157
```

## Prices and population

[`ato_deflate()`](https://charlescoverdale.github.io/ato/reference/ato_deflate.md)
turns amounts into the prices of one year, with the consumer price index
of the Australian Bureau of Statistics.
[`ato_per_capita()`](https://charlescoverdale.github.io/ato/reference/ato_per_capita.md)
divides by the population at 30 June.

``` r

tax$real <- ato_deflate(tax$net_tax, tax$year, base = "2023-24")
tax$per_head <- ato_per_capita(tax$real, tax$year)
tax
#>      year companies_no     net_tax        real  per_head
#> 1 2011-12         5420 15149433153 20739573986  912.3114
#> 2 2013-14         5674 12763302682 16640915592  708.8480
#> 3 2015-16         6554  5883391669  7437085129  307.4319
#> 4 2023-24         8073 47290613157 47290613157 1739.0091
```

The index and the population come with the package.
`ato_crosswalk("cpi")` and `ato_crosswalk("erp")` show them, and you can
give your own instead. For an income, a wage index may suit better than
prices.

## Beside the budget

Before you publish a total, compare it with the budget.
[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md)
does that for eight measures from 2019-20:

``` r

people <- ato_individuals("latest", history = TRUE)
people <- people[people$item == "Net tax" & people$unit == "$" & people$year >= "2019-20", ]

check <- do.call(rbind, lapply(seq_len(nrow(people)), function(i) {
  ato_reconcile(people$value[i], people$year[i], "individuals_income_tax_net")
}))
data.frame(year = check$year, ato_bn = round(check$value_aud / 1e9, 1),
           budget_bn = round(check$reference_aud / 1e9, 1), difference = round(check$pct_diff, 3))
#>      year ato_bn budget_bn difference
#> 1 2019-20  235.9     221.9      0.063
#> 2 2020-21  248.5     233.0      0.067
#> 3 2021-22  279.9     259.1      0.081
#> 4 2022-23  308.1     296.7      0.039
#> 5 2023-24  329.5     331.5     -0.006
```

Differences of several per cent are normal, because the two count
different things. The ATO’s table has the tax on the income of a year.
The budget has the cash that came in during it, much of it on the income
of another year, and its line for individuals includes other withholding
taxes. A difference of half or double is not normal. It usually means
that a total has been added to its own parts, or that millions have been
taken for dollars:

``` r

x <- ato_reconcile(2 * people$value[people$year == "2023-24"], "2023-24", "individuals_income_tax_net")
#> Warning: The total is 98.8 per cent above the budget's figure.
#> ℹ Total: AUD 659.028 billion. Budget: AUD 331.513 billion.
#> ℹ The two measure different things: see `?ato_reconcile`.
```
