# Study and Training Support Loan data (HELP, AASL, VSL)

Returns aggregate statistics on Australia's three main education-loan
schemes:

- **HELP** (Higher Education Loan Program, ~3m borrowers, AUD 80bn+
  outstanding debt)

- **AASL** (Australian Apprenticeship Support Loans, previously Trade
  Support Loans)

- **VSL** (VET Student Loans, vocational education loans)

## Usage

``` r
ato_help(scheme = c("help", "aasl", "vsl"))
```

## Source

Australian Taxation Office Study and Training Support Loans statistics.
Licensed CC BY 2.5 AU.

## Arguments

- scheme:

  One of `"help"` (default), `"aasl"`, or `"vsl"`.

## Value

An `ato_tbl`. All dollar values in nominal AUD.

## Details

Headline covers: new loans by income range, outstanding debt by age and
gender, repayment rates, median debt on entry. Used by Treasury (PBO
costings of HELP indexation changes) and education policy researchers.

## References

Commonwealth of Australia. *Higher Education Support Act 2003*; *VET
Student Loans Act 2016*.

Australian Department of Education (annual). *Higher Education
Statistics: HELP statistics collection*.

Norton, A. and Cherastidtham, I. (2018). *Mapping Australian higher
education*. Grattan Institute. Methodology reference for HELP repayment
projections.

## See also

Other discovery:
[`ato_catalog()`](https://charlescoverdale.github.io/ato/reference/ato_catalog.md),
[`ato_charities()`](https://charlescoverdale.github.io/ato/reference/ato_charities.md),
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md),
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md),
[`ato_excise()`](https://charlescoverdale.github.io/ato/reference/ato_excise.md),
[`ato_fbt()`](https://charlescoverdale.github.io/ato/reference/ato_fbt.md),
[`ato_irpd()`](https://charlescoverdale.github.io/ato/reference/ato_irpd.md),
[`ato_payg()`](https://charlescoverdale.github.io/ato/reference/ato_payg.md),
[`ato_rdti()`](https://charlescoverdale.github.io/ato/reference/ato_rdti.md),
[`ato_sme_benchmarks()`](https://charlescoverdale.github.io/ato/reference/ato_sme_benchmarks.md),
[`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md),
[`ato_top_taxpayers()`](https://charlescoverdale.github.io/ato/reference/ato_top_taxpayers.md),
[`ato_vttc()`](https://charlescoverdale.github.io/ato/reference/ato_vttc.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  help <- ato_help(scheme = "help")
  head(help)
})
#> ℹ Downloading <https://data.gov.au/data/dataset/ce4c58ec-c930-4a05-8a37-f244d96…
#> ✔ Downloading <https://data.gov.au/data/dataset/ce4c58ec-c930-4a05-8a37-f244d96…
#> 
#> # ato_tbl: ATO HELP statistics
#> # Source:   https://data.gov.au/data/dataset/ce4c58ec-c930-4a05-8a37-f244d960e5f8/resource/0661912a-d114-4155-8b42-63ab1417adea/download/help-statistics-2006-2026.xlsx
#> # Licence:  CC BY 2.5 AU
#> # Retrieved: 2026-12-12 16:33 UTC 
#> # Snapshot: 2026-04-24
#> # SHA-256:  6cb74de28e740e15...
#> # Rows: 6  Cols: 8
#> 
#>        year total_incurred_debt  indexation compulsory_repayments
#> 1 2025 - 26        133258788821 22986691219           56975378176
#> 2 2024 - 25        125251399147 21763364029           52074318471
#> 3 2023 - 24        117375745777 22738937830           47159248822
#> 4 2022 - 23        110986721147 19414461563           42268924994
#> 5 2021 - 22        104208138430 14626155953           37502763659
#> 6 2020 - 21         96045556864 12095461165           33341893327
#>   voluntary_repayments_made_no voluntary_repayments
#> 1                     10212852          13023913827
#> 2                      9171881          11822045033
#> 3                      8083651          10829889333
#> 4                      6713781           8866027613
#> 5                      5213288           5965448979
#> 6                      4443015           5185902618
#>   bonus_on_voluntary_repayments value_of_debts_writen_off
#> 1                     342172307                 239178824
#> 2                     342171959                 238859490
#> 3                     342171864                 240857626
#> 4                     342171864                 234307019
#> 5                     342172108                 227504659
#> 6                     342171567                 167630700
options(op)
# }
```
