test_that("slant range matches closed-form special cases", {
  x <- link(c(0, 45, 52, 90))
  # Horizon: tangent line, D = sqrt((R + h)^2 - R^2).
  expect_equal(x$range_km[1], sqrt(6731^2 - 6371^2), tolerance = 1e-12)
  # Zenith: D equals the altitude and the ground arc is zero.
  expect_equal(x$range_km[4], 360, tolerance = 1e-12)
  expect_equal(x$ground_arc_km[4], 0, tolerance = 1e-12)
  # Reference values for the example geometry.
  expect_equal(x$range_km[2:3], c(496.1766, 449.6202), tolerance = 1e-6)
  expect_true(all(diff(x$range_km) < 0))
})

test_that("satellite position lies on the orbit sphere at every elevation", {
  e <- seq(0, 90, by = 0.5)
  y <- link(e)
  r_sat <- sqrt((6371 + y$range_km * sin(e * pi / 180))^2 + y$tangent_projection_km^2)
  expect_equal(r_sat, rep(6731, length(e)), tolerance = 1e-10)
})

test_that("delay and free-space loss are consistent", {
  x <- link(c(10, 45, 80))
  expect_equal(x$round_trip_ms, 2 * x$one_way_ms)
  expect_equal(x$one_way_ms, x$range_km / 299.792458)
  # Doubling the carrier adds 20 log10(2) dB.
  expect_equal(link(45, f = 4000)$fspl_dB - link(45)$fspl_dB, 20 * log10(2))
  # Textbook form: 20 log10(d_km) + 20 log10(f_MHz) + 32.45 dB (approximately).
  expect_equal(x$fspl_dB, 20 * log10(x$range_km) + 20 * log10(2000) + 32.45, tolerance = 1e-3)
})

test_that("flat-Earth comparison is undefined at the horizon only", {
  x <- link(c(0, 30, 90))
  expect_true(is.na(x$flat_range_km[1]))
  expect_true(is.na(x$flat_excess_pct[1]))
  expect_equal(x$flat_range_km[2], 720)
  expect_equal(x$flat_horizontal_km[3], 0, tolerance = 1e-9)
  expect_true(all(x$flat_excess_pct[2:3] >= 0))
})

test_that("output has the documented columns", {
  expect_named(link(45), c(
    "elevation_deg", "zenith_deg", "altitude_km", "frequency_MHz", "range_km",
    "ground_arc_km", "tangent_projection_km", "one_way_ms", "round_trip_ms",
    "fspl_dB", "flat_range_km", "flat_horizontal_km", "flat_excess_pct"
  ))
})

test_that("invalid inputs give clear errors", {
  expect_error(link(-1), "elevation")
  expect_error(link(91), "elevation")
  expect_error(link(NA_real_), "elevation")
  expect_error(link("45"), "elevation")
  expect_error(link(45, h = 0), "altitude")
  expect_error(link(45, f = -5), "carrier")
  expect_error(link(45, R = Inf), "Earth radius")
})

test_that("each satellite can have its own altitude", {
  x <- link(c(45, 52), h = c(550, 1200))
  expect_equal(x$altitude_km, c(550, 1200))
  expect_equal(x$range_km[1], link(45, h = 550)$range_km)
  expect_equal(x$range_km[2], link(52, h = 1200)$range_km)
  expect_error(link(c(10, 20, 30), h = c(500, 600)), "length 1 or 3")
})
