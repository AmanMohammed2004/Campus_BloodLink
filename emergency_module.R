emergencyUI <- function(id) {
  ns <- NS(id)
  fluidPage(
    selectInput(ns("blood_needed"), "Select Required Blood Group", choices = c("A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-")),
    textInput(ns("college_area"), "College or Area"),
    actionButton(ns("search_donors"), "Find Matching Donors"),
    tableOutput(ns("donor_results"))
  )
}

emergencyServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    observeEvent(input$search_donors, {
      donors <- get_donors(conn, group = input$blood_needed, college = input$college_area)
      output$donor_results <- renderTable(donors)
    })
  })
}
