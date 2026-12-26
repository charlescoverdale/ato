# What the package remembers during a session: the files used, the lists of
# files read from data.gov.au, and the date set by ato_snapshot().
.ato_env <- new.env(parent = emptyenv())
.ato_env$manifest <- list()
.ato_env$datasets <- list()
.ato_env$snapshot_date <- NULL

`%||%` <- function(x, y) if (is.null(x)) y else x
`%|NA|%` <- function(x, y) if (is.na(x)) y else x
