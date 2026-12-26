# Excise duty rates and weekly clearances of alcohol

Four tables from the ATO's "Excise data", which it updates through the
year:

- `"excise_rates"`:

  Every excise duty rate since August 2000, for fuel, alcohol, tobacco
  and oil.

- `"ftc_rates"`:

  Fuel tax credit rates since July 2016.

- `"beer"`:

  Beer cleared for home consumption each week, by strength and size of
  container, from 2003-04.

- `"spirits"`:

  Spirits and pre-mixed drinks cleared each week, from 2015-16.

## Usage

``` r
ato_excise(table = c("excise_rates", "ftc_rates", "beer", "spirits"))
```

## Source

Australian Taxation Office, Excise data, on
[data.gov.au](https://data.gov.au/data/dataset/excise-data).

## Arguments

- table:

  Which table: `"excise_rates"` (the default), `"ftc_rates"`, `"beer"`
  or `"spirits"`.

## Value

A data frame. The columns depend on the table.

`"excise_rates"`: one row per good and date of a new rate, with
`tariff_item`, `product`, `description`, `unit` (`"L"` litres, `"L/A"`
litres of alcohol, `"KG"`, `"KL"`, `"Sticks"`), `from` (the first day of
the rate), `rate` (Australian dollars per unit) and `note`, the ATO's
word where there is no number. Goods that are free of duty have a rate
of 0. The numbering of tariff items changed on 1 July 2006.

`"ftc_rates"`: one row per use, fuel and period, with `use`, `fuel`,
`from`, `to` (`NA` for the current rate), `rate` and `unit` (cents per
litre or per kilogram).

`"beer"` and `"spirits"`: one row per week and tariff item, with `year`,
`week` (1 is the first week of July), `tariff_item`, `product` and
`litres_of_alcohol`, which is the pure alcohol in the drinks and not
their volume.

## Details

Weekly clearances count returns in the week the ATO processed them, so a
week can be zero or very large, above all around Christmas and in weeks
7 and 8 of 2023-24, when the ATO changed its system. Yearly totals are
steadier. They differ a little from the excise tables in Taxation
Statistics, which go by the period a return is for.

For duty collected by product see
`ato_download("taxation-statistics-2023-24", "excise01")`. The same
workbooks have older rates, back to 1965 for some goods, in sheets with
other layouts, which
[`ato_download()`](https://charlescoverdale.github.io/ato/reference/ato_download.md)
can also read.

## References

Commonwealth of Australia. *Excise Act 1901*; *Excise Tariff Act 1921*;
*Fuel Tax Act 2006*.

## See also

Other excise:
[`ato_fuel_tax_credits()`](https://charlescoverdale.github.io/ato/reference/ato_fuel_tax_credits.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  rates <- ato_excise("excise_rates")
  # The duty on petrol
  head(rates[rates$tariff_item == "10.05", c("from", "rate")])
})
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■                   
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■     
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "excise-data".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
