library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(shinyjs)
library(DBI)
library(RSQLite)
library(dplyr)
library(digest)
library(DT)
library(jsonlite)

source("global.R")

source("modules/register_module.R")
source("modules/emergency_module.R")
source("modules/find_donors_module.R")
source("modules/leaderboard_module.R")
source("modules/doctors_module.R")
source("modules/blood_camps_module.R")
source("modules/blood_banks_module.R") # optional
source("modules/ambulance_module.R")
source("modules/about_us_module.R")
source("modules/profile_module.R")

# NEW module

ui <- dashboardPage(
  dashboardHeader(title = "Campus BloodLink"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Register", tabName = "register", icon = icon("user-plus")),
      menuItem("Emergency Request", tabName = "emergency", icon = icon("exclamation-triangle")),
      menuItem("Find Donors", tabName = "search", icon = icon("search")),
      menuItem("Leaderboard", tabName = "leaderboard", icon = icon("trophy")),
      menuItem("Doctors", tabName = "doctors", icon = icon("user-md")),
      menuItem("Blood Camps", tabName = "blood_camps", icon = icon("hand-holding-droplet")),
      menuItem("Blood Banks", tabName = "blood_banks", icon = icon("tint")),
      menuItem("Ambulance", tabName = "ambulance", icon = icon("ambulance")),
      menuItem("About Us", tabName = "about_us", icon = icon("info-circle")),
      menuItem("My Profile", tabName = "profile", icon = icon("user"))
      
    )
  ),
  dashboardBody(
    useShinyjs(),
    tags$head(
      includeCSS("www/styles.css")
    ),
    tabItems(
      tabItem(tabName = "register", registerUI("register")),
      tabItem(tabName = "emergency", emergencyUI("emergency")),
      tabItem(tabName = "search", findDonorsUI("search")),
      tabItem(tabName = "leaderboard", leaderboardUI("leaderboard")),
      tabItem(tabName = "doctors", doctorsUI("doctors")),
      tabItem(tabName = "blood_camps", bloodCampsUI("blood_camps")),
      tabItem(tabName = "blood_banks", bloodBanksUI("blood_banks")),
      tabItem(tabName = "ambulance", ambulanceUI("ambulance")),
      tabItem(tabName = "about_us", aboutUsUI("about_us")),
      tabItem(tabName = "profile", profileUI("profile"))
      
      
    )
  )
)

server <- function(input, output, session) {
  registerServer("register")
  emergencyServer("emergency")
  findDonorsServer("search")
  leaderboardServer("leaderboard")
  doctorsServer("doctors")
  bloodCampsServer("blood_camps")
  bloodBanksServer("blood_banks")
  ambulanceServer("ambulance")
  aboutUsServer("about_us")
  profileServer("profile")
  
}

shinyApp(ui, server)