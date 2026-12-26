# Functions that have been removed

These stop with an explanation. None of them ever returned the figures
it promised.

## Usage

``` r
ato_state_tax(...)

ato_international(...)

ato_rba(...)

ato_compliance(...)

ato_division293(...)

ato_whm(...)
```

## Arguments

- ...:

  Ignored.

## Value

Nothing. They always stop.

## Details

- `ato_state_tax()` always returned an empty table. The ATO does not
  collect state taxes. The Australian Bureau of Statistics publishes
  them in *Taxation Revenue, Australia*.

- `ato_international()` returned five numbers typed into the package.
  Use `get_oecd_tax()` in the readoecd package.

- `ato_rba()` read a table of the Reserve Bank that has GDP and income,
  not tax. For the Commonwealth's tax receipts see
  `ato_crosswalk("budget")`.

- `ato_compliance()` looked for datasets that do not exist. For what the
  ATO thinks it fails to collect see
  [`ato_tax_gaps()`](https://charlescoverdale.github.io/ato/reference/ato_tax_gaps.md).

- `ato_division293()` always stopped. The ATO publishes no table of the
  extra tax on contributions of high earners.

- `ato_whm()` always stopped. Taxation Statistics has one item on
  working holiday makers, their net income, in
  [`ato_individuals()`](https://charlescoverdale.github.io/ato/reference/ato_individuals.md).
