-- 1.Find customers who have never placed an order
select * from customers
where customer_id not in (select distinct customer_id from orders);

-- 2.Find products that have never been reviewed
select * from products
where product_id not in (select distinct product_id from reviews);

-- 3.Find customers who have placed more than two orders
select customer_id,customer_name
from customers
where customer_id in (select customer_id
from orders
group by customer_id
having count(*) >= 2);

-- 4.Find products priced above the average product price
select product_name,price
from products
where price > (select avg(price) from products);

-- 5.Find customers whose spending is above average customer spending
select c.customer_name,sum(oi.quantity*oi.unit_price) as Total_Spending
from customers c 
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
where o.order_status = "Completed"
group by c.customer_name
having Total_Spending > (
select avg(customer_spend) from
(
	select sum(oi2.quantity * oi2.unit_price) as customer_spend
	from orders o2 join order_items oi2
	on o2.order_id = oi2.order_id
	where o2.order_status = "Completed"
	group by o2.customer_id
)as Avg_Stats
)order by Total_Spending desc;

-- 6.Find the customer who placed the highest number of orders
select c.customer_id,c.customer_name,count(o.order_id) as No_Of_Orders
from customers c join orders o on c.customer_id = o.customer_id
group by c.customer_id,c.customer_name 
having count(o.order_id) = (select max(order_count) from(
	select count(order_id) as order_count
    from orders
    group by customer_id
)as Max_Orders
)order by c.customer_id;

-- 7.Find the second-highest product
select product_name,price from
products
where price = (select distinct price from products
order by price desc
limit 1 offset 1);

-- 8.Find products with ratings above the average rating
select p.product_name,r.rating
from products p join reviews r 
on p.product_id = r.product_id
where r.rating > (select avg(rating) from reviews);

-- 9.Find the most expensive product in each category
select ca.category_name,p.product_name,p.price
from products p 
join categories ca on p.category_id = ca.category_id
where p.price = (
	select max(price) from products
    where category_id = p.category_id
);

-- 10.Find customers who purchased products from at least three different categories
select customer_id,customer_name 
from customers
where customer_id in(
	select o.customer_id from orders o
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where o.order_status = "Completed"
    group by o.customer_id
    having count(distinct p.category_id) <= 3
);