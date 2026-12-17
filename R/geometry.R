# LeoScope geometry: slant range, delay and free-space loss from a ground
# observer to a satellite.
#
# Model: sea-level observer on a spherical Earth, straight-line propagation in
# vacuum. Inputs are in degrees, kilometres and megahertz. This file has no
# package dependencies, so it can be sourced on its own (see README.md).

earth_radius_km <- 6371
light_speed_km_per_ms <- 299.792458
light_speed_m_per_s <- 299792458

check_range <- function(x, name, lower, upper, lower_open = FALSE) {
  ok <- is.numeric(x) && length(x) > 0 && all(is.finite(x)) &&
    all(if (lower_open) x > lower else x >= lower) && all(x <= upper)
  if (!ok) {
    bound <- if (is.finite(upper)) {
      sprintf("between %g and %g", lower, upper)
    } else {
      sprintf("greater than %g", lower)
    }
    stop(sprintf("`%s` must be finite numbers %s.", name, bound), call. = FALSE)
  }
  invisible(x)
}

#' Link geometry from a ground observer to one or more satellites
#'
#' @param e Elevation angle(s) above the local horizon, in degrees (0 to 90).
#' @param h Satellite altitude above the Earth's surface, in km.
#' @param f Carrier frequency, in MHz.
#' @param R Earth radius, in km.
#' @return A data frame with one row per elevation angle and these columns:
#'   elevation_deg, zenith_deg, altitude_km, frequency_MHz, range_km,
#'   ground_arc_km, tangent_projection_km, one_way_ms, round_trip_ms, fspl_dB,
#'   flat_range_km, flat_horizontal_km, flat_excess_pct.
#'   The flat-Earth columns are NA at 0 degrees, where a flat model has no
#'   finite intersection.
link <- function(e, h = 360, f = 2000, R = earth_radius_km) { # nolint: object_name_linter.
  check_range(e, "e (elevation, degrees)", 0, 90)
  check_range(h, "h (altitude, km)", 0, Inf, lower_open = TRUE)
  check_range(f, "f (carrier, MHz)", 0, Inf, lower_open = TRUE)
  check_range(R, "R (Earth radius, km)", 0, Inf, lower_open = TRUE)

  a <- e * pi / 180
  # Slant range from the law of cosines in the Earth-centre triangle.
  d <- sqrt((R + h)^2 - (R * cos(a))^2) - R * sin(a)
  # Arc along the surface to the sub-satellite point (central angle times R).
  ground <- R * atan2(d * cos(a), R + d * sin(a))
  # Flat-Earth comparison: undefined at 0 degrees.
  flat <- h / ifelse(e == 0, NA_real_, sin(a))

  data.frame(
    elevation_deg = e,
    zenith_deg = 90 - e,
    altitude_km = h,
    frequency_MHz = f,
    range_km = d,
    ground_arc_km = ground,
    tangent_projection_km = d * cos(a),
    one_way_ms = d / light_speed_km_per_ms,
    round_trip_ms = 2 * d / light_speed_km_per_ms,
    # km * MHz = 1e3 m * 1e6 Hz = 1e9 m/s units in the numerator.
    fspl_dB = 20 * log10(4 * pi * d * f * 1e9 / light_speed_m_per_s),
    flat_range_km = flat,
    flat_horizontal_km = flat * cos(a),
    flat_excess_pct = 100 * (flat / d - 1)
  )
}
