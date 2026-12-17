# LeoScope

LeoScope is a small R Shiny tool for non-terrestrial network (NTN) link geometry. It compares two
satellites seen from one handset (UE) and, for each, works out the slant range, propagation delay
and free-space path loss on a spherical Earth, alongside a flat-Earth approximation.

It runs locally in your browser. No data leaves your machine.

## What it shows

For satellites **B** and **A** at a shared altitude and carrier frequency:

| Output | Meaning |
|---|---|
| Slant range | Straight-line distance from the UE to the satellite |
| Ground arc | Distance along the Earth's surface to the point beneath the satellite |
| Horizontal projection | Slant range projected onto the observer's tangent plane |
| One-way and round-trip delay | UE to satellite, and UE to satellite to UE |
| Free-space loss | `20 log10(4 pi d f / c)` |
| Flat-Earth range, horizontal distance and excess | What a flat-Earth model would give, and how far it is from the spherical result |

The app also draws the two elevation angles on a sky diagram, shows the worked calculations, and
exports the results as CSV or as a standalone HTML report.

A sample report is in [`docs/example.html`](docs/example.html). Download it and open it in any
browser; it needs no R.

## Quick start

You need R 4.2 or later.

- **Windows:** double-click `Start.bat`. It finds `Rscript` on your PATH or under
  `C:\Program Files\R`.
- **RStudio:** open `LeoScope.Rproj` and run `source("run.R")`.
- **Any terminal:** from this folder, run `Rscript run.R`.

On first use `run.R` installs the `shiny` package into your user library if it is missing, which
needs an internet connection once. Stop the app with Esc in RStudio or Ctrl+C in a terminal.

For a PDF, save the HTML report and use your browser's **Print > Save as PDF**.

## Using the maths without the app

`R/geometry.R` has no package dependencies:

```r
source("R/geometry.R")
link(c(45, 52), h = 360, f = 2000)
```

`link(e, h, f, R)` takes elevation angles in degrees (0 to 90), altitude in km, carrier in MHz and
Earth radius in km (default 6371). It returns one row per elevation angle with the columns
`elevation_deg`, `zenith_deg`, `altitude_km`, `frequency_MHz`, `range_km`, `ground_arc_km`,
`tangent_projection_km`, `one_way_ms`, `round_trip_ms`, `fspl_dB`, `flat_range_km`,
`flat_horizontal_km` and `flat_excess_pct`. Inputs outside those ranges stop with a clear error.

## Model

For elevation angle θ, altitude h and Earth radius R:

- Slant range: `D = sqrt((R + h)^2 - (R cos θ)^2) - R sin θ`
- Ground arc: `R * atan2(D cos θ, R + D sin θ)`
- Horizontal projection: `D cos θ`
- Delay: `D / c`, with c = 299.792458 km/ms
- Free-space loss: `20 log10(4 π D f / c)`
- Flat-Earth range: `h / sin θ`, horizontal distance `h / tan θ`

Assumptions and limits:

- Sea-level observer on a spherical Earth; elevation is measured from the local horizontal.
- Both satellites share one altitude. They are drawn on opposite sides of the zenith for clarity
  only.
- Round trip covers UE to satellite to UE. Feeder links, processing delay, atmosphere, rain and
  antenna gains are not modelled.
- At 0° elevation the flat-Earth model has no finite intersection, so its values show as
  "Undefined".
- There is no orbit propagation, satellite tracking or handover logic.
- The default example (45°, 52°, 360 km) reproduces a worked illustration; 2000 MHz is
  illustrative.

## Project layout

```
app.R                Shiny user interface and server
R/geometry.R         link(): the geometry, delay and loss calculations
R/report.R           Sky diagram, comparison table, worked steps and HTML export
run.R                Launcher (installs shiny if needed)
Start.bat            Windows launcher
tests/               testthat suite for the maths, the report and the app server
tools/               Script that rebuilds docs/example.html
docs/example.html    Static sample report
```

## Development

```r
install.packages(c("shiny", "testthat", "lintr"))
```

```sh
Rscript tests/run_tests.R          # unit and app server tests
Rscript -e 'lintr::lint_dir(".")'  # style checks
Rscript tools/build_example.R      # refresh docs/example.html
```

GitHub Actions runs the tests on Ubuntu and Windows, and the style checks, on every push and pull
request.

## Author

Mubanga Nsofu ([RProDigest](https://github.com/RProDigest))

## Licence

MIT. See [`LICENSE`](LICENSE).
