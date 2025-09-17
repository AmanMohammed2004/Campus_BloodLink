leaderboardUI <- function(id) {
  ns <- NS(id)
  fluidPage(
    h3("Top Blood Donors"),
    DT::DTOutput(ns("leaderboard_table"))
  )
}

leaderboardServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    output$leaderboard_table <- DT::renderDT({
      
      # If donations table doesn't exist
      if (!"donations" %in% DBI::dbListTables(conn)) {
        return(DT::datatable(data.frame(Message = "No donations recorded yet.")))
      }
      
      # Fetch top donors
      donors <- DBI::dbGetQuery(conn, "
        SELECT donor_name AS 'Donor Name',
               blood_group AS 'Blood Group',
               COUNT(*) AS 'Total Donations'
        FROM donations
        GROUP BY donor_name, blood_group
        ORDER BY COUNT(*) DESC
        LIMIT 5
      ")
      
      DT::datatable(
        donors,
        options = list(pageLength = 5, searching = FALSE),
        rownames = FALSE
      )
    })
  })
}
