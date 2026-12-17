test_that("app computes, resets and exports", {
  skip_if_not_installed("shiny")
  shiny::testServer(root, {
    session$setInputs(b = 45, a = 52, h = 360, f = 2000)
    expect_equal(results()$range_km, c(496.1766, 449.6202), tolerance = 1e-6)

    session$setInputs(h = 0)
    expect_error(results(), "Altitude")

    # The reset observer runs without error (the browser applies the values).
    session$setInputs(b = 10, h = 550, reset = 1)
    expect_equal(nrow(results()), 2)

    session$setInputs(h = 360, b = 45)
    csv <- read.csv(output$csv)
    expect_equal(csv$satellite, c("B", "A"))
    expect_equal(ncol(csv), 14)
    expect_match(paste(readLines(output$html, warn = FALSE), collapse = ""), "Satellite B")
  })
})
