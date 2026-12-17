# Shiny user interface and server. Used by run_app(), by app.R at the
# repository root and by the in-browser (shinylive) build.

example_inputs <- list(b = 45, a = 52, h_b = 360, h_a = 360, f = 2000)

budget_ids <- c("eirp_b", "eirp_a", "rx_gain", "atm_b", "atm_a", "other_loss")

num_input <- function(id, label, value, min = NA, max = NA) {
  shiny::numericInput(id, label, value, min = min, max = max)
}

leoscope_ui <- function() {
  shiny::fluidPage(
    lang = "en",
    title = "LeoScope",
    shiny::tags$head(shiny::tags$style(shiny::HTML(leoscope_css))),
    shiny::div(
      class = "wrap",
      shiny::div(class = "head", "LEOSCOPE / NTN"),
      shiny::h1("Satellite elevation & range"),
      shiny::p(
        class = "lede",
        "Compare two satellites seen from one handset: slant range, delay and free-space ",
        "loss on a spherical Earth, with a flat-Earth comparison."
      ),
      shiny::div(
        class = "card",
        shiny::div(
          class = "controls",
          shiny::sliderInput("b", "Satellite B elevation (degrees)", 0, 90, example_inputs$b,
                             step = 0.5),
          shiny::sliderInput("a", "Satellite A elevation (degrees)", 0, 90, example_inputs$a,
                             step = 0.5),
          num_input("h_b", "Satellite B altitude (km)", example_inputs$h_b, 1, 50000),
          num_input("h_a", "Satellite A altitude (km)", example_inputs$h_a, 1, 50000),
          num_input("f", "Carrier (MHz)", example_inputs$f, 1, 100000)
        ),
        shiny::div(
          class = "actions",
          shiny::actionButton("reset", "Reset example"),
          shiny::downloadButton("csv", "Export CSV"),
          shiny::downloadButton("html", "Save HTML report")
        )
      ),
      shiny::tags$details(
        class = "card",
        shiny::tags$summary("Link budget (optional)"),
        shiny::p(
          "Enter your own reference values, or load the published single-satellite budget ",
          "below. The fields start empty, and received power appears only when every one ",
          "is filled in."
        ),
        shiny::actionButton("load_xu2024", "Load Xu et al. (2024) Table I values"),
        shiny::tags$p(shiny::tags$small(
          "Source: Z. Xu, G. Chen, R. Fernandez, Y. Gao and R. Tafazolli, ",
          shiny::tags$em(paste0("Enhancement of Direct LEO Satellite-to-Smartphone ",
                                "Communications by Distributed Beamforming")),
          ", IEEE Trans. Veh. Technol., 73(8), 2024, Table I. ",
          "It loads 3.5 GHz, both satellites overhead at 600 km (the paper's 600 km distance), ",
          "EIRP 36.7 dBW, receive gain 0 dBi, atmospheric and rain loss 5 dB, and ",
          "transmitter plus receiver losses 2 + 2 dB. The paper's result is -101.2 dBm."
        )),
        shiny::div(
          class = "controls",
          num_input("eirp_b", "Satellite B EIRP (dBW)", NA),
          num_input("eirp_a", "Satellite A EIRP (dBW)", NA),
          num_input("rx_gain", "UE antenna gain (dBi)", NA),
          num_input("atm_b", "Satellite B atmospheric loss (dB)", NA, 0),
          num_input("atm_a", "Satellite A atmospheric loss (dB)", NA, 0),
          num_input("other_loss", "Other losses (dB)", NA, 0)
        )
      ),
      shiny::uiOutput("result"),
      shiny::p(class = "foot", paste0(
        "LeoScope ", leoscope_version,
        ". Use your browser's Print > Save as PDF for a PDF copy."
      ))
    )
  )
}

leoscope_server <- function(input, output, session) {
  shiny::observeEvent(input$reset, {
    shiny::updateSliderInput(session, "b", value = example_inputs$b)
    shiny::updateSliderInput(session, "a", value = example_inputs$a)
    shiny::updateNumericInput(session, "h_b", value = example_inputs$h_b)
    shiny::updateNumericInput(session, "h_a", value = example_inputs$h_a)
    shiny::updateNumericInput(session, "f", value = example_inputs$f)
  })

  shiny::observeEvent(input$load_xu2024, {
    p <- xu2024_link_budget
    shiny::updateSliderInput(session, "b", value = 90)
    shiny::updateSliderInput(session, "a", value = 90)
    shiny::updateNumericInput(session, "h_b", value = p$distance_km)
    shiny::updateNumericInput(session, "h_a", value = p$distance_km)
    shiny::updateNumericInput(session, "f", value = p$frequency_MHz)
    shiny::updateNumericInput(session, "eirp_b", value = p$eirp_dBW)
    shiny::updateNumericInput(session, "eirp_a", value = p$eirp_dBW)
    shiny::updateNumericInput(session, "rx_gain", value = p$rx_gain_dBi)
    shiny::updateNumericInput(session, "atm_b", value = p$atm_loss_dB)
    shiny::updateNumericInput(session, "atm_a", value = p$atm_loss_dB)
    shiny::updateNumericInput(session, "other_loss", value = p$other_loss_dB)
  })

  in_range <- function(x, lo, hi) isTRUE(x >= lo && x <= hi)

  results <- shiny::reactive({
    shiny::validate(
      shiny::need(in_range(input$h_b, 1, 50000) && in_range(input$h_a, 1, 50000),
                  "Altitudes must be 1 to 50,000 km."),
      shiny::need(in_range(input$f, 1, 100000), "Carrier must be 1 to 100,000 MHz.")
    )
    x <- link(c(input$b, input$a), c(input$h_b, input$h_a), input$f)
    values <- lapply(budget_ids, function(id) input[[id]])
    filled <- vapply(values, function(v) is.numeric(v) && length(v) == 1 && is.finite(v),
                     logical(1))
    if (all(filled)) {
      shiny::validate(
        shiny::need(input$atm_b >= 0 && input$atm_a >= 0 && input$other_loss >= 0,
                    "Losses must be 0 dB or more.")
      )
      x <- link_budget(x,
                       eirp_dBW = c(input$eirp_b, input$eirp_a),
                       rx_gain_dBi = input$rx_gain,
                       atm_loss_dB = c(input$atm_b, input$atm_a),
                       other_loss_dB = input$other_loss)
    }
    x
  })

  output$result <- shiny::renderUI(shiny::HTML(report(results())))

  output$csv <- shiny::downloadHandler(
    filename = function() sprintf("LeoScope_%s.csv", format(Sys.Date())),
    content = function(file) {
      utils::write.csv(data.frame(satellite = satellite_names, results()), file,
                       row.names = FALSE)
    }
  )

  output$html <- shiny::downloadHandler(
    filename = function() sprintf("LeoScope_%s.html", format(Sys.Date())),
    content = function(file) snapshot(results(), file)
  )
}

#' Launch the LeoScope app
#'
#' Opens the LeoScope Shiny app, which compares two satellites seen from one
#' handset: slant range, delay, free-space loss and, when you supply the
#' values, received power.
#'
#' @param ... Passed to [shiny::runApp()], for example `port` or
#'   `launch.browser`.
#' @return Called for its side effect of running the app.
#' @examples
#' if (interactive()) run_app()
#' @export
run_app <- function(...) {
  shiny::runApp(shiny::shinyApp(leoscope_ui(), leoscope_server), ...)
}
