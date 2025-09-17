library(shiny)
library(DT)
library(shinyvalidate)
library(shinyjs)

ambulanceUI <- function(id) {
  ns <- NS(id)
  tagList(
    useShinyjs(),
    tags$script(HTML("
Shiny.addCustomMessageHandler('bindDeleteAmbulanceButtons', function(ns_prefix) {
document.querySelectorAll('.delete-amb-btn').forEach(function(btn) {
btn.onclick = function() {
var id = this.getAttribute('data-id');
Shiny.setInputValue(ns_prefix + 'delete_ambulance', id, {priority: 'event'});
};
});
});
")),
    fluidPage(
      h3("Ambulance Driver Registration"),
      textInput(ns("driver_name"), "Driver Name"),
      textInput(ns("vehicle_number"), "Vehicle Number"),
      textInput(ns("phone"), "Phone Number"),
      textInput(ns("location"), "Current Location"),
      actionButton(ns("submit"), "Submit", class = "btn btn-success"),
      br(), br(),
      h4("Available Ambulances"),
      DTOutput(ns("ambulance_table"))
    )
  )
}

ambulanceServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    refresh <- reactiveVal(0)
    
    # 🧱 Create table if not exists
    if (!"ambulances" %in% dbListTables(conn)) {
      dbExecute(conn, "
    CREATE TABLE ambulances (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      driver_name TEXT,
      vehicle_number TEXT,
      phone TEXT,
      location TEXT,
      registered_at TEXT
    )
  ")
    }
    
    # ✅ Validation
    iv <- InputValidator$new()
    
    iv$add_rule("driver_name", sv_regex("^[A-Za-z ]+$", "Name must contain only letters and spaces."))
  
    iv$add_rule("phone", sv_regex("^\\d{10}$", "Phone must be 10 digits."))
    
    iv$enable()
    
    # ➕ Insert Ambulance
    observeEvent(input$submit, {
      if (!iv$is_valid()) {
        iv$show_errors()
        return()
      }
      
      dbExecute(conn, "
    INSERT INTO ambulances (driver_name, vehicle_number, phone, location, registered_at)
    VALUES (?, ?, ?, ?, ?)",
                params = list(
                  input$driver_name,
                  input$vehicle_number,
                  input$phone,
                  input$location,
                  Sys.time()
                )
      )
      showModal(modalDialog("Ambulance registered successfully!", easyClose = TRUE))
      refresh(refresh() + 1)
      
      updateTextInput(session, "driver_name", "")
      updateTextInput(session, "vehicle_number", "")
      updateTextInput(session, "phone", "")
      updateTextInput(session, "location", "")
    })
    
    # 📋 Show Table
    output$ambulance_table <- renderDT({
      refresh()
      if (!"ambulances" %in% dbListTables(conn)) return()
      
      data <- dbGetQuery(conn, "SELECT * FROM ambulances ORDER BY registered_at DESC")
      
      if (!"id" %in% colnames(data)) return(datatable(data.frame(Error = "Missing id column")))
      
      data$Delete <- sprintf(
        '<button class="btn btn-danger delete-amb-btn" data-id="%s">Delete</button>',
        data$id
      )
      
      isolate({
        session$onFlushed(function() {
          session$sendCustomMessage("bindDeleteAmbulanceButtons", ns(""))
        }, once = TRUE)
      })
      
      datatable(
        data[, c("id", "driver_name", "vehicle_number", "phone", "location", "Delete")],
        escape = FALSE,
        selection = "none",
        rownames = FALSE,
        options = list(
          dom = "tip",
          pageLength = 5,
          columnDefs = list(list(targets = 0, visible = FALSE))
        )
      )
    }, server = FALSE)
    
    # ❌ Handle delete
    observeEvent(input$delete_ambulance, {
      req(input$delete_ambulance)
      dbExecute(conn, "DELETE FROM ambulances WHERE id = ?", params = list(as.integer(input$delete_ambulance)))
      showModal(modalDialog("Ambulance deleted successfully!", easyClose = TRUE))
      refresh(refresh() + 1)
    })
  })
}