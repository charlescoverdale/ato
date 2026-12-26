# Finding and downloading the ATO's files on data.gov.au.
#
# Three rules hold throughout:
#   - "there is no such file" (404) and "the site did not answer" (an outage, a
#     refusal, no connection) are different things, and are reported as such.
#   - a download replaces the saved copy only once it is complete and is the
#     kind of file expected.
#   - a saved copy is used until the catalogue says that the file has changed.
#     If the site is down, saved copies still work.

ATO_BASE_URL <- "https://data.gov.au"

ato_base_url <- function() {
  url <- getOption("ato.base_url", ATO_BASE_URL)
  if (!is.character(url) || length(url) != 1L || is.na(url) || !grepl("^https?://", url)) {
    cli::cli_abort("Option {.code ato.base_url} must be one web address.", call = NULL)
  }
  sub("/+$", "", url)
}

# The Internet Archive holds the site's pages and files but not its catalogue
# service, so there the list of files is read off the dataset's page.
ato_archived <- function() grepl("^https?://web\\.archive\\.org/", ato_base_url())

# One request. `status` in the result is
#   "ok"      the response is in `resp`
#   "missing" there is nothing at this address
#   "failed"  refused, out of order or no connection. `reason` says which.
ato_perform <- function(url) {
  host <- sub("^https?://([^/]+).*$", "\\1", url)
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, "ato R package (https://github.com/charlescoverdale/ato)")
  req <- httr2::req_timeout(req, getOption("ato.timeout", 300))
  req <- httr2::req_options(req, connecttimeout = 20)
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 10, realm = host)
  req <- httr2::req_retry(
    req, max_tries = 3L, max_seconds = 60,
    # httr2 sleeps for as long as the server asks, whatever `max_seconds` says.
    # Report a long wait and let the user choose.
    is_transient = function(resp) {
      wait <- httr2::resp_retry_after(resp)
      httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L) &&
        (is.na(wait) || wait <= 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(resp) FALSE)

  resp <- tryCatch(httr2::req_perform(req), error = function(e) e)
  if (inherits(resp, "error")) {
    cause <- conditionMessage(resp$parent %||% resp)
    return(list(status = "failed", reason = paste0("The connection to ", host, " failed: ", first_line(cause))))
  }
  code <- httr2::resp_status(resp)
  if (code %in% c(404L, 410L)) {
    return(list(status = "missing", reason = paste("There is nothing at", url)))
  }
  if (code >= 400L) {
    return(list(status = "failed", reason = sprintf("%s answered with an error (HTTP %d).", host, code)))
  }
  if (!httr2::resp_has_body(resp)) {
    return(list(status = "failed", reason = paste(host, "sent an empty reply.")))
  }
  list(status = "ok", resp = resp)
}

first_line <- function(x) strsplit(x, "\n", fixed = TRUE)[[1L]][1L]

# Stop because something could not be had. `status` is "missing" or "failed".
# The classes let calling code tell the two apart.
stop_download <- function(message, status) {
  if (status == "failed" && !ato_archived()) {
    message <- c(message, "i" = "If data.gov.au is down for long, see {.code ?ato} for how to read the Internet Archive's copies.")
  }
  cli::cli_abort(message, class = c(if (status == "missing") "ato_not_found" else "ato_unavailable", "ato_download_error"),
                 call = NULL, .envir = parent.frame())
}

# --- Files -------------------------------------------------------------------

ato_cache_name <- function(url) paste0("ato_", cli::hash_md5(url))

# One file: `path`, `url`, `title`, `licence`, `dataset`, `retrieved` (when it
# was downloaded) and `sha256`. It is recorded in the session manifest.
# `modified` is when the catalogue says the file last changed.
ato_file <- function(url, title, licence = NA_character_, dataset = NA_character_,
                     publisher = "Australian Taxation Office", modified = NA_character_, kind = c("xlsx", "xls", "text")) {
  path <- file.path(ato_cache_dir(), ato_cache_name(url))
  have <- file.exists(path)
  changed <- catalogue_time(modified)
  if (!have || (!is.na(changed) && changed > file.mtime(path))) {
    cli::cli_inform(c("i" = "Downloading {title}."))
    got <- ato_download_to(url, kind)
    if (got$status == "ok") {
      if (!file.rename(got$file, path)) {
        file.copy(got$file, path, overwrite = TRUE)
        unlink(got$file)
      }
    } else if (have) {
      cli::cli_warn(c(
        "{title} has changed since you downloaded it on {format(file.mtime(path), '%Y-%m-%d')}, but the new version could not be downloaded. Using the old copy.",
        "x" = "{got$reason}"
      ))
    } else {
      stop_download(c("Could not download {title}.", "x" = "{got$reason}"), got$status)
    }
  }
  out <- list(path = path, url = url, title = title, licence = licence, dataset = dataset,
              publisher = publisher, retrieved = file.mtime(path), sha256 = ato_sha256(path))
  ato_manifest_add(out)
  out
}

# Download to a temporary file in the cache folder, and check that it is data.
ato_download_to <- function(url, kind = c("xlsx", "xls", "text")) {
  got <- ato_perform(url)
  if (got$status != "ok") return(got)
  body <- httr2::resp_body_raw(got$resp)
  # The Internet Archive sends some files still compressed.
  if (length(body) > 2L && identical(body[1:2], as.raw(c(0x1f, 0x8b)))) {
    body <- memDecompress(body, "gzip")
  }
  is <- file_kind(body)
  if (!is %in% kind) {
    what <- switch(is, page = "a web page", pdf = "a PDF", xlsx = "a workbook or zip archive", xls = "an old-style workbook", "something else")
    # A site that is down often answers with a page that says so.
    return(list(status = if (is == "page") "failed" else "missing",
                reason = paste0("Got ", what, ", not a data file, from ", url)))
  }
  file <- tempfile("ato_", tmpdir = ato_cache_dir(), fileext = ".part")
  writeBin(body, file)
  if (is == "xlsx") {
    # A workbook is a zip archive with its index at the end, so one that was
    # cut short cannot be listed.
    whole <- tryCatch(nrow(utils::unzip(file, list = TRUE)) > 0L,
                      error = function(e) FALSE, warning = function(w) FALSE)
    if (!whole) {
      unlink(file)
      return(list(status = "failed", reason = "The download was cut short."))
    }
  }
  list(status = "ok", file = file)
}

# What a file is, from its first bytes.
file_kind <- function(bytes) {
  start <- bytes[seq_len(min(length(bytes), 512L))]
  if (length(start) >= 2L && identical(start[1:2], charToRaw("PK"))) return("xlsx")
  if (length(start) >= 2L && identical(start[1:2], as.raw(c(0xd0, 0xcf)))) return("xls")
  txt <- rawToChar(start[start > as.raw(0) & start < as.raw(128)])
  if (startsWith(txt, "%PDF")) return("pdf")
  if (grepl("^[[:space:]]*<(!doctype|html|\\?xml|head)", txt, ignore.case = TRUE)) return("page")
  "text"
}

# The catalogue gives times in UTC, with or without a fraction of a second.
catalogue_time <- function(x) {
  if (length(x) != 1L || is.na(x) || !nzchar(x)) return(as.POSIXct(NA))
  as.POSIXct(substr(x, 1L, 19L), format = "%Y-%m-%dT%H:%M:%S", tz = "UTC")
}
