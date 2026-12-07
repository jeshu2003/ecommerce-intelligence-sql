-- 1.Display customer names with their order IDs
select c.customer_name,o.order_id
from customers c 
join orders o on c.customer_id = o.customer_id;

-- 2.Display product names with their category names
select p.product_name,ca.category_name
from products p join categories ca
on p.category_id = ca.category_id;

-- 3.Display order IDs with customer names and order dates
 select o.order_id,c.customer_name,o.order_date
 from orders o join customers c 
 on o.customer_id = c.customer_id;
 
 -- 4.Display order IDs with payment methods and payment statuses
 select o.order_id,p.payment_method,p.payment_status
 from orders o join payments p 
 on o.order_id = p.order_id;
 
 -- 5.Display customer names, order IDs and order statuses
 select c.customer_name,o.order_id,
 o.order_status from customers c 
 join orders o on c.customer_id = o.customer_id;
 
 -- 6.Display product names, quantities and unit prices
 select distinct p.product_name,oi.quantity,oi.unit_price
 from products p join order_items oi 
 on p.product_id = oi.product_id;
 
 -- 7.Display customer names, product names and quantities purchased
 select c.customer_name,p.product_name,
 sum(oi.quantity) as Total_Quantity_Purchased
 from customers c 
 join orders o on c.customer_id = o.customer_id
 join order_items oi on o.order_id = oi.order_id
 join products p on oi.product_id = p.product_id
 where o.order_status = "Completed"
 group by c.customer_name,p.product_name
 order by c.customer_name,Total_Quantity_Purchased desc;
 
 -- 8.Calculate total spending by each customers
 select c.customer_name,sum(oi.quantity * oi.unit_price) as Total_Spending
 from customers c 
 join orders o on c.customer_id = o.customer_id 
 join order_items oi on o.order_id = oi.order_id
 where o.order_status = "Completed"
 group by c.customer_name
 order by Total_Spending desc;
 
 -- 9.Calculate revenue by product category
 select ca.category_name,
 sum(oi.quantity * oi.unit_price) as Total_Revenue
 from categories ca
 join products p on ca.category_id = p.category_id
 join order_items oi on p.product_id = oi.product_id
 join orders o on oi.order_id = o.order_id
 where o.order_status = "Completed"
 group by ca.category_name;
 
 -- 10.Display customer names,product names, ratings and review dates
 select c.customer_name,p.product_name,r.rating,r.review_date
 from customers c 
 join reviews r on c.customer_id = r.customer_id 
 join products p on p.product_id = r.product_id;