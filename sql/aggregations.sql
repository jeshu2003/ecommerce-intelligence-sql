-- 1.Count the total number of customers
select count(*) as Total_no_of_Customers
from customers;

-- 2.Count the total number of products
select count(*) as Total_no_of_Products
from products;

-- 3.Calculate the average product price
select avg(price) as Average_Product_Price
from products;

-- 4.Find the most expensive product
select product_name,price
from products
order by price desc
limit 1;

-- 5.Find the cheapest product
select product_name,price
from products
order by price
limit 1;

-- 6.Calculate the total available stock
select sum(stock) as Total_Available_Stock
from products;

-- 7.Count orders by order status
select order_status,count(*) as No_Of_Orders
from orders
group by order_status;

-- 8.Calculate total payment amounts
select sum(amount) as Total_Payment_Amount
from payments;

-- 9.Find the average customer age
select avg(age) as Average_Customer_Age
from customers;

-- 10.Find the average product rating
select avg(rating) as Average_Product_Rating
from reviews;