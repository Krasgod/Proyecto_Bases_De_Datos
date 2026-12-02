
# Alumno: Amaury Berumen Navarrete
# C.U: 000224721
# Olist Brazilian E-Commerce Database Project

## 1. Project Overview

This project focuses on the design, normalization, implementation, and analysis of a relational database using the **Brazilian E-Commerce Public Dataset by Olist**.

The project uses PostgreSQL as its database management system and Python with FastAPI to develop a REST API that allows users to interact with the normalized database.

The main goal is to transform the original dataset into a structured relational database, preserve data integrity, and perform advanced SQL analysis to identify patterns in commercial performance, customer behavior, and logistics.

## 2. Project Objectives

- Explore and profile a real-world relational dataset.
- Identify missing values, duplicate records, inconsistencies, and data quality issues.
- Implement staging tables with appropriate data types.
- Design and implement a normalized relational schema following normalization principles through Fourth Normal Form (4NF).
- Define primary keys, foreign keys, and integrity constraints.
- Develop advanced SQL queries using joins, aggregations, subqueries, and window functions.
- Build a REST API with CRUD operations using FastAPI.
- Document the database design, implementation, analysis, and API usage.

## 3. Dataset Source

**Dataset:** Brazilian E-Commerce Public Dataset by Olist

**Source:** Kaggle

**Original link:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

**Author/Publisher:** Olist

The dataset contains nine related CSV files covering customers, orders, products, sellers, payments, reviews, geolocation, order items, and product category translations.

The original dataset contains approximately **1.65 million records** across its nine tables.

## 4. Technologies Used

- **PostgreSQL:** Relational database management system.
- **DBeaver:** Database administration and SQL development.
- **Python:** Data processing and API development.
- **Pandas:** Data handling and CSV processing.
- **Psycopg:** PostgreSQL connectivity from Python.
- **FastAPI:** REST API framework.
- **Pydantic:** Request data validation.
- **Uvicorn:** ASGI server.
- **Git and GitHub:** Version control and project repository.

## 5. Repository Structure

```text
Proyecto_Bases_De_Datos/
│
├── README.md
├── .gitignore
├── requirements.txt
├── import_reviews.py
│
├── data/
│   └── original/
│       ├── README.md
│       └── olist_*.csv
│
├── sql/
│   ├── README.md
│   ├── 01_data_profiling.sql
│   ├── 02_staging.sql
│   ├── 03_normalization.sql
│   └── 04_advanced_queries.sql
│
├── documentation/
│   └── README.md
│
└── api/
    ├── README.md
    ├── main.py
    └── database.py
```

**Note:** The original CSV files and local environment variables are excluded from the public repository.

## 6. Database Architecture

The database is organized into three schemas:

| Schema | Purpose |
|---|---|
| `raw` | Stores the original imported dataset without modifying its contents. |
| `staging` | Contains typed and validated tables prepared for normalization. |
| `olist` | Contains the final normalized relational database. |

The normalized schema contains 11 tables:

- `customer_profiles`
- `customers`
- `orders`
- `products`
- `sellers`
- `order_items`
- `order_payments`
- `order_reviews`
- `categories`
- `category_translations`
- `geolocation`

Primary keys, foreign keys, uniqueness constraints, and other integrity rules were implemented according to the database design.

## 7. Data Processing and Normalization

The project follows these stages:

1. **Data profiling:** Analysis of record counts, missing values, duplicate records, data types, distributions, and inconsistencies.
2. **Staging:** Creation of typed tables and validation of the original data.
3. **Normalization:** Design and implementation of the relational schema using normalization principles from 1NF through 4NF.
4. **Data migration:** Population of the normalized tables while preserving referential integrity.
5. **Validation:** Verification of record counts, primary keys, foreign keys, and orphan records.

The original data is preserved in the `raw` schema, allowing comparisons with the transformed tables.

## 8. Advanced SQL Analysis

The project includes ten analytical SQL queries covering:

- Revenue by product category.
- Order status distribution.
- Top sellers by revenue.
- Seller rankings and revenue participation using window functions.
- Average order payment and transaction values.
- Payment method analysis.
- Monthly sales and order trends.
- Sales distribution by seller state.
- Best-selling products.
- Delivery performance by customer state.

These queries use joins, aggregations, subqueries, common table expressions, and window functions.

The complete SQL scripts are available in the `sql/` directory.

## 9. REST API

A REST API was developed using FastAPI to interact with the normalized PostgreSQL database.

The API supports the following endpoints:

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | General API information. |
| GET | `/health` | Application health check. |
| GET | `/health/database` | Database connection check. |
| GET | `/customers` | Retrieve customers with pagination. |
| GET | `/customers/{customer_id}` | Retrieve a specific customer. |
| POST | `/customers` | Create a customer. |
| PUT | `/customers/{customer_id}` | Update a customer. |
| DELETE | `/customers/{customer_id}` | Delete a customer and remove its profile if no associated customers remain. |

The API includes request validation, HTTP error handling, and database integrity checks.

Detailed installation, configuration, execution, and endpoint instructions are available in [`api/README.md`](api/README.md).

## 10. Installation and Reproducibility

### Requirements

- Python 3.13 or compatible version.
- PostgreSQL.
- DBeaver or another PostgreSQL client.
- Git.

### Clone the repository

```bash
git clone https://github.com/Krasgod/Proyecto_Bases_De_Datos.git
cd Proyecto_Bases_De_Datos
```

### Create and activate a virtual environment

On Windows PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

### Install dependencies

```powershell
python -m pip install -r requirements.txt
```

### Configure database credentials

Create a `.env` file in the project root:

```env
DB_HOST=localhost
DB_PORT=5433
DB_NAME=olist_db
DB_USER=postgres
DB_PASSWORD=YOUR_PASSWORD
```

Replace `YOUR_PASSWORD` with the local PostgreSQL password.

### Database preparation

1. Create the PostgreSQL database named `olist_db`.
2. Download the original Olist dataset from Kaggle.
3. Place the nine CSV files in `data/original/`.
4. Create the `raw`, `staging`, and `olist` schemas.
5. Import the original CSV files into their corresponding `raw` tables.
6. Execute the SQL scripts in the following order:

| Script | Purpose |
|---|---|
| `01_data_profiling.sql` | Explore and profile the original data. |
| `02_staging.sql` | Create and populate staging tables. |
| `03_normalization.sql` | Create and populate the normalized schema. |
| `04_advanced_queries.sql` | Execute analytical SQL queries. |

The `import_reviews.py` script is provided for importing the reviews CSV using Pandas and Psycopg.

### Run the API

From the project root:

```powershell
python -m uvicorn api.main:app --reload
```

Access the interactive API documentation at:

http://127.0.0.1:8000/docs

**Important:** Database credentials must remain in the local `.env` file and must never be committed to GitHub.

## 11. Project Validation

The implementation was validated through:

- Record count comparisons between raw, staging, and normalized tables.
- Primary key and foreign key checks.
- Detection of orphan records.
- Verification of duplicate removal and data quality issues.
- Execution of all ten advanced SQL queries.
- API endpoint tests using Swagger UI.
- CRUD operations using temporary test records.
- Verification that temporary records were removed after testing.

The original dataset remains unchanged in the `raw` schema.

## 12. Project Status

The main development stages have been completed:

- [x] Dataset acquisition and initial exploration.
- [x] Data profiling and quality analysis.
- [x] Staging table implementation.
- [x] Relational database design and normalization.
- [x] Data migration into the normalized schema.
- [x] Advanced SQL analytical queries.
- [x] REST API development with CRUD operations.
- [x] API testing and validation.
- [x] Technical documentation.

## 13. Author

Developed as an academic database project focused on relational database design, SQL analysis, data processing, and REST API development.
