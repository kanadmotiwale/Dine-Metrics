# createDB.PractI.MotiwaleK.R
# Author: Kanad Motiwale
# Course: CS5200 Practicum I - Fall 2025
# Description: Creates normalized database schema in cloud MySQL database

# Install required packages if not already installed
if(!require(DBI)) install.packages("DBI", quiet = TRUE)
if(!require(RMySQL)) install.packages("RMySQL", quiet = TRUE)

# Load libraries
library(DBI)
library(RMySQL)

# Database connection parameters as it stores database credentials
db_host <- ""
db_port <- 
db_name <- ""
db_user <- ""
db_password <- "YOUR_PASSWORD"

# Connect to MySQL database by establishing a connection between the Rscript and the cloud database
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

# Create RESTAURANTS table
cat("Creating RESTAURANTS table...\n")
dbExecute(mydb, "
  CREATE TABLE IF NOT EXISTS restaurants (
    restaurantID INT AUTO_INCREMENT PRIMARY KEY,
    restaurantName VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(2) NOT NULL,
    hasService BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE KEY unique_restaurant (restaurantName)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
")

# Create SERVERS table
cat("Creating SERVERS table...\n")
dbExecute(mydb, "
  CREATE TABLE IF NOT EXISTS servers (
    serverID INT PRIMARY KEY,
    serverName VARCHAR(100) NOT NULL,
    startDateHired DATE NOT NULL,
    endDateHired DATE NULL,
    hourlyRate DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    birthDate DATE NULL,
    taxID VARCHAR(11) NULL,
    INDEX idx_server_name (serverName)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
")

# Create CUSTOMERS table
cat("Creating CUSTOMERS table...\n")
dbExecute(mydb, "
  CREATE TABLE IF NOT EXISTS customers (
    customerID INT AUTO_INCREMENT PRIMARY KEY,
    customerName VARCHAR(100) NULL,
    phone VARCHAR(20) NULL,
    email VARCHAR(100) NULL,
    isLoyaltyMember BOOLEAN NOT NULL DEFAULT FALSE,
    INDEX idx_phone (phone),
    INDEX idx_email (email)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
")

# Create VISITS table
cat("Creating VISITS table...\n")
dbExecute(mydb, "
  CREATE TABLE IF NOT EXISTS visits (
    visitID INT AUTO_INCREMENT PRIMARY KEY,
    restaurantID INT NOT NULL,
    serverID INT NULL,
    customerID INT NULL,
    visitDate DATE NOT NULL,
    visitTime TIME NULL,
    mealType VARCHAR(20) NULL,
    partySize INT NOT NULL DEFAULT 1,
    genders VARCHAR(50) NULL,
    waitTime INT NOT NULL DEFAULT 0,
    foodBill DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    alcoholBill DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    tipAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    paymentMethod VARCHAR(20) NULL,
    orderedAlcohol BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (restaurantID) REFERENCES restaurants(restaurantID) 
      ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (serverID) REFERENCES servers(serverID) 
      ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (customerID) REFERENCES customers(customerID) 
      ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_visit_date (visitDate),
    INDEX idx_restaurant (restaurantID),
    INDEX idx_server (serverID),
    INDEX idx_customer (customerID)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
")

# Prints the success message that all the tables were created successfully
cat("\nAll tables created successfully!\n")

# Verify tables were created
cat("\nVerifying tables...\n")
tables <- dbListTables(mydb)
cat("Tables in database:", paste(tables, collapse=", "), "\n")

# Show table structures
cat("\n=== RESTAURANTS Table Structure ===\n")
print(dbGetQuery(mydb, "DESCRIBE restaurants"))

cat("\n=== SERVERS Table Structure ===\n")
print(dbGetQuery(mydb, "DESCRIBE servers"))

cat("\n=== CUSTOMERS Table Structure ===\n")
print(dbGetQuery(mydb, "DESCRIBE customers"))

cat("\n=== VISITS Table Structure ===\n")
print(dbGetQuery(mydb, "DESCRIBE visits"))

# Disconnect from database
dbDisconnect(mydb)
cat("\nDatabase schema creation complete! Disconnected.\n")