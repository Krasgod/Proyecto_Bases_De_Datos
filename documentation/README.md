# Technical Documentation - Olist Database Project

## 1. Overview

This document describes the relational model, functional dependencies, normalization decisions, and entity relationships implemented in the Olist Brazilian E-Commerce database project.

The database was developed using PostgreSQL and is organized into three schemas:

- `raw`: original imported data.
- `staging`: typed and validated data.
- `olist`: final normalized relational schema.

The final schema contains 11 tables.

## 2. Relational Model

The relational model was designed based on the analysis of the nine original Olist dataset tables.

The following entities were implemented:

1. **Customer profiles:** identifies consumers through `customer_unique_id`.
2. **Customers:** stores customer records and their geographic information.
3. **Orders:** contains general information about each order.
4. **Order items:** records the products associated with each order.
5. **Order payments:** stores payment transactions associated with orders.
6. **Order reviews:** contains customer reviews associated with orders.
7. **Products:** stores product attributes.
8. **Sellers:** contains seller information.
9. **Categories:** stores product categories.
10. **Category translations:** stores the available English translations.
11. **Geolocation:** stores geographic records using a generated surrogate key.

## 3. Entity-Relationship Diagram

The following diagram represents the implemented relationships between the normalized tables.

```mermaid
erDiagram
    CUSTOMER_PROFILES ||--o{ CUSTOMERS : identifies
    CUSTOMERS ||--o| ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    ORDERS ||--o{ ORDER_PAYMENTS : has
    ORDERS ||--o{ ORDER_REVIEWS : receives
    PRODUCTS ||--o{ ORDER_ITEMS : included_in
    SELLERS ||--o{ ORDER_ITEMS : supplies
    CATEGORIES ||--o{ PRODUCTS : classifies
    CATEGORIES ||--o| CATEGORY_TRANSLATIONS : translated_as

    CUSTOMER_PROFILES {
        varchar customer_unique_id PK
    }

    CUSTOMERS {
        varchar customer_id PK
        varchar customer_unique_id FK
        varchar customer_zip_code_prefix
        varchar customer_city
        varchar customer_state
    }

    ORDERS {
        varchar order_id PK
        varchar customer_id FK
        varchar order_status
        timestamp order_purchase_timestamp
    }

    ORDER_ITEMS {
        varchar order_id PK, FK
        integer order_item_id PK
        varchar product_id FK
        varchar seller_id FK
        numeric price
        numeric freight_value
    }

    ORDER_PAYMENTS {
        varchar order_id PK, FK
        integer payment_sequential PK
        varchar payment_type
        numeric payment_value
        integer payment_installments
    }

    ORDER_REVIEWS {
        varchar review_id PK
        varchar order_id PK, FK
        integer review_score
    }

    PRODUCTS {
        varchar product_id PK
        integer category_id FK
        numeric product_weight_g
    }

    SELLERS {
        varchar seller_id PK
        varchar seller_city
        varchar seller_state
    }

    CATEGORIES {
        integer category_id PK
        varchar category_name PT
    }

    CATEGORY_TRANSLATIONS {
        integer category_id PK, FK
        varchar category_name_english UK
    }

    GEOLOCATION {
        bigint geolocation_id PK
        varchar geolocation_zip_code_prefix
        numeric geolocation_lat
        numeric geolocation_lng
    }
```

**Relationship notes:**

- A customer profile can be associated with multiple customer records.
- Each customer record is associated with one order in the implemented dataset. The current schema enforces this relationship with a unique constraint on `orders.customer_id`.
- An order can contain multiple items, payments, and reviews.
- A product or seller can appear in multiple order items.
- A category can contain multiple products.
- A category can have at most one English translation in the implemented schema.
- Geolocation remains independent because postal codes are not unique identifiers of geographic locations.

## 4. Functional Dependencies

Functional dependencies were identified using the primary keys, unique constraints, and observed relationships in the dataset.

The main dependencies are:

| Relation | Functional dependency |
|---|---|
| `customer_profiles` | `customer_unique_id → all attributes` |
| `customers` | `customer_id → customer_unique_id, zip_code, city, state` |
| `orders` | `order_id → customer_id, status, timestamps` |
| `products` | `product_id → category_id, product attributes` |
| `sellers` | `seller_id → seller attributes` |
| `categories` | `category_id → category_name` |
| `category_translations` | `category_id → category_name_english` |
| `order_items` | `(order_id, order_item_id) → product_id, seller_id, price, freight_value, shipping_limit_date` |
| `order_payments` | `(order_id, payment_sequential) → payment_type, payment_value, payment_installments` |
| `order_reviews` | `(review_id, order_id) → review_score, comments, timestamps` |
| `geolocation` | `geolocation_id → zip_code, latitude, longitude, city, state` |

These dependencies explain the selection of primary keys and the separation of attributes into independent relations.

### 4.1 Multivalued Dependencies

The order structure contains independent collections of items and payments.

An order can have several items and several payment transactions. The corresponding multivalued dependencies can be represented as:

- `order_id →→ order_items`
- `order_id →→ order_payments`

The profiling process identified 275 orders containing multiple items and multiple payment records.

Combining both collections in a single relation would generate unnecessary combinations between items and payments.

Therefore, `order_items` and `order_payments` were implemented as separate relations linked to `orders`.

## 5. Normalization Process

### 5.1 First Normal Form (1NF)

The model was designed to satisfy First Normal Form by using atomic attribute values and avoiding repeating groups within individual columns.

Each relation has a primary key that identifies its records uniquely.

Composite primary keys are used where necessary:

- `order_items`: `(order_id, order_item_id)`.
- `order_payments`: `(order_id, payment_sequential)`.
- `order_reviews`: `(review_id, order_id)`.

### 5.2 Second Normal Form (2NF)

The model was designed so that non-key attributes depend on the entire primary key.

For example, `order_items` uses the composite primary key `(order_id, order_item_id)`.

The profiling process confirmed that `order_item_id` is not globally unique because its numbering restarts for each order.

The item attributes therefore depend on the complete composite key.

### 5.3 Third Normal Form (3NF)

Transitive dependencies were addressed by separating descriptive information into independent relations.

For example, product records reference categories through `category_id`, while category names and translations are stored separately.

The observed dependency is:

`category_id → category_name`

For available translations:

`category_id → category_name_english`

The original dataset contains 73 distinct categories, while only 71 have English translations. Consequently, translations are stored separately and are optional.

### 5.4 Fourth Normal Form (4NF)

The database design considers independent multivalued relationships associated with orders.

Items and payment transactions represent separate collections that can vary independently for a given order.

Storing these collections in a single relation would introduce unnecessary combinations and redundancy.

The decomposition into `order_items` and `order_payments`, each linked to `orders`, avoids this problem.

This design follows the 4NF principle of separating independent multivalued facts into their own relations.

## 6. Additional Design Decisions

### Customer profiles and customers

The dataset contains repeated `customer_unique_id` values across different `customer_id` records.

Therefore, consumer profiles and customer records were separated into two relations.

This avoids storing repeated profile identifiers as independent profile records.

### Categories and translations

The category translation table was separated from products and categories.

This design supports categories without an available English translation.

The implementation contains 73 categories and 71 translation records.

### Geolocation

The original geolocation data contains repeated postal codes associated with different coordinates and locations.

A postal code therefore cannot be used as a unique primary key.

The normalized table uses a generated `geolocation_id` as its primary key. Exact duplicate records were removed during normalization.

The table remains independent rather than introducing an incorrect foreign key based only on postal code.

## 7. Integrity Constraints

The normalized schema implements:

- Primary keys for entity identification.
- Foreign keys for relational integrity.
- Unique constraints where supported by the observed data.
- Nullable category references for products without an assigned category.
- Composite primary keys for order details, payments, and reviews.

Foreign key validation was performed after migration, with no orphan records detected in the implemented relationships.

## 8. Database Implementation Summary

| Schema | Tables | Purpose |
|---|---:|---|
| `raw` | 9 | Original dataset |
| `staging` | 9 | Typed and validated data |
| `olist` | 11 | Normalized relational model |

The final normalized schema contains:

- 96,096 customer profiles.
- 99,441 customers.
- 99,441 orders.
- 32,951 products.
- 3,095 sellers.
- 112,650 order items.
- 103,886 payment records.
- 99,224 review records.
- 73 categories.
- 71 category translations.
- 738,327 geolocation records after exact duplicate removal.

## 9. Validation

The database implementation was validated through:

1. Record count comparisons between the original, staging, and normalized schemas.
2. Primary key uniqueness checks.
3. Foreign key integrity checks.
4. Identification of duplicate and missing records.
5. Validation of composite keys.
6. Verification of the relationships between normalized tables.
7. Execution of the advanced SQL analytical queries.

The original imported data remains preserved in the `raw` schema.