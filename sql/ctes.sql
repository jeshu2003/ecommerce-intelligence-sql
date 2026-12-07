-- 1.Calculate total revenue
with Total_Revenue as (
	select sum(oi.quantity*oi.unit_price) as Revenue
    from orders o 
    join order_items oi on o.order_id = oi.order_id
    where o.order_status = "Completed"
)
select Revenue as Total_Revenue
from Total_Revenue;

-- 2.Calculate customer-wise spending
with Customer_Wise_Spending as
(
	select c.customer_name,sum(oi.quantity*oi.unit_price) as Total_Spent
	from customers c 
	join orders o on c.customer_id = o.customer_id
	join order_items oi on o.order_id = oi.order_id
	where o.order_status = "Completed"
	group by c.customer_name
)select * from Customer_Wise_Spending;

-- 3.Calculate Category-Wise Sales
with Category_Sales as(
select ca.category_name,sum(oi.quantity*oi.unit_price) as Total_Sales
from categories ca 
join products p on ca.category_id = p.category_id
join order_items oi on p.product_id = oi.product_id
join orders o on oi.order_id = o.order_id
where o.order_status = "Completed"
group by ca.category_name
)select category_name,round(Total_Sales,2) as Total_Sales
from Category_Sales;

-- 4.Customers with more than three orders
with Customer_Orders as (
	select customer_id,count(order_id) as Total_Orders
    from orders
    group by customer_id
)select c.customer_id,c.customer_name,co.Total_Orders
from customers c join Customer_Orders co
on c.customer_id = co.customer_id 
where co.Total_Orders > 3;

-- 5.calculate total orders and total spending per customer
WITH Customer_Orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS Total_Orders
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
),
Customer_Spending AS (
    SELECT
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) AS Total_Spending
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    COALESCE(co.Total_Orders, 0)              AS Total_Orders,
    ROUND(COALESCE(cs.Total_Spending, 0), 2)  AS Total_Spending
FROM customers c
LEFT JOIN Customer_Orders  co ON c.customer_id = co.customer_id
LEFT JOIN Customer_Spending cs ON c.customer_id = cs.customer_id
ORDER BY Total_Spending DESC;


-- ============================================================

-- 6. Calculate monthly revenue
WITH Monthly_Revenue AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS Month,
        SUM(oi.quantity * oi.unit_price)   AS Revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY Month
)
SELECT
    Month,
    ROUND(Revenue, 2) AS Monthly_Revenue
FROM Monthly_Revenue
ORDER BY Month;

-- 7.Find products generating above-average revenue
WITH Product_Revenue AS (
    SELECT
        pr.product_id,
        pr.product_name,
        SUM(oi.quantity * oi.unit_price) AS Total_Revenue
    FROM products pr
    JOIN order_items oi ON pr.product_id = oi.product_id
    JOIN orders o       ON oi.order_id   = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY pr.product_id, pr.product_name
),
Avg_Revenue AS (
    SELECT AVG(Total_Revenue) AS Avg_Product_Revenue
    FROM Product_Revenue
)
SELECT
    pr.product_name,
    ROUND(pr.Total_Revenue, 2)       AS Total_Revenue,
    ROUND(ar.Avg_Product_Revenue, 2) AS Avg_Revenue
FROM Product_Revenue pr, Avg_Revenue ar
WHERE pr.Total_Revenue > ar.Avg_Product_Revenue
ORDER BY pr.Total_Revenue DESC;

-- 8.Find the highest-selling category
WITH Category_Sales AS (
    SELECT
        ca.category_id,
        ca.category_name,
        SUM(oi.quantity * oi.unit_price) AS Total_Sales
    FROM categories ca
    JOIN products pr    ON ca.category_id = pr.category_id
    JOIN order_items oi ON pr.product_id  = oi.product_id
    JOIN orders o       ON oi.order_id    = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY ca.category_id, ca.category_name
)
SELECT
    category_name,
    ROUND(Total_Sales, 2) AS Total_Sales
FROM Category_Sales
WHERE Total_Sales = (SELECT MAX(Total_Sales) FROM Category_Sales);

-- 9.Calculate completed, cancelled and returned order percentages
WITH Order_Counts AS (
    SELECT
        COUNT(*)                                                          AS Total_Orders,
        SUM(CASE WHEN order_status = 'Completed'  THEN 1 ELSE 0 END)    AS Completed,
        SUM(CASE WHEN order_status = 'Cancelled'  THEN 1 ELSE 0 END)    AS Cancelled,
        SUM(CASE WHEN order_status = 'Returned'   THEN 1 ELSE 0 END)    AS Returned
    FROM orders
),
Order_Percentages AS (
    SELECT
        Total_Orders,
        Completed,
        Cancelled,
        Returned,
        ROUND(Completed * 100.0 / Total_Orders, 2)  AS Completed_Pct,
        ROUND(Cancelled * 100.0 / Total_Orders, 2)  AS Cancelled_Pct,
        ROUND(Returned  * 100.0 / Total_Orders, 2)  AS Returned_Pct
    FROM Order_Counts
)
SELECT
    Total_Orders,
    Completed,   Completed_Pct  AS Completed_Percentage,
    Cancelled,   Cancelled_Pct  AS Cancelled_Percentage,
    Returned,    Returned_Pct   AS Returned_Percentage
FROM Order_Percentages;

-- 10.Find the top five customers by spending
WITH Customer_Spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.city,
        COUNT(DISTINCT o.order_id)               AS Total_Orders,
        SUM(oi.quantity * oi.unit_price)         AS Total_Spending
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY c.customer_id, c.customer_name, c.city
)
SELECT
    customer_id,
    customer_name,
    city,
    Total_Orders,
    ROUND(Total_Spending, 2) AS Total_Spending
FROM Customer_Spending
ORDER BY Total_Spending DESC
LIMIT 5;