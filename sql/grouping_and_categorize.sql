-- 1.Count customers by city
select city,count(*) as No_Of_Customers
from customers
group by city;

-- 2.Count products by category
select category_id,count(*) as No_Of_Products
from products
group by category_id;