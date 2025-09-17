library(shiny)
library(DBI)
library(digest)
library(DT)
library(shinyjs)
library(shinyvalidate)

doctorsUI <- function(id) {
  ns <- NS(id)
  tagList(
    useShinyjs(),
    tags$script(HTML("
      Shiny.addCustomMessageHandler('bindDeleteDoctorButtons', function(ns_prefix) {
        document.querySelectorAll('.delete-btn').forEach(function(btn) {
          btn.onclick = function() {
            var id = this.getAttribute('data-id');
            Shiny.setInputValue(ns_prefix + 'delete_doctor', id, {priority: 'event'});
          };
        });
      });
    ")),
    fluidPage(
      h3("Doctor Registration"),
      textInput(ns("doc_name"), "Full Name"),
      passwordInput(ns("doc_password"), "Password"),
      textInput(ns("doc_specialization"), "Specialization"),
      textInput(ns("doc_college"), "College / Hospital Name"),
      textInput(ns("doc_contact"), "Contact Number"),
      textInput(ns("doc_email"), "Email ID"),
      actionButton(ns("submit_doc"), "Register Doctor", class = "btn-primary"),
      br(), br(),
      h4("Registered Doctors"),
      DTOutput(ns("doc_table"))
    )
  )
}

doctorsServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    trigger <- reactiveVal(0)
    
    # 🔒 Setup shinyvalidate rules
    iv <- InputValidator$new()
    
    iv$add_rule("doc_name", sv_regex("^[A-Za-z ]+$", "Name must contain only letters and spaces."))
    
    iv$add_rule("doc_specialization", sv_regex("^[A-Za-z ]+$", "Specialization must be alphabetic."))
    
    iv$add_rule("doc_contact", sv_regex("^\\d{10}$", "Contact must be exactly 10 digits."))
    
    iv$add_rule("doc_email", sv_email())
    
    iv$enable()
    
    # ✅ Register doctor
    observeEvent(input$submit_doc, {
      if (!iv$is_valid()) {
        iv$show_errors()
        return()
      }
      
      hashed_pw <- digest(input$doc_password, algo = "sha256")
      
      new_doctor <- data.frame(
        name = input$doc_name,
        password = hashed_pw,
        specialization = input$doc_specialization,
        college = input$doc_college,
        contact = input$doc_contact,
        email = input$doc_email,
        registered_at = Sys.time(),
        stringsAsFactors = FALSE
      )
      
      dbWriteTable(conn, "doctors", new_doctor, append = TRUE, row.names = FALSE)
      showModal(modalDialog("Doctor registered successfully!", easyClose = TRUE))
      trigger(trigger() + 1)
      
      # Reset form
      updateTextInput(session, "doc_name", value = "")
      updateTextInput(session, "doc_password", value = "")
      updateTextInput(session, "doc_specialization", value = "")
      updateTextInput(session, "doc_college", value = "")
      updateTextInput(session, "doc_contact", value = "")
      updateTextInput(session, "doc_email", value = "")
    })
    
    # 📋 Show doctors table
    output$doc_table <- renderDT({
      trigger()
      
      if (!"doctors" %in% dbListTables(conn)) return(datatable(data.frame()))
      
      doctors <- dbReadTable(conn, "doctors")
      
      if (!"id" %in% colnames(doctors)) {
        return(datatable(data.frame(Error = "Missing id column in doctors table.")))
      }
      
      doctors$Delete <- sprintf(
        '<button class="btn btn-danger delete-btn" data-id="%s">Delete</button>',
        doctors$id
      )
      
      isolate({
        session$onFlushed(function() {
          session$sendCustomMessage("bindDeleteDoctorButtons", ns(""))
        }, once = TRUE)
      })
      
      datatable(
        doctors[, c("id", "name", "specialization", "college", "contact", "email", "Delete")],
        escape = FALSE,
        selection = "none",
        rownames = FALSE,
        options = list(
          dom = "tip",
          pageLength = 5,
          columnDefs = list(list(targets = 0, visible = FALSE))  # hide id
        )
      )
    }, server = FALSE)
    
    # ❌ Handle delete
    observeEvent(input$delete_doctor, {
      req(input$delete_doctor)
      dbExecute(conn, "DELETE FROM doctors WHERE id = ?", params = list(as.integer(input$delete_doctor)))
      showModal(modalDialog("Doctor deleted successfully!", easyClose = TRUE))
      trigger(trigger() + 1)
    })
  })
}