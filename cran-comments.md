# CRAN submission comments: ato 0.2.0

## Reason for this submission

Corrects results. Several functions returned a table other than the one their
argument named, or the figures of another year. Results and column names change;
NEWS.md lists every change. Six functions that never returned data now give an
error that says so.

## R CMD check results

To be filled in from the final check before submission.

Tests use small extracts of the published files and need no connection.
Tests that need one are skipped on CRAN. Network examples are in `\donttest{}`
and wrapped in `try()`.

## Downstream dependencies

None on CRAN.
