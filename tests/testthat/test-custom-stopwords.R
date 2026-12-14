
stopword_test_data <- data.frame(
  abstract = c(
    "Running runners run quickly during training sessions",
    "Studies of study design in running athletes",
    "Training sessions improve running economy"
  ),
  stringsAsFactors = FALSE
)

test_that("custom_stopwords given as words are removed after stemming", {
  res <- suppressMessages(
    lit_preprocess_text(stopword_test_data, custom_stopwords = c("running", "studies"))
  )
  run_stem <- SnowballC::wordStem("running")
  study_stem <- SnowballC::wordStem("studies")
  expect_false(run_stem %in% res$stem)
  expect_false(study_stem %in% res$stem)
  expect_false("running" %in% res$stem)
  expect_false("studies" %in% res$stem)
})

test_that("custom_stopwords given as stems are still removed", {
  res <- suppressMessages(
    lit_preprocess_text(stopword_test_data, custom_stopwords = SnowballC::wordStem("running"))
  )
  expect_false(SnowballC::wordStem("running") %in% res$stem)
})

test_that("custom_stopwords matching ignores case and leaves other terms", {
  base <- suppressMessages(lit_preprocess_text(stopword_test_data))
  res <- suppressMessages(
    lit_preprocess_text(stopword_test_data, custom_stopwords = "RUNNING")
  )
  expect_false(SnowballC::wordStem("running") %in% res$stem)
  expect_true("train" %in% res$stem)
  expect_equal(
    setdiff(unique(base$stem), SnowballC::wordStem("running")),
    unique(res$stem)
  )
})

test_that("custom_stopwords = NULL leaves results unchanged", {
  a <- suppressMessages(lit_preprocess_text(stopword_test_data))
  b <- suppressMessages(lit_preprocess_text(stopword_test_data, custom_stopwords = NULL))
  expect_equal(a, b)
})
