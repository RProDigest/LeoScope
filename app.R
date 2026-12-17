# LeoScope: satellite elevation, slant range, delay and free-space loss.
# Run with shiny::runApp() from this folder, or source("run.R").
# Files in R/ (geometry.R, report.R) are loaded automatically by Shiny.

library(shiny)

defaults <- list(b = 45, a = 52, h = 360, f = 2000)

ui <- fluidPage(
  lang = "en",
  title = "LeoScope",
  tags$head(tags$style(HTML(leoscope_css))),
  div(
    class = "wrap",
    div(class = "head", "LEOSCOPE / NTN"),
    h1("Satellite elevation & range"),
    p(class = "lede",
      "Compare two satellites seen from one handset: slant range, delay and free-space loss ",
      "on a spherical Earth, with a flat-Earth comparison."),
    div(
      class = "card",
      div(
        class = "controls",
        sliderInput("b", "Satellite B elevation (degrees)", 0, 90, defaults$b, step = 0.5),
        sliderInput("a", "Satellite A elevation (degrees)", 0, 90, defaults$a, step = 0.5),
        numericInput("h", "Shared altitude (km)", defaults$h, min = 1, max = 50000),
        numericInput("f", "Carrier (MHz)", defaults$f, min = 1, max = 100000)
      ),
      div(
        class = "actions",
        actionButton("reset", "Reset example"),
        downloadButton("csv", "Export CSV"),
        downloadButton("html", "Save HTML report")
      )
    ),
    uiOutput("result"),
    p(class = "foot", paste0("LeoScope ", leoscope_version,
                             ". Use your browser's Print > Save as PDF for a PDF copy."))
  )
)

server <- function(input, output, session) {
  observeEvent(input$reset, {
    updateSliderInput(session, "b", value = defaults$b)
    updateSliderInput(session, "a", value = defaults$a)
    updateNumericInput(session, "h", value = defaults$h)
    updateNumericInput(session, "f", value = defaults$f)
  })

  results <- reactive({
    validate(
      need(isTRUE(input$h >= 1 && input$h <= 50000), "Altitude must be 1 to 50,000 km."),
      need(isTRUE(input$f >= 1 && input$f <= 100000), "Carrier must be 1 to 100,000 MHz.")
    )
    link(c(input$b, input$a), input$h, input$f)
  })

  output$result <- renderUI(HTML(report(results())))

  output$csv <- downloadHandler(
    filename = function() sprintf("LeoScope_%s.csv", format(Sys.Date())),
    content = function(file) {
      write.csv(data.frame(satellite = satellite_names, results()), file, row.names = FALSE)
    }
  )

  output$html <- downloadHandler(
    filename = function() sprintf("LeoScope_%s.html", format(Sys.Date())),
    content = function(file) snapshot(results(), file)
  )
}

shinyApp(ui, server)
