# DineMetrics – Cloud-Based Restaurant Analytics Platform

---

## Project Overview

DineMetrics is an end-to-end data engineering and analytics project built to analyze restaurant visits, revenue, and sales transactions. Starting from a raw CSV data dump, the project involves designing a normalized relational database schema, loading data into a cloud-hosted MySQL database, and generating insightful analytical reports using R.

The project simulates a real-world data pipeline where a restaurant management group transitions from a third-party point-of-sale system to an internally built database and reporting solution.

---

## Architecture & Pipeline

```
CSV Data Dump  ──►  Data Cleaning (R)  ──►  Cloud MySQL (Aiven)  ──►  Analytics & Reports
SQLite DB      ──►  Schema Design      ──►  Normalized Tables    ──►  PDF Reports (R Notebook)
```

---

## Database Schema (3NF Normalized)

The schema decomposes the raw data into four normalized tables:

| Table | Description |
|-------|-------------|
| `restaurants` | Restaurant details (name, city, state, service type) |
| `servers` | Server/employee information (hire dates, pay rate, tax ID) |
| `customers` | Customer profiles (name, phone, email, loyalty status) |
| `visits` | Individual visit records linking all entities with billing details |

---

## Project Structure

```
Dine-Metrics/
│
├── createDB.PractI.MotiwaleK.R          # Creates normalized schema in cloud MySQL
├── deleteDB.PractI.MotiwaleK.R          # Drops all tables (resets the database)
├── loadDB-1.PractI.MotiwaleK.R          # Loads CSV & SQLite data into MySQL
├── testDBLoading.PractI.MotiwaleK.R     # Validates data integrity after loading
├── configBusinessLogic.PractI.MotiwaleK.R  # Creates MySQL stored procedures
│
├── designDBSchema.PractI.MotiwaleK.Rmd  # Schema design, normalization & ERD
├── designDBSchema.PractI.MotiwaleK.pdf  # Knitted PDF of schema design
│
├── RevenueReport.PractI.MotiwaleK.Rmd   # Analytics & revenue reporting notebook
├── RevenueReport.PractI.MotiwaleK.pdf   # Knitted PDF report
│
├── .gitignore                           # Excludes sensitive and large files
└── README.md                            # Project documentation
```

---

## How to Run

### Prerequisites
- R (version 4.0+) and RStudio
- Access to a cloud MySQL database (Aiven or equivalent)
- The following R packages (auto-installed by scripts):
  - `DBI`, `RMySQL`, `RSQLite`, `kableExtra`, `dplyr`

### Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/kanadmotiwale/Dine-Metrics.git
   ```

2. Add your database credentials to each R script where indicated:
   ```r
   db_host     <- "YOUR_HOST_HERE"
   db_port     <- YOUR_PORT_HERE
   db_name     <- "YOUR_DB_NAME_HERE"
   db_user     <- "YOUR_USER_HERE"
   db_password <- "YOUR_PASSWORD_HERE"
   ```

3. Place the data files in the project root (not included in repo):
   - `restaurant-visits-179719.csv`
   - `restaurant-visits-200.csv`
   - `restaurants-db.sqlitedb`

### Execution Order
Run the scripts in the following order:

```
1. createDB.PractI.MotiwaleK.R         # Set up database schema
2. loadDB-1.PractI.MotiwaleK.R         # Load all data
3. testDBLoading.PractI.MotiwaleK.R    # Verify data integrity
4. configBusinessLogic.PractI.MotiwaleK.R  # Add stored procedures
5. RevenueReport.PractI.MotiwaleK.Rmd  # Knit analytics report to PDF
```

To reset the database, run:
```
deleteDB.PractI.MotiwaleK.R
```

---

## Analytics & Reports

The `RevenueReport` notebook generates a PDF with three sections:

- **Analysis by Restaurant** – Total visits, unique customers, loyalty members, and total spend per restaurant
- **Sales & Visit Analytics** – Revenue, average spend per party, and average party size for the prior 2 years
- **Trend by Year for Florida** – Line chart of annual revenue across all Florida restaurants with trend line

---

## Stored Procedures

Two stored procedures are implemented in MySQL:

| Procedure | Description |
|-----------|-------------|
| `storeVisit` | Inserts a new visit assuming restaurant, server, and customer already exist |
| `storeNewVisit` | Inserts a new visit and creates any missing restaurant, server, or customer records |

---

## Security Note

Database credentials are **not** stored in this repository. All connection parameters must be provided locally before running the scripts. The `.gitignore` excludes sensitive files including `.RData`, `.Rhistory`, and RStudio project cache files.

---

## Technologies Used

- **R** – Data cleaning, transformation, and reporting
- **MySQL (Aiven Cloud)** – Cloud-hosted relational database
- **SQLite** – Source database for restaurant reference data
- **RMarkdown** – Literate programming and PDF report generation
- **SQL** – Schema design, querying, and stored procedures

---

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
