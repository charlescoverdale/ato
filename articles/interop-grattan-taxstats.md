# Working with samples of individual returns

This package reads tables of totals: the tax of all the people in a
postcode, or an occupation. To ask what a change to the tax rules would
do to different people, you need a row for each person. The ATO has
released samples of individual returns with names and other details
taken out, and Hugh Parsonage’s
[taxstats](https://github.com/HughParsonage/taxstats) package has them.
His [grattan](https://CRAN.R-project.org/package=grattan) package works
out the tax on them.

The two kinds of data go together: use the sample for how people differ,
and the ATO’s totals to check that the sample adds up.

## The same thing under two names

The sample files have their own names for variables.
[`ato_schema_map()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md)
pairs them with this package’s:

``` r

library(ato)
ato_schema_map()
#>                                        ato_aggregate        taxstats_microdata
#> 1                                    salary_or_wages                    Sw_amt
#> 2        allowances_earnings_tips_directors_fees_etc              Alow_ben_amt
#> 3  employment_termination_payments_taxable_component              ETP_txbl_amt
#> 4                                     gross_interest               Grs_int_amt
#> 5                                dividends_unfranked         Unfranked_Div_amt
#> 6                                  dividends_franked               Frk_Div_amt
#> 7                          dividends_franking_credit Dividends_franking_cr_amt
#> 8                                         gross_rent            Gross_rent_amt
#> 9                           rent_interest_deductions          Rent_int_ded_amt
#> 10                     rent_capital_works_deductions          Rent_cap_wks_amt
#> 11                      rent_other_rental_deductions        Other_rent_ded_amt
#> 12                                          net_rent              Net_rent_amt
#> 13                    capital_gains_net_capital_gain                Net_CG_amt
#> 14    capital_gains_total_current_year_capital_gains             Tot_CY_CG_amt
#> 15                              total_income_or_loss               Tot_inc_amt
#> 16                   total_work_related_car_expenses               WRE_car_amt
#> 17                      work_related_travel_expenses              WRE_trvl_amt
#> 18      total_work_related_uniform_clothing_expenses           WRE_uniform_amt
#> 19        total_work_related_self_education_expenses              WRE_self_amt
#> 20                       other_work_related_expenses             WRE_other_amt
#> 21                               interest_deductions            Intrst_Ded_amt
#> 22                               dividend_deductions               Div_Ded_amt
#> 23                                gifts_or_donations                  Gift_amt
#> 24             personal_superannuation_contributions           Non_emp_spr_amt
#> 25                                  total_deductions               Tot_ded_amt
#> 26  reportable_employer_superannuation_contributions   Rptbl_Empr_spr_cont_amt
#> 27                            taxable_income_or_loss            Taxable_Income
#> 28                                 help_debt_balance                 Help_debt
#> 29                                               sex                    Gender
#> 30                                         age_range                 age_range
```

Each pair was matched on the ATO’s own description of the variable.
[`ato_to_taxstats()`](https://charlescoverdale.github.io/ato/reference/ato_to_taxstats.md)
renames the columns of a table:

``` r

people <- ato_individuals_age("2023-24")
renamed <- ato_to_taxstats(people)
changed <- names(renamed) != names(people)
data.frame(before = names(people)[changed], after = names(renamed)[changed])
#>                                               before                     after
#> 1                             taxable_income_or_loss            Taxable_Income
#> 2                                    salary_or_wages                    Sw_amt
#> 3        allowances_earnings_tips_directors_fees_etc              Alow_ben_amt
#> 4  employment_termination_payments_taxable_component              ETP_txbl_amt
#> 5                                     gross_interest               Grs_int_amt
#> 6                                dividends_unfranked         Unfranked_Div_amt
#> 7                                  dividends_franked               Frk_Div_amt
#> 8                          dividends_franking_credit Dividends_franking_cr_amt
#> 9                               total_income_or_loss               Tot_inc_amt
#> 10                   total_work_related_car_expenses               WRE_car_amt
#> 11                      work_related_travel_expenses              WRE_trvl_amt
#> 12      total_work_related_uniform_clothing_expenses           WRE_uniform_amt
#> 13        total_work_related_self_education_expenses              WRE_self_amt
#> 14                       other_work_related_expenses             WRE_other_amt
#> 15                               interest_deductions            Intrst_Ded_amt
#> 16                               dividend_deductions               Div_Ded_amt
#> 17                                gifts_or_donations                  Gift_amt
#> 18                                  total_deductions               Tot_ded_amt
#> 19  reportable_employer_superannuation_contributions   Rptbl_Empr_spr_cont_amt
#> 20                    capital_gains_net_capital_gain                Net_CG_amt
#> 21    capital_gains_total_current_year_capital_gains             Tot_CY_CG_amt
#> 22                                        gross_rent            Gross_rent_amt
#> 23                          rent_interest_deductions          Rent_int_ded_amt
#> 24                     rent_capital_works_deductions          Rent_cap_wks_amt
#> 25                      rent_other_rental_deductions        Other_rent_ded_amt
#> 26                                          net_rent              Net_rent_amt
#> 27             personal_superannuation_contributions           Non_emp_spr_amt
#> 28                                 help_debt_balance                 Help_debt
```

And the other way round, with a sample. This one is made up:

``` r

sample <- data.frame(Gender = c(0, 1, 1), Sw_amt = c(52000, 71000, 0), Taxable_Income = c(50500, 69000, 24000))
ato_to_taxstats(sample, "from_taxstats")
#>   sex salary_or_wages taxable_income_or_loss
#> 1   0           52000                  50500
#> 2   1           71000                  69000
#> 3   1               0                  24000
```

## What the names do not tell you

- **A total is not a person.** A column of this package’s tables is the
  sum over a group. The sample has one person’s amount. Divide by the
  column that ends in `_no` to compare: that is the number of people
  with the item, not everyone in the group.
- **Codes are not words.** In the sample, `Gender` is 0 for male and 1
  for female, and `age_range` runs from 0 (70 and over) to 11 (under
  20).
- **Weights.** Each person in a sample stands for many. The weight
  depends on the size of the sample: see the notes that come with it.
- **Some things are missing.** The samples have no net tax, Medicare
  levy, postcode or state, only a code for a region.

## Checking a sample against the total

Weight the sample up, and compare it with the ATO’s total for the same
year:

``` r

total <- as.data.frame(ato_individuals("2023-24"))
total <- total[total$item %in% c("Individuals", "Taxable income or loss", "Salary or wages"), c("item", "unit", "value")]
total$value <- format(total$value, big.mark = ",")
total
#>                       item unit        value
#> 1              Individuals   no 1.658429e+07
#> 75         Salary or wages   no 1.315534e+07
#> 76         Salary or wages    $ 1.008826e+12
#> 239 Taxable income or loss   no 1.658429e+07
#> 240 Taxable income or loss    $ 1.295674e+12
```

[`ato_reconcile()`](https://charlescoverdale.github.io/ato/reference/ato_reconcile.md)
then sets the ATO’s total beside the budget’s. See
[`vignette("panel-and-reconcile")`](https://charlescoverdale.github.io/ato/articles/panel-and-reconcile.md).
