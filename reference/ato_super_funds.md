# Superannuation fund aggregates

Returns Taxation Statistics Super Funds tables or Self-Managed
Superannuation Fund ('SMSF') aggregates, depending on `type`.

## Usage

``` r
ato_super_funds(year = "latest", type = c("apra", "smsf", "all"))
```

## Source

Australian Taxation Office Taxation Statistics Super Funds tables + SMSF
statistical overview. Licensed CC BY 2.5 AU.

## Arguments

- year:

  `"YYYY-YY"` or `"latest"`.

- type:

  One of `"apra"` (APRA-regulated funds, default), `"smsf"` (SMSF
  statistical overview), or `"all"`.

## Value

An `ato_tbl`.

## References

Australian Taxation Office (annual). *Taxation Statistics*.
<https://www.ato.gov.au/about-ato/research-and-statistics/in-detail/taxation-statistics/>

Australian Prudential Regulation Authority (annual). *Annual
superannuation bulletin*. Covers the funds that APRA regulates.
<https://www.apra.gov.au/annual-superannuation-bulletin>

Commonwealth of Australia. *Superannuation Industry (Supervision) Act
1993* (SIS Act); *Superannuation Guarantee (Administration) Act 1992*
(SGAA).

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  s <- ato_super_funds(year = "2022-23", type = "apra")
  head(s)
})
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■                 
#> Waiting 2s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■                   
#> Waiting 3s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error in ato_ckan_package(package_id) : 
#>   data.gov.au returned HTTP 503 for package "taxation-statistics-2022-23".
#> ℹ data.gov.au may be temporarily unavailable; try again later.
options(op)
# }
```
