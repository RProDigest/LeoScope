# Launch LeoScope in the default browser from this folder, without installing
# the package. Installs shiny into the user library on first use if it is
# missing (needs internet once).
if (!requireNamespace("shiny", quietly = TRUE)) {
  lib <- path.expand(strsplit(Sys.getenv("R_LIBS_USER"), .Platform$path.sep, fixed = TRUE)[[1]][1])
  dir.create(lib, recursive = TRUE, showWarnings = FALSE)
  .libPaths(c(lib, .libPaths()))
  install.packages("shiny", lib = lib, repos = "https://cloud.r-project.org")
}
leoscope <- new.env()
for (f in sort(list.files("R", pattern = "[.]R$", full.names = TRUE))) {
  sys.source(f, envir = leoscope)
}
leoscope$run_app(launch.browser = TRUE, host = "127.0.0.1")
