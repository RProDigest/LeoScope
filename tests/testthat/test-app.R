test_that("app computes, validates and exports", {
  shiny::testServer(leoscope_server, {
    session$setInputs(b = 45, a = 52, h_b = 360, h_a = 360, f = 2000)
    expect_equal(results()$range_km, c(496.1766, 449.6202), tolerance = 1e-6)
    expect_false("rx_power_dBW" %in% names(results()))

    session$setInputs(h_b = 0)
    expect_error(results(), "Altitudes")

    session$setInputs(h_b = 550, h_a = 1200)
    expect_equal(results()$altitude_km, c(550, 1200))

    csv <- read.csv(output$csv)
    expect_equal(csv$satellite, c("B", "A"))
    expect_equal(ncol(csv), 14)
    expect_match(paste(readLines(output$html, warn = FALSE), collapse = ""), "Satellite B")
  })
})

test_that("link budget appears only once every value is entered", {
  shiny::testServer(leoscope_server, {
    session$setInputs(b = 45, a = 52, h_b = 360, h_a = 360, f = 2000,
                      eirp_b = 30, eirp_a = 31, rx_gain = 0, atm_b = 0.5, atm_a = 0.4,
                      other_loss = NA)
    expect_false("rx_power_dBW" %in% names(results()))

    session$setInputs(other_loss = 2)
    x <- results()
    expect_equal(x$rx_power_dBW, c(30, 31) + 0 - x$fspl_dB - c(0.5, 0.4) - 2)
    expect_equal(ncol(read.csv(output$csv)), 20)

    session$setInputs(atm_a = -1)
    expect_error(results(), "Losses")
  })
})

test_that("run_app builds the app object", {
  expect_s3_class(shiny::shinyApp(leoscope_ui(), leoscope_server), "shiny.appobj")
})
