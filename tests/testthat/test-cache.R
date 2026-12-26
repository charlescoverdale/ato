test_that("clearing the cache leaves the user's own files alone", {
  dir <- local_empty_cache()
  mine <- c("ato_0123456789abcdef0123456789abcdef", "ato_1a2b3c.part", "0123456789abcdef0123456789abcdef.xlsx",
            "0123456789abcdef0123456789abcdef.xlsx.sha256", "0000012345_0100.csv")
  own <- c("thesis.docx", "my_data.rds", "tax_2024.xlsx", "model.sha256", "ato_notes.txt")
  dir.create(file.path(dir, "results"))
  for (f in c(mine, own, "results/model.csv")) writeLines("x", file.path(dir, f))
  expect_equal(ato_cache_info()$n_files, length(mine))
  expect_message(ato_clear_cache(), "Left 6 other")
  expect_setequal(list.files(dir, recursive = TRUE), c(own, "results/model.csv"))
})

test_that("the package's own folder is emptied whatever the file names", {
  local_empty_cache()
  home <- tempfile("cache_home_")
  old <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = home)
  local_options_free(list(ato.cache_dir = NULL))
  on.exit({
    if (is.na(old)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = old)
    unlink(home, recursive = TRUE)
  }, add = TRUE)
  dir <- ato_cache_dir()
  expect_equal(dir, tools::R_user_dir("ato", "cache"))
  writeLines("x", file.path(dir, "file_from_an_old_version.rds"))
  quiet(ato_clear_cache())
  expect_length(list.files(dir), 0L)
})

test_that("the size of an empty cache is zero", {
  local_empty_cache()
  x <- ato_cache_info()
  expect_equal(x$n_files, 0L)
  expect_equal(x$size_bytes, 0)
  expect_equal(nrow(x$files), 0L)
})
