# Everything the package downloads goes through get_file().
#
# In this order: a saved copy that needs no checking; the site; an older saved
# copy, with a warning; the Internet Archive's copy, with a warning; an error.
# A download replaces a saved copy only once it is complete and is what was
# expected. "There is no such file" (404) and "the site did not answer" are
# different things and are reported as such.

SITE <- "https://data.gov.au"
ARCHIVE <- "https://web.archive.org"

cache_dir <- function() {
  dir <- getOption("ato.cache_dir", default = tools::R_user_dir("ato", "cache"))
  if (!is.character(dir) || length(dir) != 1L || is.na(dir) || !nzchar(dir)) {
    cli::cli_abort("The option {.code ato.cache_dir} must be the path of one folder.", call = NULL)
  }
  if (!dir.exists(dir) && !dir.create(dir, recursive = TRUE, showWarnings = FALSE)) {
    cli::cli_abort(c("Could not create the folder {.path {dir}} for downloaded files.",
                     "i" = "Choose another with {.code options(ato.cache_dir = )}."), call = NULL)
  }
  dir
}

# The path of a saved copy of `url`.
#   what       what it is, for messages
#   is_right   a function that says whether a file is what was expected
#   stale      TRUE to ask the site even if there is a saved copy
#   archived   the address to look for in the Internet Archive, NULL for none
get_file <- function(url, what, is_right, stale = FALSE, archived = url) {
  path <- file.path(cache_dir(), paste0("ato_", cli::hash_md5(url)))
  saved <- file.exists(path) && is_right(path)
  if (saved && !stale) return(path)

  got <- request(url, is_right)
  if (got$status == "ok") return(keep(got$file, path))
  if (got$status == "missing") {
    cli::cli_abort(c("There is no {what} on data.gov.au.", "x" = "{got$reason}"),
                   class = c("ato_not_found", "ato_download_error"), call = NULL)
  }
  if (saved) {
    cli::cli_warn(c("Could not check {what} on data.gov.au. Using the copy of {day(file.mtime(path))}.", "x" = "{got$reason}"),
                  class = "ato_old_copy")
    return(path)
  }
  second <- "The Internet Archive cannot stand in for this."
  if (!is.null(archived)) {
    copy <- archived_copy(archived, is_right)
    if (copy$status == "ok") {
      # The address that the Archive answers from has the time of its copy. The
      # saved file gets that time, so that a newer one replaces it.
      stamp <- sub("^.*/web/([0-9]{14}).*$", "\\1", copy$url)
      made <- as.POSIXct(stamp, format = "%Y%m%d%H%M%S", tz = "UTC")
      path <- keep(copy$file, path)
      if (!is.na(made)) Sys.setFileTime(path, made)
      cli::cli_warn(c("Could not get {what} from data.gov.au. Using the Internet Archive's copy of {if (is.na(made)) 'an unknown date' else day(made)}.",
                      "x" = "{got$reason}"), class = "ato_old_copy")
      return(path)
    }
    second <- if (copy$status == "missing") "The Internet Archive has no good copy of it." else copy$reason
  }
  cli::cli_abort(c("Could not get {what}.", "x" = "{got$reason}", "x" = "{second}", "i" = "Please try again later."),
                 class = c("ato_unavailable", "ato_download_error"), call = NULL)
}

# The newest good copy in the Internet Archive. Its copy nearest to today comes
# first. That can be an error page, because data.gov.au has at times turned the
# Archive away, so the Archive's index is then asked for the newest copies that
# are not errors.
archived_copy <- function(url, is_right) {
  copy_of <- function(time) request(paste0(ARCHIVE, "/web/", time, "id_/", url), is_right)
  copy <- copy_of(format(Sys.Date(), "%Y%m%d"))
  if (copy$status == "ok" || isTRUE(copy$busy)) return(copy)
  index <- request(paste0(ARCHIVE, "/cdx/search/cdx?url=", utils::URLencode(url, reserved = TRUE),
                          "&filter=statuscode:200&fl=timestamp&limit=-3"), function(path) file_kind(path) == "text")
  if (isTRUE(index$busy)) return(index)
  times <- character()
  if (index$status == "ok") {
    times <- grep("^[0-9]{14}$", trimws(readLines(index$file, warn = FALSE)), value = TRUE)
    unlink(index$file)
  }
  for (time in sort(times, decreasing = TRUE)) {
    copy <- copy_of(time)
    if (copy$status == "ok" || isTRUE(copy$busy)) return(copy)
  }
  list(status = "missing")
}

day <- function(time) trimws(format(time, "%e %B %Y"))

# Move a finished download into place.
keep <- function(file, path) {
  if (!file.rename(file, path)) {
    copied <- file.copy(file, path, overwrite = TRUE)
    unlink(file)
    if (!copied) cli::cli_abort("Could not save a downloaded file in {.path {dirname(path)}}.", call = NULL)
  }
  path
}

# One request, tried up to three times. `status` in the result is
#   "ok"       the reply is in `file`, and came from `url`
#   "missing"  there is nothing at this address
#   "failed"   no connection, an error, or something else than expected
# `reason` says why, and `busy` is TRUE if asking for something else would not
# help. A site that is down is not asked again for five minutes.
request <- function(url, is_right) {
  host <- sub("^https?://([^/]+).*$", "\\1", url)
  known <- .ato_env$down[[host]]
  if (!is.null(known) && Sys.time() < known$until) return(list(status = "failed", reason = known$reason, busy = TRUE))
  failed <- function(reason, down = FALSE, busy = down) {
    if (down) .ato_env$down[[host]] <- list(until = Sys.time() + 300, reason = reason)
    list(status = "failed", reason = reason, busy = busy)
  }

  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, "ato R package (https://github.com/charlescoverdale/ato)")
  # Some files are over 20 MB. Give up when nothing has come for a minute, but let
  # a slow download finish.
  req <- httr2::req_timeout(req, 1200)
  req <- httr2::req_options(req, connecttimeout = 20, low_speed_limit = 100, low_speed_time = 60)
  slow <- startsWith(url, ARCHIVE)
  req <- httr2::req_throttle(req, capacity = if (slow) 1 else 5, fill_time_s = 10, realm = host)
  req <- httr2::req_retry(
    req, max_tries = 3L, max_seconds = 60, retry_on_failure = TRUE,
    # The Internet Archive asks for few requests. The limit above does not
    # count repeats.
    backoff = if (slow) function(i) 10,
    # httr2 sleeps for as long as the server asks, whatever `max_seconds` says.
    # Report a long wait and let the user choose.
    is_transient = function(resp) {
      wait <- httr2::resp_retry_after(resp)
      httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L) && (is.na(wait) || wait <= 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(resp) FALSE)
  resp <- tryCatch(httr2::req_perform(req), error = function(e) e)
  if (inherits(resp, "error")) {
    cause <- strsplit(conditionMessage(resp$parent %||% resp), "\n", fixed = TRUE)[[1L]][1L]
    cause <- sub(" *\\[[^]]*\\]:?$", "", cause)
    return(failed(paste0("The connection to ", host, " failed: ", cause), down = TRUE))
  }
  code <- httr2::resp_status(resp)
  if (code %in% c(404L, 410L)) return(list(status = "missing", reason = paste0("There is nothing at ", url)))
  if (code >= 400L) return(failed(sprintf("%s answered with an error (HTTP %d).", host, code), down = code >= 500L, busy = code >= 500L || code == 429L))
  if (!httr2::resp_has_body(resp)) return(failed(paste(host, "sent an empty reply.")))

  body <- httr2::resp_body_raw(resp)
  # The Internet Archive sends some files still compressed.
  if (length(body) > 2L && identical(body[1:2], as.raw(c(0x1f, 0x8b)))) body <- memDecompress(body, "gzip")
  file <- tempfile("ato_", tmpdir = cache_dir(), fileext = ".part")
  writeBin(body, file)
  if (!is_right(file)) {
    kind <- file_kind(file)
    unlink(file)
    # From the Archive, that is an old page of the site and not its own.
    if (kind == "page") return(failed(paste(host, "sent a web page that is not what was asked for."), down = !slow))
    return(failed(paste(host, "sent a file that is damaged or not what was asked for.")))
  }
  list(status = "ok", file = file, url = httr2::resp_url(resp))
}

# What a file is, from its first bytes. A workbook is a zip archive with its
# index at the end, so one that was cut short is "damaged".
file_kind <- function(path) {
  start <- readBin(path, "raw", 512L)
  if (length(start) == 0L) return("damaged")
  if (length(start) >= 2L && identical(start[1:2], charToRaw("PK"))) {
    inside <- tryCatch(utils::unzip(path, list = TRUE)$Name, error = function(e) NULL, warning = function(w) NULL)
    if (is.null(inside)) return("damaged")
    return(if ("xl/workbook.xml" %in% inside) "workbook" else "zip")
  }
  if (length(start) >= 2L && identical(start[1:2], as.raw(c(0xd0, 0xcf)))) return("workbook")
  text <- rawToChar(start[start > as.raw(0) & start < as.raw(128)])
  if (startsWith(text, "%PDF")) return("pdf")
  if (grepl("^[[:space:]]*<(!doctype|html|\\?xml|head)", text, ignore.case = TRUE)) return("page")
  if (grepl("^[[:space:]]*\\{", text)) return("json")
  "text"
}

is_workbook <- function(path) file_kind(path) == "workbook"

#' Delete the files this package has downloaded
#'
#' Downloaded files are saved, and used again until data.gov.au says that the
#' ATO has changed them. So there is no need to delete them to get the newest
#' data, only to free the space. They are in
#' `tools::R_user_dir("ato", "cache")`, or in the folder set with
#' `options(ato.cache_dir = )`.
#'
#' Only files that this package saved are deleted. Anything else in the folder
#' is left alone.
#'
#' @return The number of files deleted, invisibly.
#' @family downloads
#' @export
#' @examples
#' op <- options(ato.cache_dir = file.path(tempdir(), "ato"))
#' ato_clear_cache()
#' options(op)
ato_clear_cache <- function() {
  dir <- cache_dir()
  files <- list.files(dir, full.names = TRUE)
  files <- files[!dir.exists(files)]
  # The standard folder is the package's own. One that the user chose may hold
  # their own work, so there only names that this package gives count, with
  # those of version 0.1.2 and before.
  if (!is.null(getOption("ato.cache_dir"))) {
    ours <- "^ato_[0-9a-f]{32}$|^ato_[0-9a-f]+\\.part$|^([0-9a-f]{32}|[0-9]{10}_[0-9]{4})(\\.[A-Za-z0-9]+)?(\\.sha256)?$"
    files <- files[grepl(ours, basename(files))]
  }
  others <- length(list.files(dir)) - length(files)
  unlink(files)
  .ato_env$datasets <- list()
  .ato_env$down <- list()
  cli::cli_inform("Deleted {length(files)} downloaded file{?s} from {.path {dir}}.")
  if (others > 0L) cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  invisible(length(files))
}
