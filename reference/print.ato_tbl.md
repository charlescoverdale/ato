# Print a table with its source

The package's functions return data frames of class `ato_tbl`, which
print with where the data came from: the address of the file, its
licence, when it was downloaded and the start of its SHA-256 digest. In
every other way they are ordinary data frames. A selection of rows keeps
the header; most other operations drop it. A table made from several
files says how many, and `attr(x, "ato_source")` has all the addresses.

## Usage

``` r
# S3 method for class 'ato_tbl'
print(x, ...)
```

## Arguments

- x:

  An `ato_tbl`.

- ...:

  Passed on to the method for data frames.

## Value

`x`, invisibly.

## Examples

``` r
ato_crosswalk("cpi")[1:3, ]
#> # Title:     Consumer price index, all groups, eight capital cities, average of the four quarters, 2011-12 = 100
#> # Source:    https://data.api.abs.gov.au/rest/data/ABS,CPI,2.0.0/1.10001.10.50.Q
#> # Licence:   CC BY 4.0
#> # Retrieved: 2026-10-31
#> # SHA-256:   07a067819acc1613...
#> # Size:      3 rows, 3 columns
#> 
#>   financial_year cpi_all_groups_australia base_2011_12
#> 1        1994-95                     63.4        0.634
#> 2        1995-96                     66.1        0.661
#> 3        1996-97                     67.0        0.670
```
