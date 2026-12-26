# Finding a table in a Taxation Statistics release.
#
# The ATO renumbers its tables: Table 14 of Individuals is occupations since
# 2013-14 but percentiles before that, and Companies Table 5 has been both
# financial ratios and industries by year. So a table is looked up by what
# its file name says it holds, never by its number. TAXSTATS_TABLES gives a
# pattern for each; tests check them against the file list of every release.

# "ts24individual06taxablestatusstatesa4postcode.xlsx" is
# "individual06taxablestatusstatesa4postcode".
table_key <- function(file) {
  key <- tolower(sub("(\\.(xlsx?|csv|zip|pdf))+$", "", basename(file), ignore.case = TRUE))
  key <- gsub("[^a-z0-9]", "", key)
  sub("^(ts[0-9]{2}|taxstats([0-9]{4})?)", "", key)
}

TAXSTATS_TABLES <- list(
  individuals = "^individual.*(selecteditems|01)byyear$",
  individuals_age = "^individual(?=.*lodge?mentmethod)(?=.*state).*age",
  individuals_sex = "^individual(?=.*(gender|sex))(?=.*taxablestatus)(?!.*state).*(age.*taxableincome|taxableincome.*age)",
  individuals_state = "^individual(?=.*(gender|sex))(?=.*taxablestatus)(?!.*(lodge?ment|postcode)).*(state.*taxableincome|taxableincome.*state)",
  individuals_industry = "^individual(?=.*broadindustry).*(gender|sex)",
  individuals_postcode = "^individual.*taxablestatus.*postcode",
  individuals_occupation = "^individual.*occupation.*(gender|sex).*taxableincome",
  companies_snapshot = "^company.*selecteditems(byyear|forincomeyears)",
  companies_net_tax = "^company.*nettax",
  companies_entity_type = "^company.*taxableincometaxablestatus",
  companies_industry = "^company0?4(selecteditemsby)?industry([0-9]*incomeyear)?$",
  companies_industry_by_year = "^company.*industrybyyear",
  companies_ratios = "^company.*financialratios",
  companies_taxable_status = "^company[0-9]*(selecteditemsby)?taxablestatus.*size$",
  companies_size = "^company.*companysize(and)?taxableincome",
  companies_international = "^company.*relatedpartydealings(multiyear|byyear|[0-9]+to)",
  funds_apra = "^fund.*apra",
  funds_smsf = "^fund.*smsf",
  funds_taxable_income = "^fund.*taxableincome",
  gst = "^gst.*gstwetlct",
  gst_net = "^gst.*netgst",
  gst_wet_lct = "^gst.*wetlctbyrange",
  gst_industry = "^gst.*byindustry",
  gst_ratios = "^activitystatementratios5allentities",
  prrt = "^gst.*prrt",
  fbt = "^fbt.*byyear",
  fbt_industry = "^fbt.*industry",
  fbt_size = "^fbt.*rangeso?f?fbt|^fbt.*rangeoffbt",
  payg_withholding = "^payg.*withh?olding|paygi?tw",
  payg_instalments = "^payg.*instal|paygiti",
  fuel_tax_credits = "^excise.*ftc",
  charities_franking_credits = "^charities.*frankingcredits",
  charities_employees = "^charities.*employees",
  charities_gift_recipients = "^charities.*giftrecipients",
  charities_ancillary_funds = "^charities.*ancillaryfunds"
)

# The one file of a release that holds `table`, downloaded. `what` names the
# table in the error for a release without it.
taxstats_file <- function(year, table, what) {
  release <- taxstats_release(year)
  set <- release$dataset
  files <- set$resources
  hit <- which(grepl(TAXSTATS_TABLES[[table]], table_key(files$url), perl = TRUE) &
                 grepl("\\.xlsx?$", files$url, ignore.case = TRUE))
  if (length(hit) == 0L) {
    cli::cli_abort(c("The ATO's {release$year} release of Taxation Statistics has no table of {what}.",
                     "i" = "It does not publish every table in every year. {.code ato_meta(\"{set$id}\")$resource_urls} lists the release's files."),
                   class = "ato_no_table", call = NULL)
  }
  hit <- hit[1L]
  file <- ato_file(files$url[hit], paste0("Taxation Statistics ", release$year, ", ", what),
                   licence = short_licence(set$licence), dataset = set$id, modified = files$modified[hit])
  file$year <- release$year
  file
}
