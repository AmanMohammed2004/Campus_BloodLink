library(shiny)
library(shinyWidgets)
library(shinyvalidate)

registerUI <- function(id) {
  ns <- NS(id)
  fluidPage(
    tags$style(HTML("
body {
  background: lightblue;
  min-height: 100vh;
  padding-top: 50px;
}
.register-box {
  background: white;
  border-radius: 15px;
  padding: 30px 40px;
  max-width: 500px;
  margin: auto;
  box-shadow: 0 8px 20px rgba(0,0,0,0.15);
}
.toggle-radio .btn {
  border-radius: 30px;
  font-weight: 600;
  padding: 10px 25px;
  color: #a30000;
  border: 2px solid #a30000;
  background-color: transparent;
  transition: all 0.3s ease;
}
.toggle-radio .btn.active,
.toggle-radio .btn:focus,
.toggle-radio .btn:hover {
  background-color: #a30000 !important;
  color: white !important;
  border-color: #a30000 !important;
  box-shadow: 0 4px 12px rgba(163,0,0,0.5);
}
.btn-submit {
  background-color: #4caf50 !important;
  border: none;
  color: white;
  font-weight: 700;
  padding: 12px 0;
  font-size: 18px;
  border-radius: 40px;
  width: 100%;
  box-shadow: 0 6px 15px rgba(76,175,80,0.5);
  transition: background-color 0.3s ease;
}
.btn-submit:hover {
  background-color: #388e3c !important;
}
")),
    div(class = "register-box",
        h2(style = "color: #a30000; text-align:center; margin-bottom: 25px;", "Register as Donor / Receiver"),
        
        div(class = "toggle-radio",
            shinyWidgets::radioGroupButtons(
              inputId = ns("role"),
              label = NULL,
              choices = c("Donor", "Receiver"),
              selected = "Donor",
              status = "danger",
              justified = TRUE,
              checkIcon = list(
                yes = icon("check-circle"),
                no = icon("circle")
              ),
              individual = TRUE,
              size = "lg"
            )
        ),
        
        br(),
        textInput(ns("name"), "Full Name", placeholder = "Enter your full name"),
        selectInput(ns("blood_group"), "Blood Group", choices = c("", "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-")),
        textInput(ns("college"), "College Name", placeholder = "Enter your college name"),
        textInput(ns("phone"), "Phone Number", placeholder = "Enter your phone number"),
        br(),
        actionButton(ns("submit"), "Register Now", class = "btn-submit")
    )
  )
}

registerServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    # Setup validation
    iv <- InputValidator$new()
    iv$add_rule("blood_group", sv_required("Please select a blood group"))
    iv$add_rule("phone", sv_regex("^\\d{10}$", "Phone number must be 10 digits"))
    iv$enable()
    
    observeEvent(input$submit, {
      if (!iv$is_valid()) return()
      
      if (input$role == "Donor") {
        # Donor registration: Save to DB
        new_entry <- data.frame(
          name = input$name,
          role = input$role,
          blood_group = input$blood_group,
          college = input$college,
          phone = input$phone,
          created_at = Sys.time(),
          stringsAsFactors = FALSE
        )
        
        # Save to DB
        save_user(conn, new_entry)
        
        showModal(modalDialog(
          title = "Registration Successful",
          "You have been registered as a donor!",
          easyClose = TRUE
        ))
      } else {
        # Receiver action: Just show popup
        showModal(modalDialog(
          title = "Blood Request Submitted",
          "Thank you. Your blood request has been noted. Donors will be notified.",
          easyClose = TRUE
        ))
        
        # Optional: Insert to another table or send alert
      }
      
      # Reset form
      updateTextInput(session, "name", "")
      updateSelectInput(session, "blood_group", selected = "")
      updateTextInput(session, "college", "")
      updateTextInput(session, "phone", "")
    })
  })
}
