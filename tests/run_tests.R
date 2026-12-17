# Run the LeoScope test suite from the repository root:
#   Rscript tests/run_tests.R
if (!requireNamespace("testthat", quietly = TRUE)) {
  stop("Install the testthat package to run the tests: install.packages(\"testthat\")")
}
testthat::test_dir("tests/testthat", stop_on_failure = TRUE)
