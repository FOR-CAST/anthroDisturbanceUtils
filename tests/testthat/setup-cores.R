## The tests use at most 2 cores, as CRAN asks. OpenMP and BLAS read their limits when R starts, so
## this R keeps the ones it started with (R-CMD-check.yaml sets them for the GitHub check); the R
## processes the tests start get them from here, and data.table and terra, which read their own at
## run time, are set too.
withr::local_envvar(
  OMP_THREAD_LIMIT = "2",
  OMP_NUM_THREADS = "2",
  OPENBLAS_NUM_THREADS = "2",
  MKL_NUM_THREADS = "2",
  .local_envir = testthat::teardown_env()
)
old_dt_threads <- data.table::setDTthreads(2L)
withr::defer(data.table::setDTthreads(old_dt_threads), envir = testthat::teardown_env())
## terra uses up to 16 threads by default; versions without the option have none to cap
old_terra_threads <- terra::terraOptions(print = FALSE)$threads
if (!is.null(old_terra_threads)) {
  terra::terraOptions(threads = 2)
  withr::defer(terra::terraOptions(threads = old_terra_threads), envir = testthat::teardown_env())
}
