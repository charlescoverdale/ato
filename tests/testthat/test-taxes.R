# Values are from the ATO's own workbooks.

test_that("GST totals are the ATO's", {
  local_ato_files()
  x <- quiet(ato_gst("2023-24"))
  net <- x[x$item == "Net GST" & x$unit == "$m", ]
  expect_equal(net$value[1L], 79289)
  y <- quiet(ato_gst("2024-25"))
  expect_equal(y$value[y$item == "Net GST"][1L], 83017)
})

test_that("employers without tax to pay are not taken for a total", {
  local_ato_files()
  x <- quiet(ato_fbt("2024-25", "industry"))
  none <- x[x$industry == "All Industries", ]
  expect_equal(none$taxable_status, "Non taxable")
  expect_equal(none$returns_no, 70845)
  expect_true("Australian Government Departments" %in% x$industry)
})

test_that("weekly beer clearances have every year and no totals", {
  local_ato_files()
  x <- quiet(ato_excise("beer"))
  # The name of the sheet for 2014-15 ends in a space.
  expect_setequal(unique(x$year), c("2014-15", "2023-24", "2026-27"))
  expect_false("total" %in% x$tariff_item)
  sums <- tapply(x$litres_of_alcohol, x$year, sum)
  expect_equal(unname(sums["2023-24"]), 44791043, tolerance = 1e-6)
  expect_equal(unname(sums["2014-15"]), 45060124, tolerance = 1e-6)
})

test_that("weeks still to come are left out, and weeks with no returns stay", {
  local_ato_files()
  x <- quiet(ato_excise("beer"))
  expect_equal(max(x$week[x$year == "2026-27"]), 18L)
  # The ATO processed nothing in weeks 7 and 8 of 2023-24.
  expect_equal(sum(x$litres_of_alcohol[x$year == "2023-24" & x$week %in% 7:8]), 0)
})

test_that("excise rates have dates, units and one row for each", {
  local_ato_files()
  x <- quiet(ato_excise("excise_rates"))
  expect_s3_class(x$from, "Date")
  petrol <- x[x$tariff_item == "10.05", ]
  expect_gt(nrow(petrol), 1L)
  expect_equal(unique(petrol$unit), "L")
  # In dollars, not cents.
  expect_true(all(petrol$rate > 0.2 & petrol$rate < 0.6))
  light <- x[x$tariff_item == "1.01" & x$from == as.Date("2026-09-01"), ]
  expect_equal(light$rate, 55.83)
})

test_that("fuel tax credit rates cover the days they say", {
  local_ato_files()
  x <- quiet(ato_excise("ftc_rates"))
  now <- x[is.na(x$to) & grepl("^Liquid", x$fuel), ]
  expect_equal(unique(now$from), as.Date("2026-08-03"))
  expect_true(all(x$to >= x$from, na.rm = TRUE))
  expect_true(21.3 %in% now$rate)
})

test_that("withholding is by year, size and industry", {
  local_ato_files()
  x <- quiet(ato_payg("2023-24"))
  expect_equal(x$paygw[x$withholder_type == "Large" & grepl("^A", x$broad_industry)][1L], 1050102629)
})

test_that("gift recipients say what day they are counted on", {
  local_ato_files()
  x <- quiet(ato_charities("2023-24", "gift_recipients"))
  expect_equal(unique(x$as_at), as.Date("2025-10-31"))
  expect_equal(x$number[x$dgr_type == "Public benevolent institutions"], 12337)
})
