# Reading a dataset's page as the Internet Archive saved it. Used only when the
# option ato.base_url points there, because data.gov.au itself does not answer.

# The list of files on a data.gov.au dataset page, in the shape the site's own
# interface gives it (see ato_dataset()). The site has changed its layout, so
# this relies on two things that all saved versions share: each file is an
# <li class="resource-item">, and its address contains "/download/".
page_dataset <- function(html, id) {
  items <- strsplit(html, "<li class=\"resource-item\"", fixed = TRUE)[[1L]][-1L]
  resources <- lapply(items, function(item) {
    url <- first_match(item, "(https?://(www\\.)?data\\.gov\\.au)?/data/dataset/[^\"'<> ]*/download/[^\"'<> ?]+")
    if (is.na(url)) return(NULL)
    url <- sub("^(https?://(www\\.)?data\\.gov\\.au)?", "https://data.gov.au", url)
    name <- first_group(item, "class=\"resource-name\"[^>]*>(.*?)</a>")
    if (is.na(name)) name <- first_group(item, "class=\"heading\"[^>]*title=\"([^\"]*)\"")
    licence <- first_group(item, "resource-license\">(.*?)</div>")
    list(name = if (is.na(name)) basename(url) else page_text(name), url = url,
         licence = if (is.na(licence)) NULL else page_text(licence))
  })
  resources <- Filter(Negate(is.null), resources)
  title <- first_group(html, "<title>(.*?)</title>")
  licences <- unlist(lapply(resources, function(r) r$licence))
  list(
    id = id,
    title = if (is.na(title)) id else trimws(sub("( - Dataset)? - data\\.gov\\.au$", "", page_text(title), ignore.case = TRUE)),
    notes = "",
    licence = if (length(licences) > 0L) names(which.max(table(licences))) else NA_character_,
    modified = first_group(html, "schema:dateModified\": \"([^\"]*)\""),
    resources = data.frame(
      name = vapply(resources, function(r) r$name, ""),
      url = vapply(resources, function(r) r$url, ""),
      modified = rep(NA_character_, length(resources))
    )
  )
}

first_match <- function(x, pattern) {
  hit <- regmatches(x, regexpr(pattern, x, perl = TRUE))
  if (length(hit) == 0L) NA_character_ else hit
}

first_group <- function(x, pattern) {
  hit <- regmatches(x, regexec(paste0("(?s)", pattern), x, perl = TRUE))[[1L]]
  if (length(hit) < 2L) NA_character_ else hit[2L]
}

# Text out of a piece of HTML.
page_text <- function(x) {
  x <- gsub("<[^>]+>", " ", x)
  for (code in list(c("&amp;", "&"), c("&#39;", "'"), c("&#34;", "\""), c("&quot;", "\""),
                    c("&nbsp;", " "), c("&lt;", "<"), c("&gt;", ">"))) {
    x <- gsub(code[1L], code[2L], x, fixed = TRUE)
  }
  trimws(gsub("[[:space:]]+", " ", x))
}
