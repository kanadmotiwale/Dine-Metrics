# deleteDB.PractI.MotiwaleK.R
# Author: Kanad Motiwale
# Course: CS5200 Practicum I - Fall 2025
# Description: Drops all tables from the MySQL database to reset/reinitialize

# Install required packages if not already installed
if(!require(DBI)) install.packages("DBI", quiet = TRUE)
if(!require(RMySQL)) install.packages("RMySQL", quiet = TRUE)

# Load libraries
library(DBI)
library(RMySQL)

# Database connection parameters(It stores database credentials)
db_host <- ""
db_port <- 
db_name <- ""
db_user <- ""
db_password <- "YOUR_PASSWORD"

# Connects to MySQL database by establishing a connection
cat("Connecting to MySQL database...\n")
mydb <- dbConnect(
  RMySQL::MySQL(),
  host = db_host,
  port = db_port,
  dbname = db_name,
  user = db_user,
  password = db_password
)
cat("Connected successfully!\n\n")

# Disable foreign key checks temporarily to allow dropping tables
cat("Disabling foreign key checks...\n")
dbExecute(mydb, "SET FOREIGN_KEY_CHECKS = 0")

# Drop tables one by one in reverse order of dependencies(correct order)
cat("Dropping VISITS table if exists...\n")
if(dbExistsTable(mydb, "visits")) {
  dbExecute(mydb, "DROP TABLE IF EXISTS visits")
  cat("  -> VISITS table dropped.\n")
} else {
  cat("  -> VISITS table does not exist.\n")
}

cat("Dropping CUSTOMERS table if exists...\n")
if(dbExistsTable(mydb, "customers")) {
  dbExecute(mydb, "DROP TABLE IF EXISTS customers")
  cat("  -> CUSTOMERS table dropped.\n")
} else {
  cat("  -> CUSTOMERS table does not exist.\n")
}

cat("Dropping SERVERS table if exists...\n")
if(dbExistsTable(mydb, "servers")) {
  dbExecute(mydb, "DROP TABLE IF EXISTS servers")
  cat("  -> SERVERS table dropped.\n")
} else {
  cat("  -> SERVERS table does not exist.\n")
}

cat("Dropping RESTAURANTS table if exists...\n")
if(dbExistsTable(mydb, "restaurants")) {
  dbExecute(mydb, "DROP TABLE IF EXISTS restaurants")
  cat("  -> RESTAURANTS table dropped.\n")
} else {
  cat("  -> RESTAURANTS table does not exist.\n")
}

# Re-enable foreign key checks and restores normal relational integrity rules
cat("\nRe-enabling foreign key checks...\n")
dbExecute(mydb, "SET FOREIGN_KEY_CHECKS = 1")

# Verifies that all the tables are dropped
cat("\nVerifying tables are dropped...\n")
remaining_tables <- dbListTables(mydb)
if(length(remaining_tables) == 0) {
  cat("SUCCESS: All tables have been dropped!\n")
} else {
  cat("Remaining tables in database:", paste(remaining_tables, collapse=", "), "\n")
}

# Disconnect from database by closing the connection
dbDisconnect(mydb)
cat("\nDatabase cleanup complete! Disconnected.\n")