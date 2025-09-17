findDonorsUI <- function(id) {
ns <- NS(id)
fluidPage(
selectInput(ns("filter_group"), "Blood Group", choices = c("", "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-")),
textInput(ns("filter_college"), "College (optional)"),
actionButton(ns("find"), "Search Donors"),
tableOutput(ns("results"))
)
}

findDonorsServer <- function(id) {
moduleServer(id, function(input, output, session) {
observeEvent(input$find, {
donors <- get_donors(conn, input$filter_group, input$filter_college)
output$results <- renderTable(donors)
})
})
}

