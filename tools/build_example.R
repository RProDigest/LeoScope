# Rebuild docs/example.html from the current code.
# Run from the repository root: Rscript tools/build_example.R
for (f in sort(list.files("R", pattern = "[.]R$", full.names = TRUE))) source(f)
snapshot(link(c(45, 52), h = 360, f = 2000), "docs/example.html")
message("Wrote docs/example.html")
