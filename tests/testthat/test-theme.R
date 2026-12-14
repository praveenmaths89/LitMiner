test_that("theme_litminer produces valid theme", {
  theme_obj <- theme_litminer()

  expect_s3_class(theme_obj, "theme")
  expect_type(theme_obj, "list")
})

test_that("theme_litminer accepts base_size parameter", {
  theme_obj <- theme_litminer(base_size = 14)

  expect_s3_class(theme_obj, "theme")
})

test_that("theme_litminer grid parameter works", {
  theme_with_grid <- theme_litminer(grid = TRUE)
  theme_without_grid <- theme_litminer(grid = FALSE)

  expect_s3_class(theme_with_grid, "theme")
  expect_s3_class(theme_without_grid, "theme")
})
