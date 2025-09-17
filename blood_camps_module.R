library(shiny)
library(DBI)
library(digest)
library(DT)
library(shinyjs)

bloodCampsUI <- function(id) {
  ns <- NS(id)
  tagList(
    useShinyjs(),
    tags$script(HTML("
Shiny.addCustomMessageHandler('bindDeleteCampButtons', function(ns_prefix) {
document.querySelectorAll('.delete-camp-btn').forEach(function(btn) {
btn.onclick = function() {
var id = this.getAttribute('data-id');
Shiny.setInputValue(ns_prefix + 'delete_camp', id, {priority: 'event'});
};
});
});
")),
    fluidPage(
      h3("Upcoming Blood Donation Camps"),
      DTOutput(ns("camp_table")),
      br(), hr(),
      h4("Doctor Login to Add Blood Camp"),
      uiOutput(ns("login_ui")),
      uiOutput(ns("camp_form_ui"))
    )
  )
}

bloodCampsServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    logged_in <- reactiveVal(FALSE)
    doctor_name <- reactiveVal(NULL)
    refresh_trigger <- reactiveVal(0)
    
    # Ensure blood_camps table exists
    if (!"blood_camps" %in% dbListTables(conn)) {
      dbExecute(conn, "
    CREATE TABLE blood_camps (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      camp_name TEXT,
      location TEXT,
      date TEXT,
      organizer TEXT,
      created_by TEXT,
      created_at TEXT
    )
  ")
    }
    
    getCampData <- reactive({
      refresh_trigger()
      data <- dbGetQuery(conn, "SELECT * FROM blood_camps ORDER BY date ASC")
      
      if ("id" %in% names(data) && isTRUE(logged_in())) {
        data$Delete <- ifelse(
          data$created_by == doctor_name(),
          sprintf('<button class=\"btn btn-danger delete-camp-btn\" data-id=\"%s\">Delete</button>', data$id),
          ""
        )
      }
      
      if ("Delete" %in% names(data)) {
        data[, c("camp_name", "location", "date", "organizer", "Delete"), drop = FALSE]
      } else {
        data[, c("camp_name", "location", "date", "organizer"), drop = FALSE]
      }
    })
    
    output$camp_table <- renderDT({
      datatable(
        getCampData(),
        escape = FALSE,
        selection = "none",
        options = list(pageLength = 5),
        rownames = FALSE
      )
    }, server = FALSE)
    
    # Rebind JS after each refresh
    observe({
      refresh_trigger()
      session$onFlushed(function() {
        session$sendCustomMessage("bindDeleteCampButtons", ns(""))
      }, once = TRUE)
    })
    
    output$login_ui <- renderUI({
      if (!isTRUE(logged_in())) {
        tagList(
          textInput(ns("doc_name"), "Doctor Name"),
          passwordInput(ns("doc_pass"), "Password"),
          actionButton(ns("login_btn"), "Login", class = "btn-primary")
        )
      }
    })
    
    observeEvent(input$login_btn, {
      req(input$doc_name, input$doc_pass)
      if (!"doctors" %in% dbListTables(conn)) return()
      doctors <- dbReadTable(conn, "doctors")
      hashed <- digest(input$doc_pass, algo = "sha256")
      match <- subset(doctors, name == input$doc_name & password == hashed)
      if (nrow(match) == 1) {
        logged_in(TRUE)
        doctor_name(input$doc_name)
        showModal(modalDialog("Login successful!", easyClose = TRUE))
        refresh_trigger(refresh_trigger() + 1)
      } else {
        showModal(modalDialog("Invalid credentials!", easyClose = TRUE))
      }
    })
    
    output$camp_form_ui <- renderUI({
      if (isTRUE(logged_in())) {
        tagList(
          h4("Add a New Blood Camp"),
          textInput(ns("camp_name"), "Camp Name"),
          textInput(ns("location"), "Location"),
          dateInput(ns("date"), "Date"),
          textInput(ns("organizer"), "Organizer"),
          actionButton(ns("submit"), "Add Camp", class = "btn-success")
        )
      }
    })
    
    observeEvent(input$submit, {
      req(input$camp_name, input$location, input$date, input$organizer)
      dbExecute(conn, "
    INSERT INTO blood_camps (camp_name, location, date, organizer, created_by, created_at)
    VALUES (?, ?, ?, ?, ?, ?)",
                params = list(
                  input$camp_name,
                  input$location,
                  as.character(input$date),
                  input$organizer,
                  doctor_name(),
                  as.character(Sys.time())
                )
      )
      showModal(modalDialog("Blood camp added!", easyClose = TRUE))
      refresh_trigger(refresh_trigger() + 1)
      updateTextInput(session, "camp_name", "")
      updateTextInput(session, "location", "")
      updateTextInput(session, "organizer", "")
    })
    
    # Handle Delete Event
    observeEvent(input$delete_camp, {
      req(input$delete_camp)
      all_data <- dbGetQuery(conn, "SELECT * FROM blood_camps")
      row <- subset(all_data, id == as.integer(input$delete_camp))
      
      if (nrow(row) == 1 && row$created_by == doctor_name()) {
        dbExecute(conn, "DELETE FROM blood_camps WHERE id = ?", params = list(input$delete_camp))
        refresh_trigger(refresh_trigger() + 1)
        showModal(modalDialog("Camp deleted!", easyClose = TRUE))
      } else {
        showModal(modalDialog("You can only delete your own camps.", easyClose = TRUE))
      }
    })
  })
}