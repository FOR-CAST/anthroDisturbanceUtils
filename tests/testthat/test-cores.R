test_that("the tests use at most 2 cores", {
  expect_identical(Sys.getenv("OMP_THREAD_LIMIT"), "2")
  expect_lte(data.table::getDTthreads(), 2L)
  threads <- terra::terraOptions(print = FALSE)$threads
  skip_if(is.null(threads), "this version of terra has no threads option")
  expect_lte(threads, 2)
})
