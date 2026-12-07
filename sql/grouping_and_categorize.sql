-- 1.Count customers by city
select city,count(*) as No_Of_Customers
from customers
group by city;

-- 2.Count products by category
select category_id,count(*) as No_Of_Products
from products
group by category_id;

-- 3.Calculate average product price by category
select category_id,avg(price) as Average_Product_Price
from products
group by category_id;

-- 4.Find categories having more than five products
select category_id,count(*) as No_Of_Products
from products
group by category_id
having count(*) > 5;

-- 5.Calculate total quantity sold for each product
select product_id,sum(quantity) as Total_Quantity_Sold
from order_items
group by product_id;

-- 6.Find payment methods used by customers and count them
select payment_method,count(*) as Payment_Method_Used_By_Customers
from payments
group by payment_method;

-- 7.Classify customers by age using CASE WHEN
select * , case 
when age < 25 then "Young"
when age >= 25 and age <= 30 then "Adult" 
when age > 30 and age <= 60 then "Middle-Aged"
else "Senior Citizen"
end as Age_Category from customers;

-- 8.Classify products into budget,standard and premium price bands
select *, case
when price <= 100 then "Budget"
when price > 100 and price <= 2000 then "Standard"
else "Premium"
end as Price_Band from products;

-- 9.Classify product ratings as Poor,Average,Good or Excellent
select *,case
when rating <= 2 then "Poor"
when rating > 2 and rating <= 3 then "Average"
when rating > 3 and rating <= 4 then "Good"
else "Excellent"
end as Rating_Message from reviews;

-- 10.Find cities having more than 10 customers
select city,count(*) as No_Of_Customers
from customers
group by city
having count(*) > 10;