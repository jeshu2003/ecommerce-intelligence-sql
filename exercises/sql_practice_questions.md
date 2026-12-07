# SQL Practice Questions

Practice questions for the `ecommerce_analytics` database, ordered from beginner to advanced. Try each one yourself before looking at the reference solution in `sql/`.

**Tables:** `categories`, `customers`, `products`, `orders`, `order_items`, `payments`, `reviews` (see [project overview](../docs/project_overview.md) for the schema).

**Conventions used in the reference solutions**
- Revenue = `SUM(quantity * unit_price)` on orders with `order_status = 'Completed'`.
- Order statuses: `Completed`, `Cancelled`, `Pending`, `Returned`.

**Difficulty:** 🟢 Easy · 🟡 Medium · 🔴 Hard

---

## 1. Data Retrieval (`04_basic_queries.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟢 | Display all customers. | `SELECT *` |
| 2 | 🟢 | Display only customer names and cities. | Name the columns |
| 3 | 🟢 | Find customers who live in Chennai. | `WHERE` |
| 4 | 🟢 | Find customers whose age is above 30. | Comparison operator |
| 5 | 🟢 | Find customers aged between 20 and 40. | `BETWEEN` |
| 6 | 🟢 | Find customers whose names start with "A". | `LIKE 'A%'` |
| 7 | 🟢 | Display customers in descending order of age. | `ORDER BY ... DESC` |
| 8 | 🟢 | Display the first 10 customers. | `LIMIT` |
| 9 | 🟢 | Find customers who live in Chennai, Mumbai or Delhi. | `IN (...)` |
| 10 | 🟢 | Find the unique cities. | `DISTINCT` |

## 2. Aggregations (`05_aggregations.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟢 | Count the total number of customers. | `COUNT(*)` |
| 2 | 🟢 | Count the total number of products. | `COUNT(*)` |
| 3 | 🟢 | Calculate the average product price. | `AVG` |
| 4 | 🟢 | Find the most expensive product. | `ORDER BY ... LIMIT 1` |
| 5 | 🟢 | Find the cheapest product. | `ORDER BY ... LIMIT 1` |
| 6 | 🟢 | Calculate the total available stock. | `SUM` |
| 7 | 🟢 | Count orders by order status. | `GROUP BY` |
| 8 | 🟢 | Calculate total payment amounts. | `SUM` |
| 9 | 🟢 | Find the average customer age. | `AVG` |
| 10 | 🟢 | Find the average product rating. | `AVG` on `reviews` |

## 3. Grouping and Categorizing (`05_aggregations.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟢 | Count customers by city. | `GROUP BY city` |
| 2 | 🟢 | Count products by category. | `GROUP BY category_id` |
| 3 | 🟢 | Calculate the average product price by category. | `AVG` + `GROUP BY` |
| 4 | 🟡 | Find categories that have more than five products. | `HAVING` |
| 5 | 🟢 | Calculate the total quantity sold for each product. | `SUM(quantity)` on `order_items` |
| 6 | 🟢 | Find the payment methods used and count each. | `GROUP BY payment_method` |
| 7 | 🟡 | Classify customers by age (Young / Adult / Middle-Aged / Senior Citizen). | `CASE WHEN` |
| 8 | 🟡 | Classify products into Budget, Standard and Premium price bands. | `CASE WHEN` |
| 9 | 🟡 | Classify ratings as Poor, Average, Good or Excellent. | `CASE WHEN` |
| 10 | 🟡 | Find cities that have more than 10 customers. | `HAVING COUNT(*) > 10` |

## 4. Joins (`06_joins.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟢 | Display customer names with their order IDs. | `customers` ⨝ `orders` |
| 2 | 🟢 | Display product names with their category names. | `products` ⨝ `categories` |
| 3 | 🟢 | Display order IDs with customer names and order dates. | 2-table join |
| 4 | 🟢 | Display order IDs with payment methods and payment statuses. | `orders` ⨝ `payments` |
| 5 | 🟢 | Display customer names, order IDs and order statuses. | 2-table join |
| 6 | 🟢 | Display product names, quantities and unit prices. | `products` ⨝ `order_items` |
| 7 | 🟡 | Display each customer's product names and total quantity purchased (Completed orders). | 4-table join + `GROUP BY` |
| 8 | 🟡 | Calculate total spending by each customer. | `SUM(quantity * unit_price)` |
| 9 | 🟡 | Calculate revenue by product category. | 4-table join |
| 10 | 🟡 | Display customer names, product names, ratings and review dates. | `reviews` as the bridge |

## 5. Subqueries (`07_subqueries.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟡 | Find customers who have never placed an order. | `NOT IN` / `NOT EXISTS` |
| 2 | 🟡 | Find products that have never been reviewed. | `NOT IN` |
| 3 | 🟡 | Find customers who have placed more than two orders. | Subquery with `HAVING` |
| 4 | 🟡 | Find products priced above the average price. | Scalar subquery |
| 5 | 🔴 | Find customers whose spending is above the average customer spending. | Subquery inside `HAVING` |
| 6 | 🔴 | Find the customer(s) with the highest number of orders. | `MAX` over a derived table |
| 7 | 🟡 | Find the second-highest priced product. | `LIMIT 1 OFFSET 1` |
| 8 | 🟡 | Find reviews with ratings above the average rating. | Scalar subquery |
| 9 | 🔴 | Find the most expensive product in each category. | Correlated subquery |
| 10 | 🔴 | Find customers who purchased from at least three different categories. | `COUNT(DISTINCT category_id)` |

## 6. CTEs (`08_ctes.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟡 | Calculate total revenue. | Single CTE |
| 2 | 🟡 | Calculate customer-wise spending. | CTE + joins |
| 3 | 🟡 | Calculate category-wise sales. | CTE + joins |
| 4 | 🟡 | Find customers with more than three orders. | CTE then join back |
| 5 | 🟡 | Calculate total orders and total spending per customer. | Two CTEs + `LEFT JOIN` |
| 6 | 🟡 | Calculate monthly revenue. | `DATE_FORMAT` |
| 7 | 🔴 | Find products generating above-average revenue. | Two chained CTEs |
| 8 | 🟡 | Find the highest-selling category. | `MAX` in the outer query |
| 9 | 🔴 | Calculate completed, cancelled and returned order percentages. | Conditional aggregation |
| 10 | 🟡 | Find the top five customers by spending. | CTE + `LIMIT 5` |

## 7. Window Functions (`09_window_functions.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟡 | Rank products by price. | `RANK()` |
| 2 | 🟡 | Rank customers by total spending. | `DENSE_RANK()` |
| 3 | 🟡 | Find the top three products in each category. | `ROW_NUMBER() OVER (PARTITION BY ...)` |
| 4 | 🔴 | Calculate a running total of monthly revenue. | `SUM() OVER (ORDER BY ... ROWS UNBOUNDED PRECEDING)` |
| 5 | 🔴 | Compare each month's revenue with the previous month and label the trend. | `LAG()` |
| 6 | 🔴 | Find the next order date for each customer and the gap in days. | `LEAD()`, `DATEDIFF` |
| 7 | 🟡 | Find the highest-priced product in each category using window functions. | `RANK() ... = 1` |
| 8 | 🔴 | Calculate each category's percentage of total revenue. | `SUM() OVER ()` |
| 9 | 🟡 | Find each customer's first order. | `ROW_NUMBER() ... = 1` |
| 10 | 🔴 | Find customers with consecutive orders and the days between them. | `LAG()` + `DATEDIFF` |

**Think about it:** when would `RANK()`, `DENSE_RANK()` and `ROW_NUMBER()` return different results on the same data?

## 8. Business Analytics (`10_business_analysis.sql`)

| # | Level | Question | Hint |
|---|---|---|---|
| 1 | 🟡 | Which city generates the highest revenue? | `customers` ⨝ `orders` ⨝ `payments` |
| 2 | 🟡 | What is the best-selling product by quantity? | `SUM(quantity)` + `LIMIT 1` |
| 3 | 🟡 | Which category is the most profitable by sales revenue? | 4-table join |
| 4 | 🟡 | What is the cancellation percentage? | `SUM(CASE ...) * 100.0 / COUNT(*)` |
| 5 | 🟡 | What is the return percentage? | Same pattern as above |
| 6 | 🟢 | What is the most popular payment method? | `COUNT` + `LIMIT 1` |
| 7 | 🔴 | Which customers haven't ordered in the last 90 days of the dataset? | `MAX(order_date) - INTERVAL 90 DAY` |
| 8 | 🔴 | What is the average order value? | Aggregate over a derived table of order totals |
| 9 | 🔴 | Who are the top three customers in each city by spending? | CTE + `RANK() OVER (PARTITION BY city)` |
| 10 | 🟡 | Compare monthly sales revenue and order counts. | `COUNT(DISTINCT order_id)` |

## 9. Final Report Challenges (`10_business_analysis.sql`)

These are open-ended. Compare your approach with the reference solution afterwards.

| # | Level | Challenge |
|---|---|---|
| 1 | 🔴 | Build a monthly sales report with multiple CTEs: total, completed, cancelled and returned orders, revenue and average order value. |
| 2 | 🔴 | Find the top five products by revenue in each category. |
| 3 | 🟡 | Identify repeat customers who ordered in more than one month. |
| 4 | 🟡 | Calculate customer lifetime spending. |
| 5 | 🔴 | Find products with high ratings but low sales. Define "high" and "low" yourself and justify the thresholds. |
| 6 | 🔴 | Identify categories whose monthly revenue declined versus the previous month. |
| 7 | 🔴 | Find customers whose spending increased compared with the previous month. |
| 8 | 🔴 | Build a customer segmentation report (VIP / Premium / Regular / Occasional / Inactive) with age groups. |
| 9 | 🔴 | Build a full product performance report: revenue, quantity, rating, overall rank, rank within category and revenue share. |
| 10 | 🔴 | Build a one-row business dashboard: revenue, order count, average order value, cancellation rate and top category. |

---

## Bonus Challenges

1. Find the average days between a customer's first and second order.
2. Find the month with the highest cancellation rate.
3. Which payment method has the highest total payment amount, and how does that differ from the most-used method?
4. List customers who left a review for a product they never bought.
5. Compare revenue computed from `order_items` with the sum of `payments.amount` per order. Do they always match? Why or why not?
6. Find the top product in each city by quantity sold.
7. Compute a 3-month moving average of revenue.

## Self-Check Tips

- State whether the question asks about **all** orders or only **Completed** ones before you write the query.
- When joining several one-to-many tables (for example `reviews` and `order_items` to the same product), aggregate each one in its own CTE first. Joining them directly multiplies rows and inflates `SUM`s.
- Prefer `NOT EXISTS` over `NOT IN` when the subquery column can contain `NULL`.
- Check the wording: "more than two" is `> 2`, "at least three" is `>= 3`.
