library(shiny)
library(DBI)
library(RSQLite)
library(dplyr)

source("database/db_functions.R")
source("modules/utils.R")

if (!exists("conn") || !DBI::dbIsValid(conn)) {
  conn <<- dbConnect(RSQLite::SQLite(), "data/blood_donors.sqlite")
  
  onStop(function() {
    if (DBI::dbIsValid(conn)) {
      dbDisconnect(conn)
    }
  })
}