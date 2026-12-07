# Project Overview: E-Commerce Intelligence with SQL

## 1. Purpose

This project uses SQL to answer business questions for a fictional Indian online retailer. It doubles as a structured learning path: each script adds one new skill, from simple `SELECT` statements to multi-CTE reporting queries and window functions.

**Business questions answered**
- How much revenue are we making, and when?
- Which products, categories and cities drive it?
- How healthy is order fulfilment (cancellations, returns, pending)?
- Who are our best, repeat and inactive customers?
- Which products are popular but poorly rated, or well rated but under-sold?

## 2. Tech Stack

| Item | Choice |
|---|---|
| Database | MySQL 8.0+ |
| Language | SQL (DDL, DML, DQL) |
| Features used | Joins, subqueries, CTEs, `WITH RECURSIVE` for data generation, window functions |
| Database name | `ecommerce_analytics` |

## 3. Data Model

```mermaid
erDiagram
    categories ||--o{ products : "has"
    customers  ||--o{ orders   : "places"
    customers  ||--o{ reviews  : "writes"
    products   ||--o{ reviews  : "receives"
    products   ||--o{ order_items : "sold as"
    orders     ||--o{ order_items : "contains"
    orders     ||--o| payments : "paid by"

    categories {
        int category_id PK
        varchar category_name
    }
    customers {
        int customer_id PK
        varchar customer_name
        int age
        varchar gender
        varchar city
        date signup_date
    }
    products {
        int product_id PK
        varchar product_name
        int category_id FK
        decimal price
        int stock
    }
    orders {
        int order_id PK
        int customer_id FK
        date order_date
        varchar order_status
    }
    order_items {
        int item_id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal unit_price
    }
    payments {
        int payment_id PK
        int order_id FK
        varchar payment_method
        varchar payment_status
        decimal amount
    }
    reviews {
        int review_id PK
        int customer_id FK
        int product_id FK
        int rating
        date review_date
    }
```

### Table summary

| Table | Rows | Description |
|---|---:|---|
| `categories` | 10 | Electronics, Clothing, Footwear, Home Appliances, Books, Beauty, Sports, Furniture, Toys, Groceries |
| `customers` | 150 | Name, age, gender, city, signup date |
| `products` | 60 | Product catalogue with price and stock |
| `orders` | 300 | One row per order (IDs 1001–1300), dated 2025-01-02 to 2025-12-31 |
| `order_items` | 500 | Line items; `unit_price` is stored at sale time |
| `payments` | 300 | One payment per order; amount equals the order's item total |
| `reviews` | 200 | Ratings from 1 to 5 |

### Business rules

- **Order statuses:** `Completed` (60%), `Cancelled` (20%), `Pending` (10%), `Returned` (10%).
- **Payment status** is derived from the order: Cancelled → `Refunded`, Pending → `Pending`, otherwise `Paid`.
- **Payment methods:** UPI, Card, Cash, Net Banking.
- **Revenue** in all analysis queries means `quantity * unit_price` on `Completed` orders only.

## 4. Skill Progression

| Script | Focus | Example question |
|---|---|---|
| `04_basic_queries.sql` | `SELECT`, `WHERE`, `LIKE`, `IN`, `BETWEEN`, `DISTINCT`, `LIMIT` | Customers in Chennai, Mumbai or Delhi |
| `05_aggregations.sql` | `COUNT`, `SUM`, `AVG`, `GROUP BY`, `HAVING`, `CASE WHEN` | Cities with more than 10 customers |
| `06_joins.sql` | Two- to four-table joins | Revenue by product category |
| `07_subqueries.sql` | Scalar, `IN`, correlated, derived tables | Most expensive product per category |
| `08_ctes.sql` | Single and chained CTEs | Products with above-average revenue |
| `09_window_functions.sql` | `RANK`, `DENSE_RANK`, `ROW_NUMBER`, `LAG`, `LEAD`, running totals | Month-over-month revenue trend |
| `10_business_analysis.sql` | Business analytics and the final report | One-query KPI dashboard |

## 5. Key Findings

Computed from the final report queries on the sample data.

| Area | Finding |
|---|---|
| Revenue | ₹34,81,456 from 180 completed orders; average order value ₹19,341 |
| Concentration | Electronics = ₹21,65,548 (≈62%); top 3 products ≈ 62% of all revenue |
| Seasonality | Completed orders drop from 18/month (Jan–Jun) to 12/month (Jul–Dec) |
| Order health | 20% cancelled, 10% returned, 10% pending |
| Customers | 15 VIP, 26 Premium, 31 Regular, 18 Occasional, 60 Inactive (of 150) |
| Age profile | 88 Middle-Aged (36–60), 38 Adult (25–35), 24 Young (<25) |
| Declines | Toys and Electronics show the most month-over-month declines |
| Quality risk | LG 27-inch Monitor is #3 by revenue but averages 1.0★ |

Dashboard visual: [`images/dashboard.png`](images/dashboard.png)

## 6. Notes on the Sample Data

- The data is **synthetic**, generated with modular arithmetic. Patterns such as every customer having exactly two orders in two months, identical amounts for different customers, and the sharp step-down in July are artefacts of the generator, not real behaviour.
- Because of this, "repeat customers" (Q3 of the final report) returns all 150 customers.
- Interpret the findings as a demonstration of technique rather than real market insight.

## 7. Query Review Notes

Points worth knowing when reusing the scripts:

| Script | Query | Note |
|---|---|---|
| `final_report` | Q5 (high rating, low sales) | The comment says "median" but the code compares to the **average**. `reviews` and `order_items` are joined directly, which multiplies rows and inflates `Total_Qty_Sold`. The `Completed` filter sits in the `LEFT JOIN ... ON` clause, so non-completed items are still counted. Aggregating reviews and sales in separate CTEs fixes all three. |
| `sub_queries` | Q3 "more than two orders" | Uses `>= 2`; should be `> 2`. |
| `sub_queries` | Q10 "at least three categories" | Uses `<= 3`; should be `>= 3`. |
| `sub_queries` | Q1, Q2 | `NOT IN` returns nothing if the subquery yields a `NULL`; `NOT EXISTS` is safer. |
| `windowfn` | Q6, Q9, Q10 | Include all order statuses, not just `Completed`. That is fine for activity analysis but differs from the revenue queries. |
| `grouping_and_categorize` | Q7 vs `final_report` Q8 | Age bands differ (Adult = 25–30 vs 25–35), so results will not match. |
| `business_analytics` | Q1 | Revenue comes from `payments.amount` for Completed orders; other queries use `order_items`. The two agree on this dataset. |

## 8. How to Extend

- Add indexes on `orders(customer_id, order_date)` and `order_items(order_id, product_id)` and compare `EXPLAIN` plans.
- Build views (for example `v_monthly_revenue`, `v_customer_segments`) from the final report CTEs.
- Add cohort retention analysis using `signup_date`.
- Connect the final queries to Power BI, Tableau or Metabase for a live dashboard.
- Use `payments.payment_status` to analyse refunds and revenue leakage.
