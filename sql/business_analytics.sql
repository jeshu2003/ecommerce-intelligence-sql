-- 1. Find the highest-revenue city
SELECT c.city, SUM(p.amount) AS Total_Revenue
FROM customers c
JOIN orders o   ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id    = p.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.city
ORDER BY Total_Revenue DESC
LIMIT 1;

-- 2. Identify the best-selling product (by total quantity sold)
SELECT pr.product_name,
       SUM(oi.quantity) AS Total_Quantity_Sold
FROM products pr
JOIN order_items oi ON pr.product_id = oi.product_id
JOIN orders o       ON oi.order_id   = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY pr.product_id, pr.product_name
ORDER BY Total_Quantity_Sold DESC
LIMIT 1;

-- 3. Find the most profitable category by sales revenue
SELECT ca.category_name,
       SUM(oi.quantity * oi.unit_price) AS Category_Revenue
FROM categories ca
JOIN products pr    ON ca.category_id  = pr.category_id
JOIN order_items oi ON pr.product_id   = oi.product_id
JOIN orders o       ON oi.order_id     = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY ca.category_id, ca.category_name
ORDER BY Category_Revenue DESC
LIMIT 1;

-- 4. Calculate the cancellation percentage
SELECT
    COUNT(*) AS Total_Orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled_Orders,
    ROUND(
        SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS Cancellation_Percentage
FROM orders;

-- 5. Calculate the return percentage
SELECT
    COUNT(*) AS Total_Orders,
    SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) AS Returned_Orders,
    ROUND(
        SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS Return_Percentage
FROM orders;

-- 6. Find the most popular payment method
SELECT payment_method,
       COUNT(*) AS Times_Used
FROM payments
GROUP BY payment_method
ORDER BY Times_Used DESC
LIMIT 1;

-- 7. Identify customers who haven't placed an order in the last 90 days of the dataset
-- "Last 90 days of the dataset" means 90 days before the most recent order_date
SELECT c.customer_id,
       c.customer_name,
       MAX(o.order_date) AS Last_Order_Date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING Last_Order_Date IS NULL
    OR Last_Order_Date < (SELECT MAX(order_date) - INTERVAL 90 DAY FROM orders);

-- 8. Calculate average order value
SELECT ROUND(AVG(order_total), 2) AS Average_Order_Value
FROM (
    SELECT o.order_id,
           SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.order_id
) AS order_totals;

-- 9. Find the top three customers in each city (by total spending)
WITH Customer_Spending AS (
    SELECT c.city,
           c.customer_id,
           c.customer_name,
           SUM(oi.quantity * oi.unit_price) AS Total_Spending
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY c.city, c.customer_id, c.customer_name
),
Ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY city ORDER BY Total_Spending DESC) AS city_rank
    FROM Customer_Spending
)
SELECT city, customer_name, Total_Spending, city_rank
FROM Ranked
WHERE city_rank <= 3
ORDER BY city, city_rank;

-- 10. Compare monthly sales revenue and order counts
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS Month,
    COUNT(DISTINCT o.order_id)         AS Order_Count,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS Monthly_Revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY Month
ORDER BY Month;