test_that("returns the expected data structure", {
  out <- search_documentation()
  cols <- c(
    "package",
    "libpath",
    "id",
    "name",
    "title",
    "topic",
    "encoding",
    "type",
    "alias",
    "keyword",
    "concept"
  )

  expect_named(out, cols)
  expect_true(length(unique(out$package)) > 1)
  expect_s3_class(out, "data.frame")
})
