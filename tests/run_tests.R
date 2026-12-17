# Run the LeoScope test suite from the repository root without installing:
#   Rscript tests/run_tests.R
for (pkg in c("testthat", "pkgload")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop(sprintf("Install the %s package to run the tests.", pkg), call. = FALSE)
  }
}
testthat::test_local(".", stop_on_failure = TRUE)
