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

test_that("the Xu et al. (2024) button runs, and its values give the paper's result", {
  shiny::testServer(leoscope_server, {
    session$setInputs(b = 45, a = 52, h_b = 360, h_a = 360, f = 2000)
    # The button sends update messages to the browser; here we check it runs cleanly.
    expect_no_error(session$setInputs(load_xu2024 = 1))
    # The same values, as the browser would send them back.
    p <- xu2024_link_budget
    session$setInputs(b = 90, a = 90, h_b = 600, h_a = 600, f = 3500,
                      eirp_b = p$eirp_dBW, eirp_a = p$eirp_dBW, rx_gain = p$rx_gain_dBi,
                      atm_b = p$atm_loss_dB, atm_a = p$atm_loss_dB,
                      other_loss = p$other_loss_dB)
    expect_lt(max(abs(results()$rx_power_dBm - p$rx_power_dBm)), 0.05)
  })
})
