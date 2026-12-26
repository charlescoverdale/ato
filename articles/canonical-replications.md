# Three questions the data can answer

Each question takes a few lines. The results are those of the files as
they were on 26 December 2026.

``` r

library(ato)
```

## How much of the income, and the tax, belongs to the top 1 per cent?

The ATO puts everyone who paid tax in order of taxable income and cuts
the line into 100 equal groups. That is Table 16A of the Individuals
tables, which has no function of its own.
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)
reads any sheet of any file.

``` r

groups <- ato_download("taxation-statistics-2023-24", "individual16", sheet = "16A")

share <- function(column, from) {
  sum(groups[[column]][groups$percentile >= from]) / sum(groups[[column]])
}
data.frame(
  group = c("Top 1 per cent", "Top 10 per cent"),
  income = c(share("taxable_income_or_loss", 100), share("taxable_income_or_loss", 91)),
  tax = c(share("net_tax", 100), share("net_tax", 91))
)
#>             group    income       tax
#> 1  Top 1 per cent 0.1020176 0.1679475
#> 2 Top 10 per cent 0.3126115 0.4371968
```

These are shares among people who paid tax. Adults with no tax to pay
are not in the table, so the share of all adults’ income that goes to
the top 1 per cent of adults is a different number.

The same table says who they are:

``` r

top <- groups[groups$percentile == 100, ]
unique(top$taxable_income_range)
#> [1] "$429,531 or more"
aggregate(individuals_no ~ sex, top, sum)
#>      sex individuals_no
#> 1 Female          38234
#> 2   Male          94165
```

## What rate of tax do large companies pay?

[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md)
has the income and tax of each large company. The company tax rate for
them is 30 per cent of taxable income, before offsets.

``` r

large <- as.data.frame(ato_top_taxpayers("2023-24"))

# A company with a blank taxable income had none, so it has no rate.
paid <- large[!is.na(large$taxable_income), ]
paid$tax_payable[is.na(paid$tax_payable)] <- 0
paid$rate <- paid$tax_payable / paid$taxable_income

nrow(large) - nrow(paid)     # no taxable income
#> [1] 942
mean(paid$rate > 0.295)      # share that paid close to the full rate
#> [1] 0.6919192
sum(paid$tax_payable) / sum(paid$taxable_income)
#> [1] 0.2427764
```

Offsets can take a company below 30 per cent: for tax that another
company has already paid on a dividend, for tax paid abroad, and for
research. These are the companies with at least AUD 5 billion of taxable
income:

``` r

big <- paid[paid$taxable_income >= 5e9, ]
big <- big[order(-big$taxable_income), ]
data.frame(name = big$name, income_bn = round(big$taxable_income / 1e9, 1), rate = round(big$rate, 3))
#>                                  name income_bn  rate
#> 1                   BHP GROUP LIMITED      25.6 0.235
#> 2                       RIO TINTO LTD      22.3 0.280
#> 3                       FORTESCUE LTD      13.4 0.293
#> 4                   RTPDS AUS PTY LTD      12.3 0.000
#> 5  CHEVRON AUSTRALIA HOLDINGS PTY LTD      11.8 0.297
#> 6      COMMONWEALTH BANK OF AUSTRALIA      11.6 0.296
#> 7         WESTPAC BANKING CORPORATION       8.8 0.299
#> 8          WINDFIELD HOLDINGS PTY LTD       8.8 0.300
#> 9     GLENCORE INVESTMENT PTY LIMITED       7.9 0.239
#> 10          WOODSIDE ENERGY GROUP LTD       7.5 0.229
#> 11    NATIONAL AUSTRALIA BANK LIMITED       7.5 0.298
#> 12        HANCOCK PROSPECTING PTY LTD       7.3 0.134
#> 13   BHP IRON ORE (JIMBLEBAR) PTY LTD       7.0 0.300
#> 14      GLENCORE HOLDINGS PTY LIMITED       5.9 0.000
#> 15         ANZ GROUP HOLDINGS LIMITED       5.8 0.288
```

A rate on taxable income says nothing about how a company came to its
taxable income. Total income is sales and other receipts, before costs,
so tax as a share of total income mostly shows how thin a company’s
margins are.

## How much tax goes uncollected?

The ATO estimates the gap between the tax that the law would raise and
what it collects.

``` r

gaps <- as.data.frame(ato_tax_gaps())
show <- c("Individuals", "Small Business", "Goods and services tax", "Tobacco Excise")
gaps <- gaps[gaps$population %in% show, ]
latest <- gaps[gaps$year == "2021-22", c("population", "net_gap_million", "net_gap_share", "reliability")]
latest[order(-latest$net_gap_million), ]
#>                 population net_gap_million net_gap_share reliability
#> 110         Small Business           17650         0.126 Medium (17)
#> 53             Individuals           10558         0.061   High (21)
#> 38  Goods and services tax            4395         0.055      Medium
#> 131         Tobacco Excise            2343         0.131      Medium
```

``` r

years <- sort(unique(gaps$year))
colours <- c("#0b3c5d", "#d95f02", "#1b9e77", "#7a7a7a")
names(colours) <- show
par(mar = c(3, 3, 2.5, 9), las = 1)
plot(NA, xlim = c(1, length(years)), ylim = c(0, 16), xaxt = "n", bty = "n", xlab = "", ylab = "",
     main = "Tax not collected, per cent of the tax due", font.main = 1, cex.main = 1, adj = 0)
grid(nx = NA, ny = NULL, lty = 1, col = "grey90")
axis(1, seq_along(years), years, tick = FALSE, cex.axis = 0.8)
for (who in show) {
  line <- gaps[gaps$population == who, ]
  line <- line[order(line$year), ]
  at <- match(line$year, years)
  lines(at, 100 * line$net_gap_share, col = colours[[who]], lwd = 2)
  mtext(who, side = 4, at = 100 * line$net_gap_share[nrow(line)], line = 0.3, col = colours[[who]], cex = 0.85)
}
```

![Line chart of the net tax gap as a share of the tax due, 2015-16 to
2022-23. Tobacco rises from about 5 to 14 per cent. Small business moves
between 12 and 15 per cent. Goods and services tax falls to about 4 per
cent in 2020-21 and rises to 9 per cent in 2022-23. Individuals fall
slowly from 7 to 6 per cent.](figures/questions-gaps-1.png)

The ATO’s estimates, after its compliance work.

These are estimates, and the ATO rates how reliable each one is. It
revises the whole series every year, so compare years within one
publication and not across them. `ato_tax_gaps(published = "all")` has
the earlier ones.
