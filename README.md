# LeoScope

[![check](https://github.com/RProDigest/LeoScope/actions/workflows/check.yaml/badge.svg)](https://github.com/RProDigest/LeoScope/actions/workflows/check.yaml)
[![pages](https://github.com/RProDigest/LeoScope/actions/workflows/pages.yaml/badge.svg)](https://github.com/RProDigest/LeoScope/actions/workflows/pages.yaml)

LeoScope is an R package and Shiny app for non-terrestrial network (NTN) link geometry. It
compares two satellites seen from one handset (UE) and, for each, works out the slant range,
propagation delay and free-space path loss on a spherical Earth, alongside a flat-Earth
approximation. If you supply EIRP, antenna gain and losses, it also gives received power.

**Try it in your browser, with no R needed:** <https://rprodigest.github.io/LeoScope/>

The in-browser version runs entirely on your own machine (it uses webR); the first load downloads
R for the browser, so it takes a little while.

## What it shows

For satellites **B** and **A**, each with its own elevation and altitude, and a shared carrier:

| Output | Meaning |
|---|---|
| Slant range | Straight-line distance from the UE to the satellite |
| Ground arc | Distance along the Earth's surface to the point beneath the satellite |
| Horizontal projection | Slant range projected onto the observer's tangent plane |
| One-way and round-trip delay | UE to satellite, and UE to satellite to UE |
| Free-space loss | `20 log10(4 pi d f / c)` |
| Flat-Earth range, horizontal distance and excess | What a flat-Earth model would give, and how far it is from the spherical result |
| Received power (optional) | `EIRP + receive gain - free-space loss - atmospheric loss - other losses` |

The app also draws the two elevation angles on a sky diagram, shows the worked calculations, and
exports the results as CSV or as a standalone HTML report. A sample report is in
[`docs/example.html`](docs/example.html), also at <https://rprodigest.github.io/LeoScope/example.html>.

## Install the package

```r
# install.packages("remotes")
remotes::install_github("RProDigest/LeoScope")

library(LeoScope)
run_app()                                  # the Shiny app
link(c(45, 52), h = c(360, 360), f = 2000)  # the maths
?link                                      # help pages for link, link_budget, snapshot, run_app
```

## Run without installing

You need R 4.1 or later.

- **Windows:** double-click `Start.bat`. It finds `Rscript` on your PATH or under
  `C:\Program Files\R`.
- **RStudio:** open `LeoScope.Rproj` and run `source("run.R")`.
- **Any terminal:** from this folder, run `Rscript run.R`.

On first use `run.R` installs the `shiny` package into your user library if it is missing, which
needs an internet connection once. Stop the app with Esc in RStudio or Ctrl+C in a terminal.

For a PDF, save the HTML report and use your browser's **Print > Save as PDF**.

## Functions

- `link(e, h, f, R)` takes elevation angles in degrees (0 to 90), altitude in km (one shared value
  or one per satellite), carrier in MHz and Earth radius in km (default 6371). It returns one row
  per satellite with `elevation_deg`, `zenith_deg`, `altitude_km`, `frequency_MHz`, `range_km`,
  `ground_arc_km`, `tangent_projection_km`, `one_way_ms`, `round_trip_ms`, `fspl_dB`,
  `flat_range_km`, `flat_horizontal_km` and `flat_excess_pct`.
- `link_budget(x, eirp_dBW, rx_gain_dBi, atm_loss_dB, other_loss_dB)` adds received power in dBW
  and dBm to a `link()` result.
- `snapshot(x, file)` writes a standalone HTML report for two satellites.
- `xu2024_link_budget` holds the published Table I values described below.
- `run_app()` opens the app.

Inputs outside their valid ranges stop with a clear error.

## Link budget values

`link_budget()` has **no default values** for EIRP, receive antenna gain, atmospheric loss or
other losses. It stops if any is missing, and in the app the received-power rows appear only once
every field under **Link budget (optional)** is filled in.

One published set is included, from Table I of:

> Z. Xu, G. Chen, R. Fernandez, Y. Gao and R. Tafazolli, "Enhancement of Direct LEO
> Satellite-to-Smartphone Communications by Distributed Beamforming," *IEEE Transactions on
> Vehicular Technology*, vol. 73, no. 8, pp. 11543-11555, Aug. 2024,
> doi: [10.1109/TVT.2024.3379017](https://doi.org/10.1109/TVT.2024.3379017).

| Table I parameter | Value | How LeoScope uses it |
|---|---|---|
| Distance | 600 km | Satellite overhead (90°) at 600 km altitude |
| Operating frequency | 3.5 GHz | Carrier 3500 MHz |
| Free-space path loss | 158.9 dB | Computed by `link()` (158.89 dB) |
| EIRP | 36.7 dBW | `eirp_dBW` |
| Transmit antenna gain | 37.1 dBi | Already inside the EIRP; not added again |
| Receive antenna gain | 0 dBi | `rx_gain_dBi` |
| Atmospheric losses and rain attenuation | 5 dB | `atm_loss_dB` |
| Losses from transmitter | 2 dB | Part of `other_loss_dB` (2 + 2 = 4 dB) |
| Losses from receiver | 2 dB | Part of `other_loss_dB` |
| Received power calculated | -101.2 dBm | LeoScope gives -101.19 dBm |

In the app, **Load Xu et al. (2024) Table I values** fills these in. In R:

```r
p <- xu2024_link_budget
link_budget(link(90, h = 600, f = 3500), p$eirp_dBW, p$rx_gain_dBi,
            p$atm_loss_dB, p$other_loss_dB)
```

The paper gives a distance rather than an altitude and elevation, so placing the satellite
overhead at 600 km is LeoScope's way of reproducing that distance, not a statement from the paper.

## Model

For elevation angle θ, altitude h and Earth radius R:

- Slant range: `D = sqrt((R + h)^2 - (R cos θ)^2) - R sin θ`
- Ground arc: `R * atan2(D cos θ, R + D sin θ)`
- Horizontal projection: `D cos θ`
- Delay: `D / c`, with c = 299.792458 km/ms
- Free-space loss: `20 log10(4 π D f / c)`
- Flat-Earth range: `h / sin θ`, horizontal distance `h / tan θ`
- Received power: `EIRP + G_rx - FSPL - L_atm - L_other`

Assumptions and limits:

- Sea-level observer on a spherical Earth; elevation is measured from the local horizontal.
- The two satellites are drawn on opposite sides of the zenith for clarity only.
- Round trip covers UE to satellite to UE. Feeder links and processing delay are not modelled.
- Atmospheric loss is a number you enter; LeoScope does not compute it from elevation, frequency
  or weather.
- At 0° elevation the flat-Earth model has no finite intersection, so its values show as
  "Undefined".
- There is no orbit propagation, satellite tracking or handover logic.
- The default example (45°, 52°, 360 km) reproduces a worked illustration; 2000 MHz is
  illustrative.

## Project layout

```
R/geometry.R         link(): the geometry, delay and loss calculations
R/budget.R           link_budget(): optional received power
R/report.R           Sky diagram, comparison table, worked steps and snapshot()
R/app.R              Shiny user interface, server and run_app()
man/                 Help pages (generated with roxygen2)
tests/testthat/      Tests for the maths, budget, report and app server
run.R, Start.bat     Launchers that run the app without installing the package
tools/               Scripts that rebuild docs/example.html and the in-browser site
docs/example.html    Static sample report
```

## Development

```r
install.packages(c("shiny", "testthat", "pkgload", "roxygen2", "lintr"))
```

```sh
Rscript tests/run_tests.R              # tests, without installing the package
Rscript -e 'roxygen2::roxygenise()'    # refresh help pages and NAMESPACE
Rscript -e 'lintr::lint_dir(".")'      # style checks
Rscript tools/build_example.R          # refresh docs/example.html
Rscript tools/build_site.R             # build the in-browser app into _site/ (needs shinylive)
```

On every push to `main`, GitHub Actions runs R CMD check on Ubuntu and Windows and the style
checks, and rebuilds the in-browser app on GitHub Pages.

## Author

Mubanga Nsofu ([RProDigest](https://github.com/RProDigest))

## Licence

GPL (>= 3). See [`LICENSE.md`](LICENSE.md).
