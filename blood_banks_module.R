library(shiny)
library(DT)
library(DBI)
library(RSQLite)
library(shinyjs)
library(shinyvalidate)

bloodBanksUI <- function(id) {
  ns <- NS(id)
  tagList(
    useShinyjs(),
    tags$script(HTML("
      Shiny.addCustomMessageHandler('bindDeleteBankButtons', function(ns_prefix) {
        document.querySelectorAll('.delete-bank-btn').forEach(function(btn) {
          btn.onclick = function() {
            var id = this.getAttribute('data-id');
            Shiny.setInputValue(ns_prefix + 'delete_bank', id, {priority: 'event'});
          };
        });
      });
    ")),
    fluidPage(
      h3("Add & View Blood Banks"),
      textInput(ns("name"), "Blood Bank Name", placeholder = "e.g. City Blood Center"),
      textAreaInput(ns("address"), "Address", rows = 2, placeholder = "Street, City, Zip Code"),
      textInput(ns("contact"), "Contact Number", placeholder = "10-digit phone number"),
      textInput(ns("email"), "Email ID", placeholder = "e.g. info@bloodbank.com"),
      actionButton(ns("add_bank"), "Add Blood Bank", icon = icon("plus"), class = "btn-primary"),
      br(), br(),
      DTOutput(ns("bank_table"))
    )
  )
}

bloodBanksServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    refresh_data <- reactiveVal(0)
    
    # Ensure table exists
    if (!"blood_banks" %in% dbListTables(conn)) {
      dbExecute(conn, "
        CREATE TABLE blood_banks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          address TEXT,
          contact TEXT,
          email TEXT,
          created_at TEXT
        )
      ")
    }
    
    # Validation
    iv <- InputValidator$new()
   
    iv$add_rule("contact", sv_regex("^\\d{10}$", "Contact must be exactly 10 digits"))
    iv$add_rule("email", sv_optional())
    iv$add_rule("email", sv_email("Invalid email format"))
    iv$enable()
    
    # Add blood bank
    observeEvent(input$add_bank, {
      if (!iv$is_valid()) {
        iv$show_errors()
        return()
      }
      
      dbExecute(conn, "
        INSERT INTO blood_banks (name, address, contact, email, created_at)
        VALUES (?, ?, ?, ?, ?)
      ", params = list(
        input$name,
        input$address,
        input$contact,
        input$email,
        Sys.time()
      ))
      
      showModal(modalDialog("Blood bank added successfully!", easyClose = TRUE))
      refresh_data(refresh_data() + 1)
      
      updateTextInput(session, "name", "")
      updateTextAreaInput(session, "address", value = "")
      updateTextInput(session, "contact", "")
      updateTextInput(session, "email", "")
    })
    
    # Display table
    output$bank_table <- renderDT({
      refresh_data()
      data <- dbGetQuery(conn, "SELECT * FROM blood_banks ORDER BY created_at DESC")
      
      if (nrow(data) == 0) return(datatable(data.frame()))
      
      data$Delete <- sprintf(
        '<button class="btn btn-danger delete-bank-btn" data-id="%s">Delete</button>',
        data$id
      )
      
      isolate({
        session$onFlushed(function() {
          session$sendCustomMessage("bindDeleteBankButtons", ns(""))
        }, once = TRUE)
      })
      
      datatable(
        data[, c("id", "name", "address", "contact", "email", "Delete")],
        escape = FALSE,
        rownames = FALSE,
        selection = "none",
        options = list(
          pageLength = 5,
          dom = "tip",
          columnDefs = list(list(targets = 0, visible = FALSE))  # hide id
        )
      )
    }, server = FALSE)
    
    # Delete action
    observeEvent(input$delete_bank, {
      req(input$delete_bank)
      dbExecute(conn, "DELETE FROM blood_banks WHERE id = ?", params = list(as.integer(input$delete_bank)))
      showModal(modalDialog("Blood bank deleted successfully!", easyClose = TRUE))
      refresh_data(refresh_data() + 1)
    })
  })
}
