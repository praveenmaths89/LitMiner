test_that("lit_compare_models() works when stm is installed", {
  skip_if_not_installed("stm")

  set.seed(42)
  n_docs <- 30
  vocab <- c("sport", "scienc", "data", "analys", "perform", "athlet",
             "train", "method", "result", "model", "injuri", "muscl")
  word_counts <- data.frame(
    doc_id = rep(paste0("doc", seq_len(n_docs)), each = 20),
    stem = sample(vocab, n_docs * 20, replace = TRUE),
    n = sample(1:5, n_docs * 20, replace = TRUE)
  )
  dtm <- suppressMessages(lit_create_dtm(word_counts, min_term_freq = 1, max_term_freq = 1))

  result <- suppressMessages(lit_compare_models(dtm, k = 3, verbose = FALSE))

  expect_false(is.null(result$models$stm))
  expect_true("STM" %in% result$metrics$model)
  stm_row <- result$metrics[result$metrics$model == "STM", ]
  expect_true(is.finite(stm_row$coherence))
  expect_true(is.finite(stm_row$exclusivity))
  expect_true(result$recommendation %in% result$metrics$model)
})
