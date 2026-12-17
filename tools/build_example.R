# Rebuild docs/example.html from the current code.
# Run from the repository root: Rscript tools/build_example.R
source("R/geometry.R")
source("R/report.R")
snapshot(link(c(45, 52), h = 360, f = 2000), "docs/example.html")
message("Wrote docs/example.html")
