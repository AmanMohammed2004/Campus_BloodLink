library(shiny)
library(DBI)
library(digest)

profileUI <- function(id) {
  ns <- NS(id)
  fluidPage(
    h3("My Profile"),
    uiOutput(ns("profile_ui"))
  )
}

profileServer <- function(id, user_session) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    output$profile_ui <- renderUI({
      user <- user_session()
      if (is.null(user)) {
        return(h4("Please log in to see your profile."))
      }
      
      tagList(
        textInput(ns("p_name"), "Full Name", value = user$name),
        textInput(ns("p_email"), "Email", value = user$email),
        textInput(ns("p_mobile"), "Mobile", value = user$mobile),
        selectInput(ns("p_blood"), "Blood Group",
                    choices = c("A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"),
                    selected = user$blood_group),
        passwordInput(ns("p_password"), "Change Password (optional)"),
        actionButton(ns("save_profile"), "Save Changes", class = "btn-success")
      )
    })
    
    # Save changes
    observeEvent(input$save_profile, {
      user <- user_session()
      req(user)
      
      new_pw <- ifelse(input$p_password != "", digest(input$p_password, "sha256"), user$password)
      
      dbExecute(conn, 
                "UPDATE users SET name=?, email=?, mobile=?, blood_group=?, password=? WHERE id=?",
                params = list(input$p_name, input$p_email, input$p_mobile, input$p_blood, new_pw, user$id)
      )
      
      # Refresh session
      updated_user <- dbGetQuery(conn, "SELECT * FROM users WHERE id=?", params = list(user$id))
      user_session(updated_user)
      
      showModal(modalDialog("Profile updated successfully!", easyClose = TRUE))
    })
  })
}
