test_that("received power is EIRP + gain - losses", {
  x <- link_budget(link(c(45, 52)), eirp_dBW = c(30, 31), rx_gain_dBi = 2,
                   atm_loss_dB = c(0.5, 0.4), other_loss_dB = 1)
  expect_equal(x$rx_power_dBW, c(30, 31) + 2 - x$fspl_dB - c(0.5, 0.4) - 1)
  expect_equal(x$rx_power_dBm, x$rx_power_dBW + 30)
  expect_equal(x$range_km, link(c(45, 52))$range_km)
})

test_that("there are no default budget values", {
  expect_error(link_budget(link(45)), "no default link budget values")
  expect_error(link_budget(link(45), eirp_dBW = 30), "rx_gain_dBi")
})

test_that("bad budget inputs are rejected", {
  g <- link(c(45, 52))
  expect_error(link_budget(g, 30, 0, -1, 0), "atm_loss_dB")
  expect_error(link_budget(g, NA, 0, 0, 0), "eirp_dBW")
  expect_error(link_budget(g, c(1, 2, 3), 0, 0, 0), "length 1 or 2")
  expect_error(link_budget(data.frame(a = 1), 30, 0, 0, 0), "returned by link")
})

test_that("Xu et al. (2024) Table I is reproduced", {
  p <- xu2024_link_budget
  g <- link(90, h = p$distance_km, f = p$frequency_MHz)
  expect_equal(g$range_km, p$distance_km)
  # The paper rounds FSPL and received power to 0.1 dB.
  expect_equal(g$fspl_dB, p$fspl_dB, tolerance = 0.05 / 158.9)
  x <- link_budget(g, p$eirp_dBW, p$rx_gain_dBi, p$atm_loss_dB, p$other_loss_dB)
  expect_lt(abs(x$rx_power_dBm - p$rx_power_dBm), 0.05)
})
