
# Small synthetic corpus reused by the tests below.
make_test_dtm <- function(n_docs = 30, seed = 42) {
  set.seed(seed)
  vocab <- c("sport", "scienc", "data", "analys", "perform", "athlet",
             "train", "method", "result", "model", "injuri", "muscl")
  word_counts <- data.frame(
    doc_id = rep(paste0("doc", seq_len(n_docs)), each = 20),
    stem = sample(vocab, n_docs * 20, replace = TRUE),
    n = sample(1:5, n_docs * 20, replace = TRUE)
  )
  lit_create_dtm(word_counts, min_term_freq = 1, max_term_freq = 1)
}

test_that("lit_plot_topic_terms returns a ggplot for LDA models", {
  dtm <- make_test_dtm()
  model <- suppressMessages(lit_train_lda(dtm, k = 3, method = "vem"))
  p <- lit_plot_topic_terms(model, n_terms = 5)
  expect_s3_class(p, "ggplot")
  p2 <- lit_plot_topic_terms(model, n_terms = 4, topics = c(1, 2))
  expect_s3_class(p2, "ggplot")
  expect_error(lit_plot_topic_terms(list()), "Model type not supported")
})

test_that("lit_plot_topic_frequency returns a ggplot for LDA models", {
  dtm <- make_test_dtm()
  model <- suppressMessages(lit_train_lda(dtm, k = 3, method = "vem"))
  p <- lit_plot_topic_frequency(model, dtm)
  expect_s3_class(p, "ggplot")
  expect_error(lit_plot_topic_frequency(list(), dtm), "Model type not supported")
})

test_that("lit_plot_topic_trends plots topics over years", {
  dtm <- make_test_dtm()
  model <- suppressMessages(lit_train_lda(dtm, k = 3, method = "vem"))
  metadata <- data.frame(
    doc_id = rownames(dtm),
    year = rep(2018:2022, length.out = nrow(dtm))
  )
  p <- lit_plot_topic_trends(model, dtm, metadata)
  expect_s3_class(p, "ggplot")
  expect_error(
    lit_plot_topic_trends(model, dtm, metadata[, "doc_id", drop = FALSE]),
    "year"
  )
  expect_error(lit_plot_topic_trends(list(), dtm, metadata), "Model type not supported")
})

test_that("lit_select_optimal_k returns scores for each k", {
  dtm <- make_test_dtm()
  res <- suppressMessages(
    lit_select_optimal_k(dtm, k_range = c(2, 3), method = "vem", plot = FALSE)
  )
  expect_true(all(c("optimal_k", "results", "plot") %in% names(res)))
  expect_equal(res$results$topics, c(2, 3))
  expect_true(res$optimal_k %in% c(2, 3))
  expect_s3_class(res$plot, "ggplot")
})

test_that("lit_train_lda works with the Gibbs sampler", {
  dtm <- make_test_dtm(n_docs = 20)
  model <- suppressMessages(lit_train_lda(dtm, k = 2, method = "gibbs", iter = 50, burnin = 10))
  expect_s4_class(model, "LDA")
  expect_equal(model@k, 2)
})

test_that("lit_keyword_network returns a ggplot", {
  kw <- data.frame(
    author_keywords = c(
      "machine learning; data science; sport",
      "machine learning; artificial intelligence; sport",
      "data science; statistics; analysis",
      "machine learning; neural networks; sport",
      "data science; machine learning; python"
    ),
    stringsAsFactors = FALSE
  )
  p <- lit_keyword_network(kw, min_cooccurrence = 1, top_n = 10)
  expect_s3_class(p, "ggplot")
  expect_error(
    lit_keyword_network(kw, min_cooccurrence = 100),
    "No keyword pairs found"
  )
})

test_that("convert_dtm_to_stm and calculate_exclusivity return valid output", {
  dtm <- make_test_dtm(n_docs = 20)
  stm_input <- convert_dtm_to_stm(dtm)
  expect_named(stm_input, c("documents", "vocab"))
  expect_length(stm_input$documents, nrow(dtm))
  expect_equal(stm_input$vocab, colnames(dtm))

  model <- suppressMessages(lit_train_lda(dtm, k = 3, method = "vem"))
  phi <- topicmodels::posterior(model)$terms
  ex <- calculate_exclusivity(phi)
  expect_type(ex, "double")
  expect_true(ex >= 0 && ex <= 1)
})

test_that("lit_create_dtm drops rare terms and errors on empty results", {
  wc <- data.frame(
    doc_id = c("d1", "d1", "d2", "d3"),
    stem = c("sport", "rare", "sport", "sport"),
    n = c(1, 1, 2, 1)
  )
  dtm <- suppressMessages(lit_create_dtm(wc, min_term_freq = 2, max_term_freq = 1))
  expect_equal(colnames(dtm), "sport")
  expect_error(
    suppressMessages(lit_create_dtm(wc, min_term_freq = 10, max_term_freq = 1)),
    "No documents remaining"
  )
})
