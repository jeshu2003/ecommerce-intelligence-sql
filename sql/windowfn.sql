-- 1. rank products by price using rank()
select
    pr.product_id,
    pr.product_name,
    ca.category_name,
    pr.price,
    rank() over (order by pr.price desc) as price_rank
from products pr
join categories ca on pr.category_id = ca.category_id
order by price_rank;

-- 2. rank customers by total spending using dense_rank()
with customer_spending as (
    select
        o.customer_id,
        sum(oi.quantity * oi.unit_price) as total_spending
    from orders o
    join order_items oi on o.order_id = oi.order_id
    where o.order_status = 'Completed'
    group by o.customer_id
)
select
    c.customer_id,
    c.customer_name,
    c.city,
    round(cs.total_spending, 2)                                    as total_spending,
    dense_rank() over (order by cs.total_spending desc)            as spending_rank
from customers c
join customer_spending cs on c.customer_id = cs.customer_id
order by spending_rank;

-- 3. find the top three products in each category using row_number()
with ranked_products as (
    select
        ca.category_name,
        pr.product_name,
        pr.price,
        row_number() over (partition by pr.category_id order by pr.price desc) as row_num
    from products pr
    join categories ca on pr.category_id = ca.category_id
)
select
    category_name,
    product_name,
    price,
    row_num as rank_in_category
from ranked_products
where row_num <= 3
order by category_name, row_num;

-- 4. calculate a running total of monthly revenue
with monthly_revenue as (
    select
        date_format(o.order_date, '%Y-%m')       as month,
        sum(oi.quantity * oi.unit_price)         as revenue
    from orders o
    join order_items oi on o.order_id = oi.order_id
    where o.order_status = 'Completed'
    group by month
)
select
    month,
    round(revenue, 2)                                                        as monthly_revenue,
    round(sum(revenue) over (order by month rows between unbounded preceding
                                                      and current row), 2)   as running_total
from monthly_revenue
order by month;

-- 5. use lag() to compare monthly revenue
with monthly_revenue as (
    select
        date_format(o.order_date, '%Y-%m')   as month,
        sum(oi.quantity * oi.unit_price)     as revenue
    from orders o
    join order_items oi on o.order_id = oi.order_id
    where o.order_status = 'Completed'
    group by month
)
select
    month,
    round(revenue, 2)                                               as current_revenue,
    round(lag(revenue) over (order by month), 2)                    as prev_month_revenue,
    round(revenue - lag(revenue) over (order by month), 2)          as revenue_change,
    case
        when lag(revenue) over (order by month) is null then 'first month'
        when revenue > lag(revenue) over (order by month) then 'increased'
        when revenue < lag(revenue) over (order by month) then 'decreased'
        else 'no change'
    end as trend
from monthly_revenue
order by month;

-- 6. use lead() to find the next order date for each customer
select
    c.customer_id,
    c.customer_name,
    o.order_id,
    o.order_date                                                               as current_order_date,
    lead(o.order_date) over (partition by o.customer_id order by o.order_date) as next_order_date,
    datediff(
        lead(o.order_date) over (partition by o.customer_id order by o.order_date),
        o.order_date
    )                                                                          as days_until_next_order
from customers c
join orders o on c.customer_id = o.customer_id
order by c.customer_id, o.order_date;

-- 7. find the highest-priced product in each category using window functions
with ranked_prices as (
    select
        ca.category_name,
        pr.product_name,
        pr.price,
        rank() over (partition by pr.category_id order by pr.price desc) as price_rank
    from products pr
    join categories ca on pr.category_id = ca.category_id
)
select
    category_name,
    product_name,
    price
from ranked_prices
where price_rank = 1
order by price desc;

-- 8. calculate each category's percentage contribution to total revenue
with category_revenue as (
    select
        ca.category_id,
        ca.category_name,
        sum(oi.quantity * oi.unit_price) as total_revenue
    from categories ca
    join products pr    on ca.category_id = pr.category_id
    join order_items oi on pr.product_id  = oi.product_id
    join orders o       on oi.order_id    = o.order_id
    where o.order_status = 'Completed'
    group by ca.category_id, ca.category_name
)
select
    category_name,
    round(total_revenue, 2)                                              as total_revenue,
    round(total_revenue * 100.0 / sum(total_revenue) over (), 2)         as revenue_contribution_pct
from category_revenue
order by revenue_contribution_pct desc;

-- 9. find each customer's first order using row_number()
with ranked_orders as (
    select
        c.customer_id,
        c.customer_name,
        o.order_id,
        o.order_date,
        o.order_status,
        row_number() over (partition by o.customer_id order by o.order_date) as row_num
    from customers c
    join orders o on c.customer_id = o.customer_id
)
select
    customer_id,
    customer_name,
    order_id,
    order_date   as first_order_date,
    order_status
from ranked_orders
where row_num = 1
order by first_order_date;

-- 10. find customers with consecutive orders using date comparisons and window functions
with order_dates as (
    select
        customer_id,
        order_id,
        order_date,
        lag(order_date) over (partition by customer_id order by order_date) as prev_order_date
    from orders
),
consecutive_orders as (
    select
        customer_id,
        order_id,
        order_date,
        prev_order_date,
        datediff(order_date, prev_order_date) as days_between_orders
    from order_dates
    where prev_order_date is not null
)
select
    c.customer_id,
    c.customer_name,
    co.order_id,
    co.prev_order_date,
    co.order_date        as current_order_date,
    co.days_between_orders
from consecutive_orders co
join customers c on co.customer_id = c.customer_id
order by co.days_between_orders, c.customer_id;