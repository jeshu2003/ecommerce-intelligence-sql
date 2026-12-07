-- 1. Create a monthly sales report using multiple CTEs
WITH Monthly_Orders AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS Month,
        COUNT(*) AS Total_Orders,
        SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
        SUM(CASE WHEN order_status = 'Returned'  THEN 1 ELSE 0 END) AS Returned,
        SUM(CASE WHEN order_status = 'Completed' THEN 1 ELSE 0 END) AS Completed
    FROM orders
    GROUP BY Month
),
Monthly_Revenue AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS Month,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS Revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY Month
)
SELECT
    mo.Month,
    mo.Total_Orders,
    mo.Completed,
    mo.Cancelled,
    mo.Returned,
    COALESCE(mr.Revenue, 0) AS Revenue,
    ROUND(COALESCE(mr.Revenue, 0) / NULLIF(mo.Completed, 0), 2) AS Avg_Order_Value
FROM Monthly_Orders mo
LEFT JOIN Monthly_Revenue mr ON mo.Month = mr.Month
ORDER BY mo.Month;


-- 2. Find the top five products by revenue in each category
WITH Product_Revenue AS (
    SELECT
        pr.category_id,
        pr.product_id,
        pr.product_name,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS Revenue
    FROM products pr
    JOIN order_items oi ON pr.product_id = oi.product_id
    JOIN orders o       ON oi.order_id   = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY pr.category_id, pr.product_id, pr.product_name
),
Ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY category_id ORDER BY Revenue DESC) AS rnk
    FROM Product_Revenue
)
SELECT ca.category_name, r.product_name, r.Revenue, r.rnk AS Rank_In_Category
FROM Ranked r
JOIN categories ca ON r.category_id = ca.category_id
WHERE r.rnk <= 5
ORDER BY ca.category_name, r.rnk;


-- 3. Identify repeat customers who placed orders in multiple months
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT DATE_FORMAT(o.order_date, '%Y-%m')) AS Active_Months
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING Active_Months > 1
ORDER BY Active_Months DESC;


-- 4. Calculate customer lifetime spending
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    COUNT(DISTINCT o.order_id)                       AS Total_Orders,
    ROUND(SUM(oi.quantity * oi.unit_price), 2)       AS Lifetime_Spending
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY Lifetime_Spending DESC;


-- 5. Find products with high ratings but low sales
-- High rating: avg rating >= 4 | Low sales: total qty sold < overall median
WITH Product_Stats AS (
    SELECT
        pr.product_id,
        pr.product_name,
        ROUND(AVG(r.rating), 2)    AS Avg_Rating,
        COALESCE(SUM(oi.quantity), 0) AS Total_Qty_Sold
    FROM products pr
    LEFT JOIN reviews r     ON pr.product_id = r.product_id
    LEFT JOIN order_items oi ON pr.product_id = oi.product_id
    LEFT JOIN orders o       ON oi.order_id   = o.order_id
        AND o.order_status = 'Completed'
    GROUP BY pr.product_id, pr.product_name
)
SELECT product_name, Avg_Rating, Total_Qty_Sold
FROM Product_Stats
WHERE Avg_Rating >= 4
  AND Total_Qty_Sold < (SELECT AVG(Total_Qty_Sold) FROM Product_Stats)
ORDER BY Avg_Rating DESC, Total_Qty_Sold;


-- 6. Identify categories with declining monthly revenue
WITH Category_Monthly AS (
    SELECT
        ca.category_id,
        ca.category_name,
        DATE_FORMAT(o.order_date, '%Y-%m')           AS Month,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)   AS Revenue
    FROM categories ca
    JOIN products pr    ON ca.category_id  = pr.category_id
    JOIN order_items oi ON pr.product_id   = oi.product_id
    JOIN orders o       ON oi.order_id     = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY ca.category_id, ca.category_name, Month
),
With_Prev AS (
    SELECT *,
           LAG(Revenue) OVER (PARTITION BY category_id ORDER BY Month) AS Prev_Revenue
    FROM Category_Monthly
)
SELECT category_name, Month, Revenue, Prev_Revenue,
       ROUND(Revenue - Prev_Revenue, 2) AS Revenue_Change
FROM With_Prev
WHERE Prev_Revenue IS NOT NULL
  AND Revenue < Prev_Revenue
ORDER BY category_name, Month;


-- 7. Find customers whose spending increased compared with their previous month
WITH Monthly_Spend AS (
    SELECT
        c.customer_id,
        c.customer_name,
        DATE_FORMAT(o.order_date, '%Y-%m')           AS Month,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)   AS Monthly_Spending
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY c.customer_id, c.customer_name, Month
),
With_Prev AS (
    SELECT *,
           LAG(Monthly_Spending) OVER (PARTITION BY customer_id ORDER BY Month) AS Prev_Spending
    FROM Monthly_Spend
)
SELECT customer_name, Month, Monthly_Spending, Prev_Spending,
       ROUND(Monthly_Spending - Prev_Spending, 2) AS Spending_Increase
FROM With_Prev
WHERE Prev_Spending IS NOT NULL
  AND Monthly_Spending > Prev_Spending
ORDER BY Spending_Increase DESC;


-- 8. Create a customer segmentation report using CASE WHEN and CTEs
WITH Customer_Stats AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.city,
        c.age,
        COUNT(DISTINCT o.order_id)                   AS Total_Orders,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)   AS Total_Spending
    FROM customers c
    LEFT JOIN orders o       ON c.customer_id = o.customer_id
        AND o.order_status = 'Completed'
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.customer_name, c.city, c.age
)
SELECT
    customer_name, city, age, Total_Orders, Total_Spending,
    CASE
        WHEN Total_Spending >= 50000 THEN 'VIP'
        WHEN Total_Spending >= 20000 THEN 'Premium'
        WHEN Total_Spending >= 5000  THEN 'Regular'
        WHEN Total_Spending > 0      THEN 'Occasional'
        ELSE 'Inactive'
    END AS Customer_Segment,
    CASE
        WHEN age < 25              THEN 'Young'
        WHEN age BETWEEN 25 AND 35 THEN 'Adult'
        WHEN age BETWEEN 36 AND 60 THEN 'Middle-Aged'
        ELSE 'Senior'
    END AS Age_Group
FROM Customer_Stats
ORDER BY Total_Spending DESC;


-- 9. Create a complete product performance report using JOINs, CTEs and window functions
WITH Product_Sales AS (
    SELECT
        pr.product_id,
        pr.product_name,
        ca.category_name,
        SUM(oi.quantity)                             AS Total_Qty_Sold,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)   AS Total_Revenue
    FROM products pr
    JOIN categories ca  ON pr.category_id  = ca.category_id
    JOIN order_items oi ON pr.product_id   = oi.product_id
    JOIN orders o       ON oi.order_id     = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY pr.product_id, pr.product_name, ca.category_name
),
Product_Reviews AS (
    SELECT product_id,
           ROUND(AVG(rating), 2) AS Avg_Rating,
           COUNT(*)              AS Review_Count
    FROM reviews
    GROUP BY product_id
)
SELECT
    ps.product_name,
    ps.category_name,
    ps.Total_Qty_Sold,
    ps.Total_Revenue,
    COALESCE(pr.Avg_Rating, 0)   AS Avg_Rating,
    COALESCE(pr.Review_Count, 0) AS Review_Count,
    RANK() OVER (ORDER BY ps.Total_Revenue DESC)                               AS Revenue_Rank,
    RANK() OVER (PARTITION BY ps.category_name ORDER BY ps.Total_Revenue DESC) AS Category_Revenue_Rank,
    ROUND(ps.Total_Revenue * 100.0 / SUM(ps.Total_Revenue) OVER (), 2)         AS Revenue_Share_Pct
FROM Product_Sales ps
LEFT JOIN Product_Reviews pr ON ps.product_id = pr.product_id
ORDER BY ps.Total_Revenue DESC;


-- 10. Build a final business dashboard query
-- Contains: Revenue, Order Count, Average Order Value, Cancellation Rate, Top-Selling Category
WITH Revenue_Stats AS (
    SELECT
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS Total_Revenue,
        COUNT(DISTINCT o.order_id)                 AS Completed_Orders
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
),
Order_Stats AS (
    SELECT
        COUNT(*)                                                                 AS Total_Orders,
        SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)             AS Cancelled_Orders
    FROM orders
),
Top_Category AS (
    SELECT ca.category_name,
           SUM(oi.quantity * oi.unit_price) AS Cat_Revenue
    FROM categories ca
    JOIN products pr    ON ca.category_id  = pr.category_id
    JOIN order_items oi ON pr.product_id   = oi.product_id
    JOIN orders o       ON oi.order_id     = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY ca.category_id, ca.category_name
    ORDER BY Cat_Revenue DESC
    LIMIT 1
)
SELECT
    rs.Total_Revenue,
    os.Total_Orders,
    rs.Completed_Orders,
    ROUND(rs.Total_Revenue / NULLIF(rs.Completed_Orders, 0), 2) AS Avg_Order_Value,
    ROUND(os.Cancelled_Orders * 100.0 / NULLIF(os.Total_Orders, 0), 2) AS Cancellation_Rate_Pct,
    tc.category_name AS Top_Selling_Category,
    ROUND(tc.Cat_Revenue, 2) AS Top_Category_Revenue
FROM Revenue_Stats rs, Order_Stats os, Top_Category tc;