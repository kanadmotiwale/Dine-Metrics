# loadDB.PractI.MotiwaleK.R
# Author: Kanad Motiwale
# Course: CS5200 Practicum I - Fall 2025
# Description: Loads data from CSV and SQLite into normalized MySQL database

if(!require(DBI)) install.packages("DBI", quiet = TRUE)
if(!require(RMySQL)) install.packages("RMySQL", quiet = TRUE)
if(!require(RSQLite)) install.packages("RSQLite", quiet = TRUE)

library(DBI)
library(RMySQL)
library(RSQLite)

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

clean_date <- function(date_str) {
  if(is.na(date_str) || date_str == "" || date_str == "0000-00-00" || date_str == "9999-99-99") {
    return(NA)
  }
  return(date_str)
}

clean_party_size <- function(size) {
  if(is.na(size) || size == 99) return(1)
  return(as.integer(size))
}

escape_sql <- function(text) {
  if(is.null(text)) return("NULL")
  if(length(text) == 0) return("NULL")
  if(is.na(text)) return("NULL")
  
  text <- as.character(text)
  text <- trimws(text)
  
  if(text == "" || text == "NA" || text == "N/A") return("NULL")
  
  text <- gsub("'", "''", text)
  
  return(paste0("'", text, "'"))
}

format_boolean <- function(val) {
  if(is.na(val)) return(FALSE)
  if(is.logical(val)) return(val)
  if(is.character(val)) {
    if(tolower(trimws(val)) %in% c("true", "yes", "1", "t")) return(TRUE)
  }
  return(FALSE)
}

safe_numeric <- function(val, default_val = 0) {
  if(is.na(val)) return(default_val)
  if(is.null(val)) return(default_val)
  if(is.character(val)) {
    if(val %in% c("", "NA", "N/A")) return(default_val)
  }
  num_val <- suppressWarnings(as.numeric(val))
  if(is.na(num_val)) return(default_val)
  return(num_val)
}

# ============================================================================
# LOAD CSV
# ============================================================================

cat("Loading CSV data...\n")
csv_file <- "restaurant-visits-179719.csv"
df.orig <- read.csv(csv_file, stringsAsFactors = FALSE, na.strings = c("", "NA", "N/A"))
cat("Loaded", nrow(df.orig), "rows from CSV\n\n")

# ============================================================================
# CONNECT TO DATABASES
# ============================================================================

cat("Connecting to SQLite database...\n")
sqlite_db <- dbConnect(RSQLite::SQLite(), "restaurants-db.sqlitedb")
restaurants_sqlite <- dbGetQuery(sqlite_db, "SELECT * FROM restaurants")
cat("Loaded", nrow(restaurants_sqlite), "restaurants from SQLite\n")

cat("Connecting to MySQL database...\n")
mysql_db <- dbConnect(
  RMySQL::MySQL(),
  host = "",
  port = ,
  dbname = "",
  user = "",
  password = "YOUR_PASSWORD"
)
cat("Connected to MySQL successfully!\n\n")

# ============================================================================
# DATA CLEANING
# ============================================================================

cat("Cleaning and transforming data...\n")

df.orig[df.orig == "NA"] <- NA
df.orig[df.orig == "N/A"] <- NA
df.orig[df.orig == ""] <- NA

df.orig$StartDateHired <- sapply(df.orig$StartDateHired, clean_date)
df.orig$EndDateHired <- sapply(df.orig$EndDateHired, clean_date)
df.orig$ServerBirthDate <- sapply(df.orig$ServerBirthDate, clean_date)
df.orig$VisitDate <- sapply(df.orig$VisitDate, clean_date)
df.orig$PartySize <- sapply(df.orig$PartySize, clean_party_size)
df.orig$WaitTime <- sapply(df.orig$WaitTime, function(x) max(0, safe_numeric(x, 0)))
df.orig$FoodBill <- sapply(df.orig$FoodBill, function(x) safe_numeric(x, 0))
df.orig$AlcoholBill <- sapply(df.orig$AlcoholBill, function(x) safe_numeric(x, 0))
df.orig$TipAmount <- sapply(df.orig$TipAmount, function(x) safe_numeric(x, 0))
df.orig$DiscountApplied <- sapply(df.orig$DiscountApplied, function(x) safe_numeric(x, 0))

cat("Data cleaning complete!\n\n")

# ============================================================================
# LOAD RESTAURANTS
# ============================================================================

cat("Loading RESTAURANTS table...\n")

rest_vals <- c()
for(i in 1:nrow(restaurants_sqlite)) {
  r <- restaurants_sqlite[i, ]
  has_svc <- format_boolean(r$hasService)
  
  val <- sprintf("(%d, %s, %s, %s, %s)",
                 r$rid, escape_sql(r$rname), escape_sql(r$city), 
                 escape_sql(r$state), ifelse(has_svc, "TRUE", "FALSE"))
  rest_vals <- c(rest_vals, val)
}

if(length(rest_vals) > 0) {
  sql_stmt <- paste0("INSERT IGNORE INTO restaurants (restaurantID, restaurantName, city, state, hasService) VALUES ",
                     paste(rest_vals, collapse = ", "))
  dbExecute(mysql_db, sql_stmt)
}

cat("RESTAURANTS table loaded:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM restaurants")[[1]], "rows\n\n")

# ============================================================================
# LOAD SERVERS
# ============================================================================

cat("Loading SERVERS table...\n")

servers <- unique(df.orig[!is.na(df.orig$ServerEmpID) & df.orig$ServerEmpID != "", 
                          c("ServerEmpID", "ServerName", "StartDateHired", "EndDateHired", 
                            "HourlyRate", "ServerBirthDate", "ServerTIN")])

serv_vals <- c()
for(i in 1:nrow(servers)) {
  s <- servers[i, ]
  if(is.na(s$ServerEmpID) || s$ServerEmpID == "") next
  
  val <- sprintf("(%s, %s, %s, %s, %.2f, %s, %s)",
                 s$ServerEmpID, escape_sql(s$ServerName),
                 ifelse(is.na(s$StartDateHired), "NULL", escape_sql(s$StartDateHired)),
                 ifelse(is.na(s$EndDateHired), "NULL", escape_sql(s$EndDateHired)),
                 safe_numeric(s$HourlyRate, 0),
                 ifelse(is.na(s$ServerBirthDate), "NULL", escape_sql(s$ServerBirthDate)),
                 ifelse(is.na(s$ServerTIN), "NULL", escape_sql(s$ServerTIN)))
  serv_vals <- c(serv_vals, val)
}

if(length(serv_vals) > 0) {
  sql_stmt <- paste0("INSERT IGNORE INTO servers (serverID, serverName, startDateHired, endDateHired, hourlyRate, birthDate, taxID) VALUES ",
                     paste(serv_vals, collapse = ", "))
  dbExecute(mysql_db, sql_stmt)
}

cat("SERVERS table loaded:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM servers")[[1]], "rows\n\n")

# ============================================================================
# LOAD CUSTOMERS
# ============================================================================

cat("Loading CUSTOMERS table...\n")

customers <- unique(df.orig[!is.na(df.orig$CustomerPhone) & df.orig$CustomerPhone != "", 
                            c("CustomerName", "CustomerPhone", "CustomerEmail", "LoyaltyMember")])

batch_size <- 500
customer_batches <- ceiling(nrow(customers) / batch_size)

for(b in 1:customer_batches) {
  start_i <- (b - 1) * batch_size + 1
  end_i <- min(b * batch_size, nrow(customers))
  
  cust_vals <- c()
  for(j in start_i:end_i) {
    cust_row <- customers[j, ]
    is_loy <- format_boolean(cust_row$LoyaltyMember)
    
    val <- sprintf("(%s, %s, %s, %s)",
                   escape_sql(cust_row$CustomerName), escape_sql(cust_row$CustomerPhone),
                   ifelse(is.na(cust_row$CustomerEmail), "NULL", escape_sql(cust_row$CustomerEmail)),
                   ifelse(is_loy, "TRUE", "FALSE"))
    cust_vals <- c(cust_vals, val)
  }
  
  if(length(cust_vals) > 0) {
    sql_stmt <- paste0("INSERT INTO customers (customerName, phone, email, isLoyaltyMember) VALUES ",
                       paste(cust_vals, collapse = ", "))
    tryCatch({
      dbExecute(mysql_db, sql_stmt)
    }, error = function(e) {})
  }
}

cat("CUSTOMERS table loaded:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM customers")[[1]], "rows\n\n")

# ============================================================================
# BUILD LOOKUPS
# ============================================================================

cat("Building customer lookup table...\n")
restaurant_map <- dbGetQuery(mysql_db, "SELECT restaurantID, restaurantName FROM restaurants")
customer_lookup <- dbGetQuery(mysql_db, "SELECT customerID, phone FROM customers")

rest_lookup <- setNames(restaurant_map$restaurantID, restaurant_map$restaurantName)
cust_lookup <- setNames(customer_lookup$customerID, customer_lookup$phone)

# ============================================================================
# LOAD VISITS - BATCH INSERTS
# ============================================================================

cat("Loading VISITS table...\n")
cat("This may take several minutes for large datasets...\n\n")

batch_size <- 1000
total_rows <- nrow(df.orig)
batches <- ceiling(total_rows / batch_size)

for(batch_num in 1:batches) {
  start_row <- (batch_num - 1) * batch_size + 1
  end_row <- min(batch_num * batch_size, total_rows)
  
  if(batch_num %% 10 == 0 || batch_num == 1) {
    cat(sprintf("Processing batch %d/%d (rows %d-%d)... %.1f%% complete\n", 
                batch_num, batches, start_row, end_row, (batch_num/batches)*100))
  }
  
  visit_vals <- c()
  
  for(row_idx in start_row:end_row) {
    v_row <- df.orig[row_idx, ]
    
    r_id <- rest_lookup[v_row$Restaurant]
    if(is.na(r_id) || length(r_id) == 0) next
    
    s_id <- if(is.na(v_row$ServerEmpID) || v_row$ServerEmpID == "") "NULL" else v_row$ServerEmpID
    
    c_id <- "NULL"
    if(!is.na(v_row$CustomerPhone) && v_row$CustomerPhone != "") {
      temp_cid <- cust_lookup[v_row$CustomerPhone]
      if(!is.na(temp_cid) && length(temp_cid) > 0) c_id <- temp_cid
    }
    
    has_alcohol <- format_boolean(v_row$orderedAlcohol)
    
    val_str <- sprintf(
      "(%d, %s, %s, %s, %s, %s, %d, %s, %d, %.2f, %.2f, %.2f, %.2f, %s, %s)",
      r_id, s_id, c_id,
      ifelse(is.na(v_row$VisitDate), "NULL", escape_sql(v_row$VisitDate)),
      ifelse(is.na(v_row$VisitTime), "NULL", escape_sql(v_row$VisitTime)),
      ifelse(is.na(v_row$MealType), "NULL", escape_sql(v_row$MealType)),
      v_row$PartySize,
      ifelse(is.na(v_row$Genders), "NULL", escape_sql(v_row$Genders)),
      v_row$WaitTime, v_row$FoodBill, v_row$AlcoholBill, v_row$TipAmount, v_row$DiscountApplied,
      ifelse(is.na(v_row$PaymentMethod), "NULL", escape_sql(v_row$PaymentMethod)),
      ifelse(has_alcohol, "TRUE", "FALSE")
    )
    
    visit_vals <- c(visit_vals, val_str)
  }
  
  if(length(visit_vals) > 0) {
    sql_statement <- paste0(
      "INSERT INTO visits (restaurantID, serverID, customerID, visitDate, visitTime, mealType, ",
      "partySize, genders, waitTime, foodBill, alcoholBill, tipAmount, discount, paymentMethod, orderedAlcohol) VALUES ",
      paste(visit_vals, collapse = ", ")
    )
    
    tryCatch({
      dbExecute(mysql_db, sql_statement)
    }, error = function(e) {
      cat("Error in batch", batch_num, "- attempting individual inserts\n")
      
      for(row_idx in start_row:end_row) {
        v_row <- df.orig[row_idx, ]
        
        r_id <- rest_lookup[v_row$Restaurant]
        if(is.na(r_id) || length(r_id) == 0) next
        
        s_id <- if(is.na(v_row$ServerEmpID) || v_row$ServerEmpID == "") "NULL" else v_row$ServerEmpID
        
        c_id <- "NULL"
        if(!is.na(v_row$CustomerPhone) && v_row$CustomerPhone != "") {
          temp_cid <- cust_lookup[v_row$CustomerPhone]
          if(!is.na(temp_cid) && length(temp_cid) > 0) c_id <- temp_cid
        }
        
        has_alcohol <- format_boolean(v_row$orderedAlcohol)
        
        single_sql <- sprintf(
          "INSERT INTO visits (restaurantID, serverID, customerID, visitDate, visitTime, mealType, partySize, genders, waitTime, foodBill, alcoholBill, tipAmount, discount, paymentMethod, orderedAlcohol) VALUES (%d, %s, %s, %s, %s, %s, %d, %s, %d, %.2f, %.2f, %.2f, %.2f, %s, %s)",
          r_id, s_id, c_id,
          ifelse(is.na(v_row$VisitDate), "NULL", escape_sql(v_row$VisitDate)),
          ifelse(is.na(v_row$VisitTime), "NULL", escape_sql(v_row$VisitTime)),
          ifelse(is.na(v_row$MealType), "NULL", escape_sql(v_row$MealType)),
          v_row$PartySize,
          ifelse(is.na(v_row$Genders), "NULL", escape_sql(v_row$Genders)),
          v_row$WaitTime, v_row$FoodBill, v_row$AlcoholBill, v_row$TipAmount, v_row$DiscountApplied,
          ifelse(is.na(v_row$PaymentMethod), "NULL", escape_sql(v_row$PaymentMethod)),
          ifelse(has_alcohol, "TRUE", "FALSE")
        )
        
        tryCatch({
          dbExecute(mysql_db, single_sql)
        }, error = function(e2) {})
      }
    })
  }
}

cat("\nVISITS table loaded:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM visits")[[1]], "rows\n\n")

# ============================================================================
# SUMMARY
# ============================================================================

cat("=== DATA LOADING SUMMARY ===\n")
cat("Restaurants:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM restaurants")[[1]], "\n")
cat("Servers:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM servers")[[1]], "\n")
cat("Customers:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM customers")[[1]], "\n")
cat("Visits:", dbGetQuery(mysql_db, "SELECT COUNT(*) FROM visits")[[1]], "\n")

expected_total <- nrow(df.orig)
actual_total <- dbGetQuery(mysql_db, "SELECT COUNT(*) FROM visits")[[1]]
success_pct <- (actual_total / expected_total) * 100

cat("\nExpected:", expected_total, "\n")
cat("Loaded:", actual_total, "\n")
cat("Success rate:", sprintf("%.2f%%", success_pct), "\n")

dbDisconnect(sqlite_db)
dbDisconnect(mysql_db)

cat("\nData loading complete! Disconnected from all databases.\n")