# SQL Scripts - Olist Database Project

## 1. Overview

This directory contains the SQL scripts developed for the exploration, transformation, normalization, and analysis of the Brazilian E-Commerce Public Dataset by Olist.

The scripts are designed to be executed in PostgreSQL and follow the database development workflow.

## 2. SQL Scripts

| Script | Description |
|---|---|
| `01_data_profiling.sql` | Initial data exploration, quality assessment, duplicate detection, missing values, distributions, and integrity analysis. |
| `02_staging.sql` | Creation and population of typed staging tables, data validation, and preparation for normalization. |
| `03_normalization.sql` | Creation and population of the normalized relational schema, including primary keys, foreign keys, and integrity constraints. |
| `04_advanced_queries.sql` | Advanced analytical queries using joins, aggregations, subqueries, CTEs, and window functions. |

## 3. Execution Order

Execute the scripts in the following order:

1. `01_data_profiling.sql`
2. `02_staging.sql`
3. `03_normalization.sql`
4. `04_advanced_queries.sql`

The scripts must be executed against the PostgreSQL database containing the imported Olist dataset.

## 4. Database Schemas

The project uses three PostgreSQL schemas:

| Schema | Purpose |
|---|---|
| `raw` | Stores the original imported dataset without modifying its contents. |
| `staging` | Contains typed and validated tables. |
| `olist` | Contains the final normalized relational database. |

## 5. Normalized Database

The final schema, `olist`, contains 11 relational tables:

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

Primary keys, foreign keys, unique constraints, and other integrity rules were implemented to support consistent relational data management.

## 6. Analytical Queries

The final script includes ten analytical queries covering:

1. Revenue by product category.
2. Order status distribution.
3. Top sellers by revenue.
4. Seller ranking and revenue participation.
5. Average order payment and transaction values.
6. Payment method analysis.
7. Monthly sales and order trends.
8. Sales distribution by seller state.
9. Best-selling products.
10. Delivery performance by customer state.

## 7. Requirements

- PostgreSQL.
- Original Olist dataset imported into the `raw` schema.
- Access to the `olist_db` database.

For dataset information and full project setup instructions, refer to the main project README.