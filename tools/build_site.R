# Build the in-browser (shinylive) version of LeoScope into _site/.
# Run from the repository root: Rscript tools/build_site.R
# Needs the shinylive package and an internet connection the first time.
app_dir <- "site_app"
unlink(c(app_dir, "_site"), recursive = TRUE)
dir.create(app_dir)
# One self-contained app.R: the package code followed by the app object.
code <- unlist(lapply(sort(list.files("R", pattern = "[.]R$", full.names = TRUE)), readLines))
writeLines(c(code, "", "shiny::shinyApp(leoscope_ui(), leoscope_server)"),
           file.path(app_dir, "app.R"))
shinylive::export(app_dir, "_site")
file.copy("docs/example.html", file.path("_site", "example.html"), overwrite = TRUE)
unlink(app_dir, recursive = TRUE)
message("Wrote _site/")
