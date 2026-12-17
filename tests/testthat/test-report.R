test_that("report has the diagram, table and worked steps", {
  html <- report(link(c(45, 52)))
  expect_match(html, "<svg", fixed = TRUE)
  expect_match(html, "Satellite B", fixed = TRUE)
  expect_match(html, "Satellite A", fixed = TRUE)
  expect_match(html, "496.177", fixed = TRUE)
  expect_match(html, "449.620", fixed = TRUE)
  expect_match(html, "Worked calculations", fixed = TRUE)
  expect_equal(lengths(regmatches(html, gregexpr("<tr>", html, fixed = TRUE))),
               length(metric_labels) + 1)
})

test_that("undefined flat-Earth values are labelled, not printed as NA", {
  html <- report(link(c(0, 52)))
  expect_match(html, "Undefined", fixed = TRUE)
  expect_false(grepl(">NA<", html, fixed = TRUE))
})

test_that("report rejects anything but two satellites", {
  expect_error(report(link(45)))
})

test_that("snapshot writes a standalone page", {
  f <- tempfile(fileext = ".html")
  snapshot(link(c(45, 52)), f, generated = as.POSIXct("2026-01-01 12:00", tz = "UTC"))
  page <- paste(readLines(f, warn = FALSE), collapse = "\n")
  expect_match(page, "^<!doctype html>")
  expect_match(page, "2026-01-01 12:00", fixed = TRUE)
  expect_match(page, leoscope_version, fixed = TRUE)
})

test_that("report adds budget rows and steps only when present", {
  g <- link(c(45, 52))
  expect_false(grepl("Received power", report(g), fixed = TRUE))
  html <- report(link_budget(g, 30, 0, 0.5, 1))
  expect_match(html, "Received power (dBm)", fixed = TRUE)
  expect_match(html, "Received power = 30", fixed = TRUE)
})

test_that("worked steps show each satellite's own altitude", {
  html <- report(link(c(45, 52), h = c(550, 1200)))
  expect_match(html, "6371 + 550", fixed = TRUE)
  expect_match(html, "6371 + 1200", fixed = TRUE)
})
