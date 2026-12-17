# Load the app's R/ files the same way Shiny does, from the repository root.
root <- normalizePath(file.path(testthat::test_path(), "..", ".."))
for (f in sort(list.files(file.path(root, "R"), pattern = "[.]R$", full.names = TRUE))) {
  source(f, local = FALSE)
}
