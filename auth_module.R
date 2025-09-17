# modules/auth_module.R

library(shiny)
library(digest)
library(DBI)
library(shinyjs)

# --- Authentication UI ---
authUI <- function(id) {
  ns <- NS(id)
  tagList(
    useShinyjs(),
    uiOutput(ns("auth_ui"))
  )
}

# --- Authentication Server ---
authServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    user_session <- reactiveVal(NULL)
    
    # --- Check localStorage on load ---
    observe({
      runjs(sprintf("
        var uid = localStorage.getItem('user_id');
        if(uid){
          Shiny.setInputValue('%s', uid, {priority: 'event'});
        }
      ", ns("auto_login")))
    })
    
    # Auto-login if user_id found
    observeEvent(input$auto_login, {
      uid <- input$auto_login
      if (!is.null(uid) && uid != "") {
        user <- dbGetQuery(conn, "SELECT * FROM users WHERE id = ?", params = list(uid))
        if (nrow(user) == 1) {
          user_session(user)
        }
      }
    })
    
    # --- Signup ---
    observeEvent(input$signup_btn, {
      req(input$signup_name, input$signup_email, input$signup_mobile, 
          input$signup_blood, input$signup_password)
      
      hashed_pw <- digest(input$signup_password, algo = "sha256")
      
      dbExecute(conn, 
                "INSERT INTO users (name, email, mobile, blood_group, password, registered_at)
                 VALUES (?, ?, ?, ?, ?, datetime('now'))",
                params = list(input$signup_name, input$signup_email, input$signup_mobile,
                              input$signup_blood, hashed_pw))
      
      new_id <- dbGetQuery(conn, "SELECT last_insert_rowid() AS id")$id
      runjs(sprintf("localStorage.setItem('user_id', '%s');", new_id))
      user <- dbGetQuery(conn, "SELECT * FROM users WHERE id = ?", params = list(new_id))
      user_session(user)
    })
    
    # --- Login ---
    observeEvent(input$login_btn, {
      req(input$login_email, input$login_password)
      hashed_pw <- digest(input$login_password, algo = "sha256")
      
      user <- dbGetQuery(conn, "SELECT * FROM users WHERE email = ? AND password = ?",
                         params = list(input$login_email, hashed_pw))
      if (nrow(user) == 1) {
        runjs(sprintf("localStorage.setItem('user_id', '%s');", user$id))
        user_session(user)
      } else {
        showModal(modalDialog("Invalid credentials!", easyClose = TRUE))
      }
    })
    
    # --- Logout ---
    observeEvent(input$logout_btn, {
      runjs("localStorage.removeItem('user_id');")
      user_session(NULL)
    })
    
    # --- UI Rendering ---
    output$auth_ui <- renderUI({
      if (is.null(user_session())) {
        tagList(
          h2("Campus BloodLink - Login / Sign Up"),
          tabsetPanel(
            tabPanel("Login", 
                     textInput(ns("login_email"), "Email"),
                     passwordInput(ns("login_password"), "Password"),
                     actionButton(ns("login_btn"), "Login", class = "btn-primary")),
            tabPanel("Sign Up",
                     textInput(ns("signup_name"), "Full Name"),
                     textInput(ns("signup_email"), "Email"),
                     textInput(ns("signup_mobile"), "Mobile"),
                     selectInput(ns("signup_blood"), "Blood Group",
                                 c("A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-")),
                     passwordInput(ns("signup_password"), "Password"),
                     actionButton(ns("signup_btn"), "Sign Up", class = "btn-success"))
          )
        )
      }
    })
    
    return(user_session)   # expose user session to app.R
  })
}
