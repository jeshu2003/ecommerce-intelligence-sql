# 🛒 E-Commerce Intelligence with SQL

A hands-on SQL analytics project built on a 7-table e-commerce database (MySQL 8+). It progresses from basic retrieval to CTEs, window functions and a full business dashboard query, and answers real questions about revenue, customers, products and order health.

![Dashboard](docs/images/dashboard.png)

> All figures below come from running `final_report.sql` on the sample dataset (150 customers, 60 products, 300 orders, 500 order items, 300 payments, 200 reviews; orders dated 2025-01-02 to 2025-12-31). Revenue counts **Completed** orders only.

---

## 📊 KPI Dashboard

| Metric | Value |
|---|---|
| **Total Revenue** | ₹34,81,456 |
| **Total Orders** | 300 |
| **Completed Orders** | 180 |
| **Average Order Value** | ₹19,341.42 |
| **Cancellation Rate** | 20.0% |
| **Top-Selling Category** | Electronics (₹21,65,548, ~62% of revenue) |

Produced by one query (`final_report.sql`, Q10):

```sql
SELECT rs.Total_Revenue, os.Total_Orders, rs.Completed_Orders,
       ROUND(rs.Total_Revenue / NULLIF(rs.Completed_Orders, 0), 2) AS Avg_Order_Value,
       ROUND(os.Cancelled_Orders * 100.0 / NULLIF(os.Total_Orders, 0), 2) AS Cancellation_Rate_Pct,
       tc.category_name AS Top_Selling_Category
FROM Revenue_Stats rs, Order_Stats os, Top_Category tc;
```

---

## 📈 Charts

### Monthly revenue (₹ thousands)

```mermaid
xychart-beta
    title "Monthly Revenue (₹ thousands) - Completed orders"
    x-axis [Jan, Feb, Mar, Apr, May, Jun, Jul, Aug, Sep, Oct, Nov, Dec]
    y-axis "Revenue (₹ thousands)" 0 --> 700
    bar [653, 262, 548, 322, 132, 144, 522, 210, 329, 193, 79, 86]
```

Revenue is spiky: H1 ran 18 completed orders a month and H2 only 12, and the big months (Jan, Mar, Jul) are driven by a handful of high-ticket electronics orders.

### Average order value (₹ thousands)

```mermaid
xychart-beta
    title "Average Order Value (₹ thousands)"
    x-axis [Jan, Feb, Mar, Apr, May, Jun, Jul, Aug, Sep, Oct, Nov, Dec]
    y-axis "AOV (₹ thousands)" 0 --> 50
    line [36.3, 14.6, 30.4, 17.9, 7.3, 8.0, 43.5, 17.5, 27.4, 16.1, 6.6, 7.2]
```

### Order status mix

```mermaid
pie showData
    title Orders by status (300 total)
    "Completed" : 180
    "Cancelled" : 60
    "Pending" : 30
    "Returned" : 30
```

### Revenue by category

```mermaid
pie showData
    title Revenue by category (₹)
    "Electronics" : 2165548
    "Furniture" : 354038
    "Footwear" : 302300
    "Home Appliances" : 242320
    "Toys" : 147515
    "Clothing" : 141033
    "Other (Sports, Books, Beauty, Groceries)" : 128702
```

### Customer segments

```mermaid
pie showData
    title Customer segments (150 customers)
    "VIP (≥ ₹50,000)" : 15
    "Premium (≥ ₹20,000)" : 26
    "Regular (≥ ₹5,000)" : 31
    "Occasional (> 0)" : 18
    "Inactive" : 60
```

---

## 🏆 Top 10 Products by Revenue

Source: `final_report.sql`, Q9 (JOINs + CTEs + window functions).

| Rank | Product | Category | Units | Revenue (₹) | Share |
|---:|---|---|---:|---:|---:|
| 1 | Dell Inspiron 15 Laptop | Electronics | 18 | 10,61,820 | 30.50% |
| 2 | Sony WH-1000XM5 Wireless Headphones | Electronics | 24 | 7,19,760 | 20.67% |
| 3 | LG 27-inch Full HD Monitor | Electronics | 32 | 3,83,968 | 11.03% |
| 4 | Adidas Runfalcon 3.0 Shoes | Footwear | 36 | 1,43,964 | 4.14% |
| 4 | Amazon Brand Solimo Study Desk | Furniture | 36 | 1,43,964 | 4.14% |
| 6 | Godrej Interio Visitor Chair | Furniture | 24 | 1,10,160 | 3.16% |
| 7 | Barbie Dreamhouse Playset | Toys | 9 | 89,991 | 2.58% |
| 8 | Skechers Go Walk Flex Shoes | Footwear | 16 | 87,984 | 2.53% |
| 9 | IKEA LACK Coffee Table | Furniture | 27 | 80,730 | 2.32% |
| 10 | Philips 750W Mixer Grinder | Home Appliances | 24 | 79,176 | 2.27% |

## 👥 Top 5 Customers by Lifetime Spending

Source: `final_report.sql`, Q4.

| Customer | City | Orders | Lifetime Spending (₹) |
|---|---|---:|---:|
| Aarav Nair | Delhi | 2 | 2,41,160 |
| Aditya Mishra | Bengaluru | 2 | 2,41,160 |
| Aadhya Desai | Mumbai | 2 | 2,38,560 |
| Ananya Bhat | Kolkata | 2 | 2,38,560 |
| Diya Kulkarni | Pune | 2 | 1,81,040 |

---

## 💡 Key Insights

1. **Revenue is highly concentrated.** Electronics earns ~62% of revenue, and three products (laptop, headphones, monitor) alone account for ~62%.
2. **Order volume stepped down in July.** Monthly orders fell from ~30 to ~20 and completed orders from 18 to 12, which pulls revenue down even though AOV spikes in July.
3. **One in five orders is cancelled** (60 of 300), and another 10% are returned. Only 60% of orders turn into revenue.
4. **40% of customers are inactive** (no completed purchase), while 15 VIP customers (10%) are the high-value core.
5. **Declining categories:** Toys (5 month-on-month drops) and Electronics (4) are the most volatile categories.
6. **Revenue vs. satisfaction.** The LG 27-inch Monitor is the #3 revenue product but averages 1.0★ across 3 reviews, and the Dell laptop (#1) averages 3.0★. Both are worth a quality check given how much revenue they carry.

---

## 🗂 Repository Structure

```
ecommerce-intelligence-sql/
├── README.md
├── sql/
│   ├── 01_create_database.sql     # database
│   ├── 02_create_tables.sql       # 7 tables with PK/FK constraints
│   ├── 03_insert_sample_data.sql  # categories, customers, products, orders, items, payments, reviews
│   ├── 04_basic_queries.sql       # SELECT, WHERE, LIKE, IN, DISTINCT
│   ├── 05_aggregations.sql        # COUNT, SUM, AVG, GROUP BY, HAVING, CASE WHEN
│   ├── 06_joins.sql               # multi-table JOINs
│   ├── 07_subqueries.sql          # scalar, correlated and IN/NOT IN subqueries
│   ├── 08_ctes.sql                # single and chained CTEs
│   ├── 09_window_functions.sql    # RANK, DENSE_RANK, ROW_NUMBER, LAG, LEAD, running totals
│   └── 10_business_analysis.sql   # business analytics + final report / dashboard
├── exercises/
│   └── sql_practice_questions.md
└── docs/
    ├── project_overview.md
    └── images/dashboard.png
```

## 🚀 Getting Started

```bash
mysql -u root -p < sql/01_create_database.sql
mysql -u root -p ecommerce_analytics < sql/02_create_tables.sql
mysql -u root -p ecommerce_analytics < sql/03_insert_sample_data.sql
mysql -u root -p ecommerce_analytics < sql/10_business_analysis.sql
```

Requires **MySQL 8.0+** (CTEs, window functions and `WITH RECURSIVE` are used; `03_insert_sample_data.sql` generates orders, items and reviews with recursive CTEs).

## 🧰 Skills Demonstrated

`SELECT / WHERE / ORDER BY` · `GROUP BY / HAVING` · `INNER & LEFT JOIN` · Subqueries (correlated and nested) · CTEs (multi-step) · Window functions (`RANK`, `DENSE_RANK`, `ROW_NUMBER`, `LAG`, `LEAD`, running totals, share of total) · `CASE WHEN` segmentation · Business KPI design

## 📚 More

- 📝 [Practice questions](exercises/sql_practice_questions.md)
- 📖 [Project overview, schema and methodology](docs/project_overview.md)
