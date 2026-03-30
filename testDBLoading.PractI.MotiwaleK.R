# testDBLoading.PractI.MotiwaleK.R
# Author: Kanad Motiwale
# Course: CS5200 Practicum I - Fall 2025
# Description: Tests and verifies that data was loaded correctly into MySQL

# Install required packages if not already installed
if(!require(DBI)) install.packages("DBI", quiet = TRUE)
if(!require(RMySQL)) install.packages("RMySQL", quiet = TRUE)

# Load libraries
library(DBI)
library(RMySQL)

# STEP 1: LOAD ORIGINAL CSV DATA

cat("Loading original CSV data for comparison...\n")
# csv_file <- "restaurant-visits-200.csv"
csv_file <- "restaurant-visits-179719.csv"  # Full data

df.orig <- read.csv(csv_file, stringsAsFactors = FALSE, na.strings = c("", "NA"))
cat("Loaded", nrow(df.orig), "rows from CSV\n\n")

# STEP 2: CONNECT TO MYSQL DATABASE using RMySQl

cat("Connecting to MySQL database...\n")
mydb <- dbConnect(
  RMySQL::MySQL(),
  host = "",
  port = ,
  dbname = "",
  user = "",
  password = "YOUR_PASSWORD"
)
cat("Connected successfully!\n\n")

# TEST 1: COUNT UNIQUE RESTAURANTS

cat("========================================\n")
cat("TEST 1: Count Unique Restaurants\n")
cat("========================================\n")

csv_restaurants <- length(unique(df.orig$Restaurant))
db_restaurants <- dbGetQuery(mydb, "SELECT COUNT(*) as count FROM restaurants")$count

cat("CSV unique restaurants:", csv_restaurants, "\n")
cat("Database restaurants:", db_restaurants, "\n")

if(csv_restaurants == db_restaurants) {
  cat("✓ PASS: Restaurant counts match!\n\n")
} else {
  cat("✗ FAIL: Restaurant counts DO NOT match!\n\n")
}

# TEST 2: COUNT UNIQUE SERVERS

cat("========================================\n")
cat("TEST 2: Count Unique Servers\n")
cat("========================================\n")

csv_servers <- length(unique(df.orig$ServerEmpID[df.orig$ServerEmpID != "" & 
                                                   !is.na(df.orig$ServerEmpID) &
                                                   df.orig$ServerName != "N/A"]))

db_servers <- dbGetQuery(mydb, "SELECT COUNT(*) as count FROM servers")$count

cat("CSV unique servers:", csv_servers, "\n")
cat("Database servers:", db_servers, "\n")

if(csv_servers == db_servers) {
  cat("✓ PASS: Server counts match!\n\n")
} else {
  cat("✗ FAIL: Server counts DO NOT match!\n")
  cat("  Note: This might be expected if some servers had invalid IDs\n\n")
}

# TEST 3: COUNT UNIQUE CUSTOMERS

cat("========================================\n")
cat("TEST 3: Count Unique Customers\n")
cat("========================================\n")

csv_customers <- length(unique(df.orig$CustomerPhone[!is.na(df.orig$CustomerPhone) & 
                                                       df.orig$CustomerPhone != ""]))

db_customers <- dbGetQuery(mydb, "SELECT COUNT(*) as count FROM customers")$count

cat("CSV unique customers (with phone):", csv_customers, "\n")
cat("Database customers:", db_customers, "\n")

if(csv_customers == db_customers) {
  cat("✓ PASS: Customer counts match!\n\n")
} else {
  cat("✗ FAIL: Customer counts DO NOT match!\n\n")
}

# TEST 4: COUNT TOTAL VISITS

cat("========================================\n")
cat("TEST 4: Count Total Visits\n")
cat("========================================\n")

csv_visits <- nrow(df.orig)
db_visits <- dbGetQuery(mydb, "SELECT COUNT(*) as count FROM visits")$count

cat("CSV total visits:", csv_visits, "\n")
cat("Database total visits:", db_visits, "\n")

if(csv_visits == db_visits) {
  cat("✓ PASS: Visit counts match!\n\n")
} else {
  cat("✗ FAIL: Visit counts DO NOT match!\n")
  cat("  Difference:", abs(csv_visits - db_visits), "rows\n\n")
}

# TEST 5: SUM FOOD BILLS

cat("========================================\n")
cat("TEST 5: Sum of Food Bills\n")
cat("========================================\n")

csv_food_total <- sum(df.orig$FoodBill, na.rm = TRUE)
db_food_total <- dbGetQuery(mydb, "SELECT SUM(foodBill) as total FROM visits")$total

cat("CSV total food bills: $", sprintf("%.2f", csv_food_total), "\n", sep="")
cat("Database total food bills: $", sprintf("%.2f", db_food_total), "\n", sep="")

difference <- abs(csv_food_total - db_food_total)
if(difference < 0.01) {
  cat("✓ PASS: Food bill totals match!\n\n")
} else {
  cat("✗ FAIL: Food bill totals DO NOT match!\n")
  cat("  Difference: $", sprintf("%.2f", difference), "\n\n", sep="")
}

# TEST 6: SUM ALCOHOL BILLS

cat("========================================\n")
cat("TEST 6: Sum of Alcohol Bills\n")
cat("========================================\n")

csv_alcohol_total <- sum(df.orig$AlcoholBill, na.rm = TRUE)
db_alcohol_total <- dbGetQuery(mydb, "SELECT SUM(alcoholBill) as total FROM visits")$total

cat("CSV total alcohol bills: $", sprintf("%.2f", csv_alcohol_total), "\n", sep="")
cat("Database total alcohol bills: $", sprintf("%.2f", db_alcohol_total), "\n", sep="")

difference <- abs(csv_alcohol_total - db_alcohol_total)
if(difference < 0.01) {
  cat("✓ PASS: Alcohol bill totals match!\n\n")
} else {
  cat("✗ FAIL: Alcohol bill totals DO NOT match!\n")
  cat("  Difference: $", sprintf("%.2f", difference), "\n\n", sep="")
}

# TEST 7: SUM TIP AMOUNTS

cat("========================================\n")
cat("TEST 7: Sum of Tips\n")
cat("========================================\n")

csv_tip_total <- sum(df.orig$TipAmount, na.rm = TRUE)
db_tip_total <- dbGetQuery(mydb, "SELECT SUM(tipAmount) as total FROM visits")$total

cat("CSV total tips: $", sprintf("%.2f", csv_tip_total), "\n", sep="")
cat("Database total tips: $", sprintf("%.2f", db_tip_total), "\n", sep="")

difference <- abs(csv_tip_total - db_tip_total)
if(difference < 0.01) {
  cat("✓ PASS: Tip totals match!\n\n")
} else {
  cat("✗ FAIL: Tip totals DO NOT match!\n")
  cat("  Difference: $", sprintf("%.2f", difference), "\n\n", sep="")
}

# ADDITIONAL VALIDATION

cat("========================================\n")
cat("ADDITIONAL VALIDATION\n")
cat("========================================\n")

null_servers <- dbGetQuery(mydb, "SELECT COUNT(*) as count FROM visits WHERE serverID IS NULL")$count
null_customers <- dbGetQuery(mydb, "SELECT COUNT(*) as count FROM visits WHERE customerID IS NULL")$count

cat("Visits with no server (take-out):", null_servers, "\n")
cat("Visits with no customer (anonymous):", null_customers, "\n\n")

cat("Sample restaurants:\n")
print(dbGetQuery(mydb, "SELECT * FROM restaurants LIMIT 3"))

cat("\nSample servers:\n")
print(dbGetQuery(mydb, "SELECT serverID, serverName, hourlyRate FROM servers LIMIT 3"))

cat("\nSample customers:\n")
print(dbGetQuery(mydb, "SELECT customerID, customerName, phone, isLoyaltyMember FROM customers LIMIT 3"))

cat("\nSample visits:\n")
print(dbGetQuery(mydb, "SELECT visitID, restaurantID, visitDate, foodBill, alcoholBill FROM visits LIMIT 3"))

# SUMMARY

cat("\n========================================\n")
cat("TEST SUMMARY\n")
cat("========================================\n")

dbDisconnect(mydb)
cat("\nTesting complete! Disconnected from database.\n")