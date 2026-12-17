# LeoScope 1.2.0

- Added `xu2024_link_budget`, the single-satellite link budget from Table I of Xu et al. (2024),
  IEEE Transactions on Vehicular Technology, doi:10.1109/TVT.2024.3379017, and an app button that
  loads it. LeoScope reproduces the paper's -101.2 dBm received power.
- `link_budget()` still has no default values.

# LeoScope 1.1.0

- LeoScope is now an R package: install with `remotes::install_github("RProDigest/LeoScope")`,
  open the app with `run_app()`, and read help pages for `link()`, `link_budget()`,
  `snapshot()` and `run_app()`.
- Each satellite can have its own altitude, in `link()` and in the app.
- New optional link budget: `link_budget()` and an app section give received power from EIRP,
  receive antenna gain, atmospheric loss and other losses. There are no default values; every
  term must be supplied.
- In-browser version on GitHub Pages, built with shinylive, so the app runs without R.
- Continuous integration now runs R CMD check on Ubuntu and Windows.

# LeoScope 1.0.0

- First public release: two-satellite slant range, delay and free-space loss on a spherical Earth,
  with a flat-Earth comparison, sky diagram, worked calculations, and CSV and HTML export.
