# modules/about_us_module.R
library(shiny)

aboutUsUI <- function(id) {
  ns <- NS(id)
  fluidPage(
    h2("About Campus BloodLink"),
    tags$hr(),
    tags$p("Campus BloodLink is a smart college blood donation management system 
           designed to connect donors and recipients within the campus community. 
           It streamlines registration, emergency requests, donor search, and 
           event coordination for blood camps."),
    
    tags$h4("Features:"),
    tags$ul(
      tags$li("✔ Register as a blood donor or doctor."),
      tags$li("✔ Send and receive emergency blood requests instantly."),
      tags$li("✔ Find donors by blood group and location."),
      tags$li("✔ Track top donors in the Leaderboard."),
      tags$li("✔ Organize and view upcoming blood donation camps."),
      tags$li("✔ Connect with registered doctors and ambulance services.")
    ),
    
    tags$h4("How to Use:"),
    tags$ol(
      tags$li("Go to the 'Register' section to create your donor profile."),
      tags$li("In case of need, raise an emergency request from the 'Emergency Request' tab."),
      tags$li("Search for donors in the 'Find Donors' section."),
      tags$li("View and participate in upcoming blood camps under 'Blood Camps'."),
      tags$li("Check the 'Leaderboard' to see top blood donors."),
      tags$li("Doctors can log in to manage camps and offer medical guidance.")
    ),
    
    tags$br(),
    tags$p(strong("Together, we save lives! ❤"), style = "color:red; font-size: 18px;")
  )
}

aboutUsServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    # Static info — no server-side logic needed for now
  })
}
