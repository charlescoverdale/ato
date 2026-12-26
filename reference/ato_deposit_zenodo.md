# Deposit the files used in this session on Zenodo

The ATO corrects and replaces its files and keeps no old versions. A
copy on Zenodo, with its own DOI, lets others repeat an analysis on the
same data. This collects the files in
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
together with the manifest, and can upload them as a draft.

## Usage

``` r
ato_deposit_zenodo(
  title = NULL,
  description = NULL,
  creators = NULL,
  keywords = c("Australian Taxation Office", "Australia", "taxation statistics"),
  upload = FALSE,
  sandbox = FALSE,
  token = NULL
)
```

## Source

Zenodo's interface: <https://developers.zenodo.org/>.

## Arguments

- title, description:

  The deposit's title and description. By default they say what the
  files are and when they were downloaded.

- creators:

  Who is making the deposit, as a list of lists: each has a `name`
  ("Family name, Given names") and may have an `affiliation` and an
  `orcid`. Needed for an upload.

- keywords:

  Keywords, as text.

- upload:

  `TRUE` to make the draft. `FALSE` (the default) only prepares it.

- sandbox:

  `TRUE` to use Zenodo's test site, which has its own accounts and
  tokens.

- token:

  A Zenodo access token that may write deposits. By default it is read
  from the environment variable `ZENODO_TOKEN`, or
  `ZENODO_SANDBOX_TOKEN` with `sandbox = TRUE`.

## Value

Invisibly, a list: `payload` (what Zenodo is told about the deposit) and
`files`, a data frame with the `path` of each file and its `name` in the
deposit. After an upload also `deposit_id`, `doi` (reserved, and in use
once you publish) and `url`, the address of the draft.

## Details

By default nothing is sent: look at the result first. With
`upload = TRUE` it makes a draft on Zenodo. A draft is private and can
be deleted. You publish it yourself, on Zenodo's website, and that
cannot be undone.

The ATO's files are under Creative Commons Attribution licences, which
allow this as long as the ATO is credited. The description does that and
gives the licence of each file. Zenodo's list has no Australian versions
of these licences, so the deposit itself is marked "Other
(Attribution)".

## See also

Other reproducibility:
[`ato_cite()`](https://charlescoverdale.github.io/ato/reference/ato_cite.md),
[`ato_manifest()`](https://charlescoverdale.github.io/ato/reference/ato_manifest.md),
[`ato_manifest_clear()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_clear.md),
[`ato_manifest_write()`](https://charlescoverdale.github.io/ato/reference/ato_manifest_write.md),
[`ato_sha256()`](https://charlescoverdale.github.io/ato/reference/ato_sha256.md),
[`ato_snapshot()`](https://charlescoverdale.github.io/ato/reference/ato_snapshot.md)

## Examples

``` r
# \donttest{
op <- options(ato.cache_dir = tempdir())
try({
  ato_payg("2023-24")
  d <- ato_deposit_zenodo(creators = list(list(name = "Coverdale, Charles")))
  d$files$name
})
#> Waiting 4s for retry backoff ■■■■■■■■■                       
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■    
#> Waiting 4s for retry backoff ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> Error : Could not look up the dataset "taxation-statistics-2023-24".
#> ✖ data.gov.au answered with an error (HTTP 503).
#> ℹ If data.gov.au is down for long, see `?ato` for how to read the Internet
#>   Archive's copies.
options(op)
# }
```
