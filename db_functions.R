save_user <- function(conn, data) {
dbWriteTable(conn, "users", data, append = TRUE, row.names = FALSE)
}

get_donors <- function(conn, group = NULL, college = NULL) {
query <- "SELECT * FROM users WHERE role = 'Donor'"
if (!is.null(group) && group != "") {
query <- paste0(query, " AND blood_group = '", group, "'")
}
if (!is.null(college) && college != "") {
query <- paste0(query, " AND college LIKE '%", college, "%'")
}
dbGetQuery(conn, query)
}

get_top_colleges <- function(conn) {
dbGetQuery(conn, "
SELECT college, COUNT(*) AS total
FROM users
WHERE role = 'Donor'
GROUP BY college
ORDER BY total DESC
LIMIT 5
")
}