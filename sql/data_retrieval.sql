-- 1.Display all the customers
select * from customers;

-- 2.Display only customer names and cities
select customer_name,city 
from customers;

-- 3.Find customers who live in Chennai
select * from customers
where city = "Chennai";

-- 4.Find customers whose age is above 30
select * from customers
where age > 30;

-- 5.Find customers between ages 20 and 40
select * from customers
where age between 20 and 40;

-- 6.Find customers whose names start with 'A'
select * from customers
where customer_name like 'A%';

-- 7.Display customers in descending order of age
select * from customers
order by age desc;

-- 8.Display the first 10 customers
select * from customers
limit 10;

-- 9.Find customers who live in Chennai,Mumbai or Delhi
select * from customers
where city in("Chennai","Mumbai","Delhi");

-- 10.Find unique cities
select distinct city from customers;