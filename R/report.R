# LeoScope HTML report: styles, sky diagram, comparison table, worked
# calculations and a standalone snapshot. Source files are kept ASCII-only
# (symbols are HTML entities) so they load in any R locale.

leoscope_version <- "1.2.0"

leoscope_css <- "
body{background:#eef3f7;color:#142e46;margin:0;
  font:16px/1.55 system-ui,-apple-system,'Segoe UI',sans-serif}
.wrap{max-width:1040px;margin:auto;padding:22px}
.head{letter-spacing:3px;font-weight:750;font-size:12px;color:#00796d}
h1{letter-spacing:-1.4px;font-size:32px;margin:6px 0 4px}
.lede{color:#4a6278;margin:0 0 14px}
.card{background:white;border:1px solid #dde6ed;border-radius:18px;padding:20px;
  margin:14px 0;overflow:auto}
.sky{background:#0b2139;border-radius:18px;color:#e8f2ff;padding:12px;text-align:center}
.sky svg{width:100%;display:block}
table{border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums}
caption{text-align:left;font-weight:bold;padding-bottom:8px}
td,th{text-align:right;padding:10px;border-bottom:1px solid #e6ecf1}
td:first-child,th:first-child{text-align:left}
td:nth-child(2),th:nth-child(2){color:#00756b}
td:nth-child(3),th:nth-child(3){color:#b13658}
small{font-size:13px}summary{cursor:pointer;font-weight:bold}
.controls{display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:16px}
.actions{margin-top:6px}
body .btn{border:0;background:#13685f;color:white;border-radius:9px;padding:10px 16px;margin:4px}
body .btn:hover,body .btn:focus{background:#0d514b;color:white}
.foot{color:#6b8093;font-size:13px;margin:18px 0 6px}
@media print{body{background:white}.card,.sky{break-inside:avoid}}
"

# Column name -> table label. The order here is the order of the table rows.
metric_labels <- c(
  elevation_deg = "Elevation (&deg;)",
  zenith_deg = "Zenith angle (&deg;)",
  altitude_km = "Altitude (km)",
  frequency_MHz = "Carrier (MHz)",
  range_km = "Slant range (km)",
  ground_arc_km = "Ground arc (km)",
  tangent_projection_km = "Horizontal projection (km)",
  one_way_ms = "One-way delay (ms)",
  round_trip_ms = "Round trip (ms)",
  fspl_dB = "Free-space loss (dB)",
  flat_range_km = "Flat-Earth range (km)",
  flat_horizontal_km = "Flat-Earth horizontal (km)",
  flat_excess_pct = "Flat range excess (%)"
)

# Extra rows shown only when link_budget() columns are present.
budget_labels <- c(
  eirp_dBW = "EIRP (dBW)",
  rx_gain_dBi = "Receive antenna gain (dBi)",
  atm_loss_dB = "Atmospheric loss (dB)",
  other_loss_dB = "Other losses (dB)",
  rx_power_dBW = "Received power (dBW)",
  rx_power_dBm = "Received power (dBm)"
)

has_budget <- function(x) all(names(budget_labels) %in% names(x))

satellite_names <- c("B", "A")

fmt_num <- function(y) ifelse(is.na(y), "Undefined", sprintf("%.3f", y))

diagram <- function(x) {
  # Rays are drawn at their true elevation; their lengths are normalised.
  ray <- function(i, side, col) {
    a <- x$elevation_deg[i] * pi / 180
    tip_x <- 450 + side * 245 * cos(a)
    tip_y <- 304 - 245 * sin(a)
    path <- seq(0, a, length.out = 64)
    arc <- paste(sprintf("%.2f,%.2f", 450 + side * 80 * cos(path), 304 - 80 * sin(path)),
                 collapse = " ")
    label_x <- 450 + side * 340
    sprintf(paste0(
      '<g stroke="%s" fill="none" stroke-width="3">',
      '<path d="M450 304 L%.2f %.2f"/><polyline points="%s"/>',
      '<circle cx="%.2f" cy="%.2f" r="8" fill="%s"/></g>',
      '<g fill="%s" font-size="22" font-weight="700"><text x="%d" y="63">Satellite %s</text>',
      '<text x="%d" y="94">%.1f&deg;</text></g>',
      '<text x="%d" y="124" fill="#e4eef7" font-size="17">%.2f km</text>'
    ),
    col, tip_x, tip_y, arc, tip_x, tip_y, col, col, label_x, satellite_names[i],
    label_x, x$elevation_deg[i], label_x, x$range_km[i])
  }
  paste0(
    '<div class="sky"><svg viewBox="0 0 900 378" text-anchor="middle" role="img" ',
    'aria-label="Elevation angles of satellites B and A from the local horizon at the phone">',
    '<path d="M30 304H870 M450 304V42" stroke="#91a8bd" stroke-dasharray="6 6"/>',
    '<g fill="#bed0e0" font-size="17"><text x="450" y="27">Zenith &middot; 90&deg;</text>',
    '<text x="120" y="333">Horizon &middot; 0&deg;</text>',
    '<text x="780" y="333">Horizon &middot; 0&deg;</text></g>',
    ray(1, -1, "#51e1c1"), ray(2, 1, "#ff90ae"),
    '<circle cx="450" cy="304" r="8" fill="white"/>',
    '<text x="450" y="342" fill="white" font-size="19">Phone / UE</text></svg>',
    "<small>Angles are measured upwards from the horizon. Opposite directions are ",
    "illustrative. Ray lengths are normalised.</small></div>"
  )
}

comparison_table <- function(x) {
  labels <- c(metric_labels, if (has_budget(x)) budget_labels)
  rows <- vapply(names(labels), function(col) {
    y <- x[[col]]
    sprintf("<tr><th scope=\"row\">%s</th><td>%s</td><td>%s</td><td>%s</td></tr>",
            labels[[col]], fmt_num(y[1]), fmt_num(y[2]), fmt_num(y[1] - y[2]))
  }, character(1))
  paste0(
    '<div class="card"><table><caption>Spherical Earth &nbsp;/&nbsp; Link comparison</caption>',
    '<tr><th scope="col">Metric</th><th scope="col">B</th><th scope="col">A</th>',
    '<th scope="col">B &minus; A</th></tr>',
    paste(rows, collapse = ""), "</table>",
    "<p>Ground arc follows Earth&rsquo;s surface to the point beneath the satellite. ",
    "Horizontal projection is measured along the observer&rsquo;s tangent plane.</p>",
    "<small>At 0&deg; the flat model has no finite intersection. Round trip covers only ",
    "UE &rarr; satellite &rarr; UE. Feeder links and processing delay are not modelled. ",
    "Atmosphere and antenna gains enter only through the link budget, when you supply them.",
    "</small></div>"
  )
}

worked_steps <- function(x, R = earth_radius_km) {
  steps <- vapply(seq_len(nrow(x)), function(i) {
    r <- x[i, ]
    step <- sprintf(paste0(
      "<h4>Satellite %s</h4>",
      "D = &radic;[(%g + %g)&sup2; &minus; (%g cos %g&deg;)&sup2;] &minus; %g sin %g&deg; ",
      "= <b>%.3f km</b><br>",
      "One-way delay = %.3f / %.6f = <b>%.3f ms</b><br>",
      "Free-space loss = 20 log<sub>10</sub>(4&pi; &times; %.3f &times; %g &times; ",
      "10<sup>9</sup> / %.0f) = <b>%.3f dB</b>"
    ),
    satellite_names[i], R, r$altitude_km, R, r$elevation_deg, R, r$elevation_deg,
    r$range_km, r$range_km, light_speed_km_per_ms, r$one_way_ms,
    r$range_km, r$frequency_MHz, light_speed_m_per_s, r$fspl_dB)
    if (has_budget(x)) {
      step <- paste0(step, sprintf(paste0(
        "<br>Received power = %g + %g &minus; %.3f &minus; %g &minus; %g ",
        "= <b>%.3f dBW</b> (%.3f dBm)"
      ), r$eirp_dBW, r$rx_gain_dBi, r$fspl_dB, r$atm_loss_dB, r$other_loss_dB,
      r$rx_power_dBW, r$rx_power_dBm))
    }
    step
  }, character(1))
  paste0(
    '<details open class="card"><summary>Worked calculations</summary>',
    paste(steps, collapse = ""),
    "<p>For elevation &theta;, zenith angle = 90&deg; &minus; &theta;. With R = ", R,
    " km, ground arc = R &times; atan2(D cos &theta;, R + D sin &theta;), with atan2 in ",
    "radians. Horizontal projection = D cos &theta;.</p>",
    "<p>Flat range = h / sin &theta;. Flat horizontal distance = h / tan &theta;. ",
    "Excess = 100 &times; (flat range / D &minus; 1).</p></details>"
  )
}

# Full report body for a two-row link() result (satellite B, then A).
report <- function(x) {
  stopifnot(is.data.frame(x), nrow(x) == 2, all(names(metric_labels) %in% names(x)))
  paste0(diagram(x), comparison_table(x), worked_steps(x))
}

#' Save a standalone HTML report
#'
#' Writes the sky diagram, comparison table and worked calculations for two
#' satellites to an HTML file that opens in any browser without R.
#'
#' @param x A two-row data frame from [link()] (satellite B, then A),
#'   optionally passed through [link_budget()].
#' @param file Path of the HTML file to write.
#' @param generated Time stamp printed in the report footer.
#' @return `file`, invisibly.
#' @examples
#' f <- tempfile(fileext = ".html")
#' snapshot(link(c(45, 52), h = 360, f = 2000), f)
#' @export
snapshot <- function(x, file, generated = Sys.time()) {
  html <- paste0(
    '<!doctype html><html lang="en"><head><meta charset="utf-8">',
    '<meta name="viewport" content="width=device-width,initial-scale=1">',
    "<title>LeoScope report</title><style>", leoscope_css, "</style></head><body>",
    '<main class="wrap"><div class="head">LEOSCOPE / NTN</div>',
    "<h1>Satellite elevation &amp; range</h1>",
    report(x),
    '<p class="foot">Generated by LeoScope ', leoscope_version, " on ",
    format(generated, "%Y-%m-%d %H:%M"), ".</p></main></body></html>"
  )
  writeLines(html, file, useBytes = TRUE)
  invisible(file)
}
