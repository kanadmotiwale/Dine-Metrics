# configBusinessLogic.PractI.MotiwaleK.R
# Author: Kanad Motiwale
# Course: CS5200 Practicum I - Fall 2025
# Description: Creates stored procedures for business logic in MySQL

# Install required packages if not already installed
if(!require(DBI)) install.packages("DBI", quiet = TRUE)
if(!require(RMySQL)) install.packages("RMySQL", quiet = TRUE)

# Load libraries
library(DBI)
library(RMySQL)

# CONNECT TO DATABASE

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

# STORED PROCEDURE 1: storeVisit (it inserts a visit when all foreign keys already exist)

cat("Creating stored procedure: storeVisit\n")

dbExecute(mydb, "DROP PROCEDURE IF EXISTS storeVisit")

sp_storeVisit <- "
CREATE PROCEDURE storeVisit(
  IN p_restaurantID INT,
  IN p_serverID INT,
  IN p_customerID INT,
  IN p_visitDate DATE,
  IN p_visitTime TIME,
  IN p_mealType VARCHAR(20),
  IN p_partySize INT,
  IN p_genders VARCHAR(50),
  IN p_waitTime INT,
  IN p_foodBill DECIMAL(10,2),
  IN p_alcoholBill DECIMAL(10,2),
  IN p_tipAmount DECIMAL(10,2),
  IN p_discount DECIMAL(10,2),
  IN p_paymentMethod VARCHAR(20),
  IN p_orderedAlcohol BOOLEAN,
  OUT out_visitID INT
)
BEGIN
  -- Insert the new visit
  INSERT INTO visits (
    restaurantID, serverID, customerID, visitDate, visitTime, 
    mealType, partySize, genders, waitTime, foodBill, 
    alcoholBill, tipAmount, discount, paymentMethod, orderedAlcohol
  ) VALUES (
    p_restaurantID, p_serverID, p_customerID, p_visitDate, p_visitTime,
    p_mealType, p_partySize, p_genders, p_waitTime, p_foodBill,
    p_alcoholBill, p_tipAmount, p_discount, p_paymentMethod, p_orderedAlcohol
  );
  
  -- Return the new visit ID using OUT parameter
  SET out_visitID = LAST_INSERT_ID();
END
"

dbExecute(mydb, sp_storeVisit)
cat("✓ Stored procedure 'storeVisit' created successfully!\n\n")

# STORED PROCEDURE 2: storeNewVisit
#(smart insert that creates missing restaurant/server/customer first, then inserts visit)

cat("Creating stored procedure: storeNewVisit\n")

dbExecute(mydb, "DROP PROCEDURE IF EXISTS storeNewVisit")

sp_storeNewVisit <- "
CREATE PROCEDURE storeNewVisit(
  IN p_restaurantName VARCHAR(100),
  IN p_city VARCHAR(50),
  IN p_state VARCHAR(2),
  IN p_hasService BOOLEAN,
  
  IN p_serverID INT,
  IN p_serverName VARCHAR(100),
  IN p_startDateHired DATE,
  IN p_endDateHired DATE,
  IN p_hourlyRate DECIMAL(5,2),
  IN p_birthDate DATE,
  IN p_taxID VARCHAR(11),
  
  IN p_customerName VARCHAR(100),
  IN p_phone VARCHAR(20),
  IN p_email VARCHAR(100),
  IN p_isLoyaltyMember BOOLEAN,
  
  IN p_visitDate DATE,
  IN p_visitTime TIME,
  IN p_mealType VARCHAR(20),
  IN p_partySize INT,
  IN p_genders VARCHAR(50),
  IN p_waitTime INT,
  IN p_foodBill DECIMAL(10,2),
  IN p_alcoholBill DECIMAL(10,2),
  IN p_tipAmount DECIMAL(10,2),
  IN p_discount DECIMAL(10,2),
  IN p_paymentMethod VARCHAR(20),
  IN p_orderedAlcohol BOOLEAN,
  OUT out_visitID INT,
  OUT out_restaurantID INT,
  OUT out_serverID INT,
  OUT out_customerID INT
)
BEGIN
  DECLARE v_restaurantID INT;
  DECLARE v_serverID INT;
  DECLARE v_customerID INT;
  
  -- Handle Restaurant: Get existing or create new
  SELECT restaurantID INTO v_restaurantID 
  FROM restaurants 
  WHERE restaurantName = p_restaurantName 
  LIMIT 1;
  
  IF v_restaurantID IS NULL THEN
    INSERT INTO restaurants (restaurantName, city, state, hasService)
    VALUES (p_restaurantName, p_city, p_state, p_hasService);
    SET v_restaurantID = LAST_INSERT_ID();
  END IF;
  
  -- Handle Server: Get existing or create new
  SET v_serverID = p_serverID;
  
  IF p_serverID IS NOT NULL AND p_serverName IS NOT NULL THEN
    IF NOT EXISTS (SELECT 1 FROM servers WHERE serverID = p_serverID) THEN
      INSERT INTO servers (serverID, serverName, startDateHired, endDateHired, 
                          hourlyRate, birthDate, taxID)
      VALUES (p_serverID, p_serverName, p_startDateHired, p_endDateHired,
              p_hourlyRate, p_birthDate, p_taxID);
    END IF;
  END IF;
  
  -- Handle Customer: Get existing or create new
  IF p_phone IS NOT NULL AND p_phone != '' THEN
    SELECT customerID INTO v_customerID
    FROM customers
    WHERE phone = p_phone
    LIMIT 1;
    
    IF v_customerID IS NULL THEN
      INSERT INTO customers (customerName, phone, email, isLoyaltyMember)
      VALUES (p_customerName, p_phone, p_email, p_isLoyaltyMember);
      SET v_customerID = LAST_INSERT_ID();
    END IF;
  ELSE
    SET v_customerID = NULL;
  END IF;
  
  -- Insert the new visit
  INSERT INTO visits (
    restaurantID, serverID, customerID, visitDate, visitTime,
    mealType, partySize, genders, waitTime, foodBill,
    alcoholBill, tipAmount, discount, paymentMethod, orderedAlcohol
  ) VALUES (
    v_restaurantID, v_serverID, v_customerID, p_visitDate, p_visitTime,
    p_mealType, p_partySize, p_genders, p_waitTime, p_foodBill,
    p_alcoholBill, p_tipAmount, p_discount, p_paymentMethod, p_orderedAlcohol
  );
  
  -- Return values using OUT parameters instead of SELECT
  SET out_visitID = LAST_INSERT_ID();
  SET out_restaurantID = v_restaurantID;
  SET out_serverID = v_serverID;
  SET out_customerID = v_customerID;
END
"

dbExecute(mydb, sp_storeNewVisit)
cat("✓ Stored procedure 'storeNewVisit' created successfully!\n\n")

# TEST STORED PROCEDURE 1: storeVisit

cat("========================================\n")
cat("TESTING: storeVisit Procedure\n")
cat("========================================\n")

test_restaurant <- dbGetQuery(mydb, "SELECT restaurantID FROM restaurants LIMIT 1")
test_server <- dbGetQuery(mydb, "SELECT serverID FROM servers LIMIT 1")
test_customer <- dbGetQuery(mydb, "SELECT customerID FROM customers LIMIT 1")

cat("Using existing IDs for test:\n")
cat("  Restaurant ID:", test_restaurant$restaurantID, "\n")
cat("  Server ID:", test_server$serverID, "\n")
cat("  Customer ID:", test_customer$customerID, "\n\n")

cat("Calling storeVisit procedure...\n")
test_call <- sprintf("
  CALL storeVisit(
    %d, %d, %d, '2024-12-01', '18:30:00',
    'Dinner', 4, 'mfmf', 10, 85.50,
    45.00, 15.00, 0.00, 'Credit Card', TRUE, @new_visit_id
  )",
                     test_restaurant$restaurantID,
                     test_server$serverID,
                     test_customer$customerID
)

dbExecute(mydb, test_call)
result1 <- dbGetQuery(mydb, "SELECT @new_visit_id as newVisitID")
cat("✓ New visit created with ID:", result1$newVisitID, "\n\n")

verify1 <- dbGetQuery(mydb, sprintf("SELECT * FROM visits WHERE visitID = %d", result1$newVisitID))
cat("Verification of created visit:\n")
print(verify1[, c("visitID", "restaurantID", "visitDate", "foodBill", "alcoholBill")])
cat("\n")

# TEST STORED PROCEDURE 2: storeNewVisit

cat("========================================\n")
cat("TESTING: storeNewVisit Procedure\n")
cat("========================================\n")

cat("Creating a visit with a new restaurant, server, and customer...\n\n")

test_call2 <- "
  CALL storeNewVisit(
    'Test New Restaurant', 'Boston', 'MA', TRUE,
    99999, 'Test Server', '2024-01-01', NULL, 15.00, '1990-01-01', '123-45-6789',
    'Test Customer', '555-TEST-001', 'test@example.com', TRUE,
    '2024-12-01', '19:00:00', 'Dinner', 2, 'fm', 5,
    65.00, 30.00, 12.00, 0.10, 'Mobile Payment', TRUE,
    @new_visit_id, @new_rest_id, @new_server_id, @new_cust_id
  )
"

dbExecute(mydb, test_call2)
result2 <- dbGetQuery(mydb, "SELECT @new_visit_id as visitID, @new_rest_id as restaurantID, 
                                      @new_server_id as serverID, @new_cust_id as customerID")

cat("✓ New visit created!\n")
cat("  Visit ID:", result2$visitID, "\n")
cat("  Restaurant ID:", result2$restaurantID, "\n")
cat("  Server ID:", result2$serverID, "\n")
cat("  Customer ID:", result2$customerID, "\n\n")

cat("Verifying new restaurant:\n")
new_rest <- dbGetQuery(mydb, sprintf("SELECT * FROM restaurants WHERE restaurantID = %d", result2$restaurantID))
print(new_rest[, c("restaurantID", "restaurantName", "city", "state")])
cat("\n")

cat("Verifying new server:\n")
new_server <- dbGetQuery(mydb, sprintf("SELECT * FROM servers WHERE serverID = %d", result2$serverID))
print(new_server[, c("serverID", "serverName", "hourlyRate")])
cat("\n")

cat("Verifying new customer:\n")
new_customer <- dbGetQuery(mydb, sprintf("SELECT * FROM customers WHERE customerID = %d", result2$customerID))
print(new_customer[, c("customerID", "customerName", "phone", "isLoyaltyMember")])
cat("\n")

# TEST: Reusing Existing Customer

cat("========================================\n")
cat("TEST: Reusing Existing Customer\n")
cat("========================================\n")

cat("Creating another visit with the same customer phone...\n")

test_call3 <- "
  CALL storeNewVisit(
    'Test New Restaurant', 'Boston', 'MA', TRUE,
    NULL, NULL, NULL, NULL, NULL, NULL, NULL,
    'Another Name', '555-TEST-001', 'different@example.com', FALSE,
    '2024-12-02', '12:00:00', 'Lunch', 1, 'f', 0,
    25.00, 0.00, 5.00, 0.00, 'Cash', FALSE,
    @new_visit_id2, @new_rest_id2, @new_server_id2, @new_cust_id2
  )
"

dbExecute(mydb, test_call3)
result3 <- dbGetQuery(mydb, "SELECT @new_visit_id2 as visitID, @new_cust_id2 as customerID")

cat("✓ New visit created!\n")
cat("  Visit ID:", result3$visitID, "\n")
cat("  Customer ID:", result3$customerID, "\n")

if(result3$customerID == result2$customerID) {
  cat("  ✓ Correctly reused existing customer!\n\n")
} else {
  cat("  ✗ Created a new customer instead of reusing!\n\n")
}

# SUMMARY

cat("========================================\n")
cat("SUMMARY\n")
cat("========================================\n")
cat("✓ Both stored procedures created successfully\n")
cat("✓ storeVisit tested with existing entities\n")
cat("✓ storeNewVisit tested with new entities\n")
cat("✓ storeNewVisit tested with existing customer reuse\n")
cat("✓ No 'Commands out of sync' errors!\n\n")

cat("Stored procedures are ready for use!\n")

cat("\nAll stored procedures in database:\n")
procedures <- dbGetQuery(mydb, "SHOW PROCEDURE STATUS WHERE Db = 'defaultdb'")
print(procedures[, c("Name", "Type")])

dbDisconnect(mydb)
cat("\nDisconnected from database. Configuration complete!\n")