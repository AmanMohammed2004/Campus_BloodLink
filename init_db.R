# init_db.R

library(DBI)
library(RSQLite)

# Connect to your SQLite database (it will be created if it doesn't exist)
conn <- dbConnect(SQLite(), "data/blood_donors.sqlite")

# --- DROP old doctors table if it exists (only needed ONCE for fixing the id issue) ---
dbExecute(conn, "DROP TABLE IF EXISTS doctors")

# --- Create users table ---
dbExecute(conn, "
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    role TEXT,
    blood_group TEXT,
    college TEXT,
    phone TEXT,
    created_at TEXT
  );
")
dbExecute(conn, "
  CREATE TABLE IF NOT EXISTS donors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    role TEXT,
    blood_group TEXT,
    college TEXT,
    phone TEXT,
    created_at TEXT
  )
")

# --- Create doctors table (with id AUTOINCREMENT) ---
dbExecute(conn, "
  CREATE TABLE IF NOT EXISTS doctors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    password TEXT,
    specialization TEXT,
    college TEXT,
    contact TEXT,
    email TEXT,
    registered_at TEXT
  );
")

# --- Create blood camps table ---
dbExecute(conn, "
  CREATE TABLE IF NOT EXISTS blood_camps (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    camp_name TEXT,
    location TEXT,
    date TEXT,
    organizer TEXT,
    contact TEXT,
    created_at TEXT
  );
")
dbExecute(conn, "
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  email TEXT UNIQUE,
  mobile TEXT UNIQUE,
  blood_group TEXT,
  password TEXT,
  registered_at TEXT
)
")

# Disconnect from the database
dbDisconnect(conn)