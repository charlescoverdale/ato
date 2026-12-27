# Fuel tax credits

Businesses can claim back excise on fuel they use off public roads, or
in heavy vehicles. `ato_fuel_tax_credits()` gives the credits paid by
industry each year. For the rates per litre use `by = "rates"`.

## Usage

``` r
ato_fuel_tax_credits(
  year = "latest",
  by = c("industry", "rates"),
  history = FALSE
)
```

## Source

Australian Taxation Office, Taxation Statistics and Excise data, on
[data.gov.au](https://data.gov.au/data/organization/australiantaxationoffice).

## Arguments

- year:

  Income year, such as `"2023-24"`, or `"latest"`. A number is the year
  it starts in. Give several for a panel. Not used for `by = "rates"`.

- by:

  `"industry"` (the default) for credits paid, or `"rates"` for the
  credit per litre, which is `ato_excise("ftc_rates")`.

- history:

  `TRUE` for every year in the release named `year`.

## Value

For `by = "industry"`, one row per industry and year: `year`,
`broad_industry` and `fine_industry` (ANZSIC divisions and groups), then
the ATO's columns, with counts in names that end in `_no` and amounts in
Australian dollars of the year. For `by = "rates"` see
[`ato_excise()`](https://charlescoverdale.github.io/ato/reference/ato_excise.md).

## References

Commonwealth of Australia. *Fuel Tax Act 2006*.

Campbell, R., Littleton, E. and Armistead, A. (2021). *Fossil fuel
subsidies in Australia*. The Australia Institute. Counts fuel tax
credits as a subsidy, which is disputed.
<https://australiainstitute.org.au/wp-content/uploads/2021/04/P1021-Fossil-fuel-subsidies-2020-21-Web.pdf>

## See also

Other excise:
[`ato_excise()`](https://charlescoverdale.github.io/ato/reference/ato_excise.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(head(ato_fuel_tax_credits("2023-24")))
#> Waiting 4s for retry backoff ■■■■■■■■■                       
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■        
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
