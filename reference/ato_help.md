# Study loans

Debts and repayments of the three loan schemes that the ATO collects:
the Higher Education Loan Program (HELP), Australian Apprenticeship
Support Loans, and VET Student Loans.

## Usage

``` r
ato_help(
  scheme = c("help", "aasl", "vsl"),
  table = c("totals", "people", "time", "overseas", "debt_range", "state", "income",
    "age")
)
```

## Source

Australian Taxation Office, Higher Education Loan Program and other
study loans, on
[data.gov.au](https://data.gov.au/data/dataset/higher-education-loan-program-help).

## Arguments

- scheme:

  `"help"` (the default), `"aasl"` or `"vsl"`.

- table:

  Which table: see above.

## Value

A data frame with a column `year`, for every year in the file. Counts
end in `_no` and amounts are Australian dollars of the year.
`"debt_range"`, `"state"` and `"age"` have one row per group and year,
with `debtors_no` and `debt`, and include the ATO's rows of totals:
`"Total"`, and for HELP by size of debt also `"$100,000.01 and above"`,
which adds up the ranges above that. Leave those out before adding up.

## Details

The tables:

- `"totals"`:

  Total debt incurred, indexation, repayments and write-offs. Most
  columns are running totals since the scheme began: see the ATO's notes
  in the file.

- `"people"`:

  People by whether and how they have repaid.

- `"time"`:

  Average time to repay.

- `"overseas"`:

  People living abroad.

- `"debt_range"`:

  Debtors and debt, by size of debt.

- `"state"`:

  Debtors and debt, by state.

- `"income"`:

  Debtors, by income for repayments and state.

- `"age"`:

  Debtors and debt, by age and sex.

## References

Commonwealth of Australia. *Higher Education Support Act 2003*; *VET
Student Loans Act 2016*.

## See also

Other individuals:
[`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md),
[`ato_individuals_age()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_age.md),
[`ato_individuals_occupation()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_occupation.md),
[`ato_individuals_postcode()`](https://charlescoverdale.github.io/ato/reference/ato_individuals_postcode.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try(head(ato_help("help", "state")))
#> Waiting 4s for retry backoff ■■■■■■■■■■                      
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■             
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "higher-education-loan-program-help".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
