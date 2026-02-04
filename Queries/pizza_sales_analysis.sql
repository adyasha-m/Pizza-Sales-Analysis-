use pizza_sales;

SELECT * FROM pizza_sales.pizza_sales_clean
order by order_id, date, time;



-- SALES
-- Total sale for the year
select round(sum(total_price),2) as total_sales_2015
from pizza_sales_clean;

-- Monthly Sales
select monthname(date), round(sum(total_price),2) as sale
from pizza_sales_clean
group by monthname(date)
order by round(sum(total_price),2) desc;

-- TOp 10 Days with the highest sales
select date, round(sum(total_price),2) as sale
from pizza_sales_clean
group by date
order by round(sum(total_price),2) desc
limit 10;

-- TOp 10 Days with the least sales
select date, round(sum(total_price),2) as sale
from pizza_sales_clean
group by date
order by round(sum(total_price),2)
limit 10;

-- Top 10 Highest selling pizza 
select pizza_name, round(sum(total_price),2) as sale
from pizza_sales_clean
group by pizza_name 
order by round(sum(total_price),2) desc
limit 10;

-- Top 10 Lowest selling pizza 
select pizza_name, round(sum(total_price),2) as sale
from pizza_sales_clean
group by pizza_name 
order by round(sum(total_price),2) 
limit 10;

-- top 10 orders
select order_id, round(sum(total_price),2) as sales
from pizza_sales_clean
group by order_id
order by sales desc
limit 10;

-- Avg order value
with cte as (select order_id, round(sum(total_price),2) as sales
from pizza_sales_clean
group by order_id)

select round(avg(sales),2) as AOV
from cte;

-- What percentage of total revenue comes from the top 10% of orders?
WITH cte AS (
SELECT order_id, SUM(total_price) AS sales,
ROW_NUMBER() OVER (
ORDER BY SUM(total_price) DESC) AS ranking,
COUNT(*) OVER () AS total_orders
FROM pizza_sales_clean
GROUP BY order_id
)
SELECT
ROUND(SUM(CASE WHEN ranking <= 0.1 * total_orders THEN sales ELSE 0 END), 2) AS sale_top_10_percent,
ROUND(SUM(sales), 2) AS total_sales,
ROUND(SUM(CASE  WHEN ranking <= 0.1 * total_orders THEN sales  ELSE 0 END) / SUM(sales) * 100,2) AS top_10_percent_revenue_share
FROM cte;

-- How does revenue vary by weekday vs weekend? 0- Mon 
SELECT
    ROUND(SUM(CASE WHEN WEEKDAY(date) < 5 THEN total_price END), 2) AS weekday_sales,
    ROUND(SUM(CASE WHEN WEEKDAY(date) >= 5 THEN total_price END), 2) AS weekend_sales,
    ROUND(
        SUM(CASE WHEN WEEKDAY(date) >= 5 THEN total_price END)
        / SUM(total_price) * 100,
    2) AS weekend_revenue_percent
FROM pizza_sales_clean;


-- PERFORMANCE
-- Top 10 Highest selling pizza 
select pizza_name, round(sum(total_price),2) as sale
from pizza_sales_clean
group by pizza_name 
order by round(sum(total_price),2) desc
limit 10;

-- Top 10 Lowest selling pizza 
select pizza_name, round(sum(total_price),2) as sale
from pizza_sales_clean
group by pizza_name 
order by round(sum(total_price),2) 
limit 10;

-- Top 10 Highest selling pizza by quantity
select pizza_name, round(sum(quantity),2) as total_quantity
from pizza_sales_clean
group by pizza_name 
order by round(sum(quantity),2) desc
limit 10;

-- Are high-priced pizzas selling less than low-priced ones?
WITH pizza_level AS (
    SELECT
        pizza_name,
        AVG(price) AS price,
        SUM(quantity) AS quantity,
        SUM(total_price) AS revenue
    FROM pizza_sales_clean
    GROUP BY pizza_name
)
select
    case 
        WHEN price < 13 THEN 'Low Priced'
        WHEN price BETWEEN 13 AND 20 THEN 'Mid Priced'
        else 'High Priced'
    end as price_category,
    round(sum(quantity),2) as total_quantity,
    round(sum(revenue),2) as total_revenue
from pizza_level
group by price_category;


-- Which pizzas have high volume but low revenue?
WITH pizza_level AS (
    SELECT
        pizza_name,
        SUM(quantity) AS total_quantity,
        SUM(total_price) AS total_revenue
    FROM pizza_sales_clean
    GROUP BY pizza_name
),
benchmarks AS (
    SELECT
        AVG(total_quantity) AS avg_quantity,
        AVG(total_revenue) AS avg_revenue
    FROM pizza_level
)
SELECT
    p.pizza_name,
    p.total_quantity,
    p.total_revenue
FROM pizza_level p
CROSS JOIN benchmarks b
WHERE 
    p.total_quantity > b.avg_quantity
    AND p.total_revenue < b.avg_revenue
ORDER BY p.total_quantity DESC;


-- What is the average price per pizza category?
select pizza_name, round(avg(price),2) as avg_price
from pizza_sales_clean
group by pizza_name
order by pizza_name;

-- Which pizza size contributes the most to revenue?
select size,
    round(sum(total_price), 2) as total_revenue,
    round(sum(total_price) / (select sum(total_price) from pizza_sales_clean) * 100,2) as revenue_percentage
from pizza_sales_clean
group by size
order by total_revenue desc;



-- CATEGORY AND MENU
--  Which pizza category (Veg, Chicken, Classic, etc.) performs best?
select category,
    round(sum(total_price), 2) as total_revenue,
    round(sum(total_price) / (select sum(total_price) from pizza_sales_clean) * 100,2) as revenue_percentage
from pizza_sales_clean
group by category
order by total_revenue desc;

--  Which category has the highest average order quantity?
with order_category_qty AS (
select order_id, category, SUM(quantity) as order_quantity
from pizza_sales_clean
group by order_id, category
)
select category, round(avg(order_quantity), 2) as avg_order_quantity
from order_category_qty
group by category
order by avg_order_quantity desc;

-- Are certain categories more popular on specific days?
select dayname(date) as day_name, weekday(date) as day_num, category,
sum(quantity) as total_quantity
from pizza_sales_clean
group by day_name, day_num, category
order by day_num, total_quantity desc;



-- Should any category be promoted or discontinued?
-- NO

-- TIME AND DEMAND BASED ANALYSIS

-- Hourly Sale
select hour(time), round(sum(total_price),2) as sale
from pizza_sales_clean
group by hour(time)
order by sale desc;

-- Which day of the week has the highest order volume?
select dayname(date) as day_name, weekday(date) as day_num, 
sum(quantity) as volume
from pizza_sales_clean
group by day_name, day_num
order by volume desc;

-- What time slots should receive maximum staffing?
select hour(time), round(sum(total_price),2) as sale
from pizza_sales_clean
group by hour(time)
order by sale desc;

-- CUSTOMER ORDER BEHAVIOUR
-- What is the average number of pizzas per order?
with cte as (select order_id, 
sum(quantity)  as avg_qty
from pizza_sales_clean
group by order_id)

select round(avg(avg_qty),1) as avg_qty_per_order
from cte;

-- How many orders contain multiple pizzas?
with cte as (select order_id, 
sum(quantity)  as tot_qty
from pizza_sales_clean
group by order_id)

select count(order_id) 
from cte
where tot_qty>1;

-- What proportion of orders include large-sized pizzas?
select round( count(distinct case when size = 'L' then order_id end)
/ count(distinct order_id) * 100, 2) 
as percent_orders_with_large_pizza
from pizza_sales_clean;

-- Are large orders more common during certain hours?
WITH order_sizes AS (
    SELECT
        order_id,
        HOUR(time) AS order_hour,
        SUM(quantity) AS total_pizzas
    FROM pizza_sales_clean
    GROUP BY order_id, order_hour
)
SELECT
    order_hour,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN total_pizzas > 2 THEN 1 ELSE 0 END) AS large_orders,
    ROUND(
        SUM(CASE WHEN total_pizzas > 2 THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
    2) AS large_order_percentage
FROM order_sizes
GROUP BY order_hour
ORDER BY order_hour;


-- OPERATIONAL AND INVENTORY INSIGHTS
-- Which sizes should be stocked more frequently?
select size,
    round(sum(quantity), 2) as total_quantity,
    round(sum(total_price), 2) as total_revenue
from pizza_sales_clean
group by size
order by total_quantity desc;

--  Executive / KPI-Level Questions
-- What are the Top 5 KPIs management should track daily?
SELECT 
    ROUND(SUM(total_price), 2) AS total_revenue
FROM pizza_sales_clean;

SELECT 
    COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales_clean;

SELECT
    ROUND(SUM(total_price) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM pizza_sales_clean;

SELECT
    ROUND(SUM(quantity) / COUNT(DISTINCT order_id), 2) AS avg_pizzas_per_order
FROM pizza_sales_clean;

SELECT
    category,
    ROUND(SUM(total_price), 2) AS total_revenue
FROM pizza_sales_clean
GROUP BY category
ORDER BY total_revenue DESC;



-- Which products drive 80% of revenue (Pareto analysis)?
WITH product_revenue AS (
    SELECT
        pizza_name,
        SUM(total_price) AS revenue
    FROM pizza_sales_clean
    GROUP BY pizza_name
),
ranked_products AS (
    SELECT
        pizza_name,
        revenue,
        SUM(revenue) OVER (ORDER BY revenue DESC) AS cumulative_revenue,
        SUM(revenue) OVER () AS total_revenue
    FROM product_revenue
)
SELECT
    pizza_name,
    ROUND(revenue, 2) AS revenue,
    ROUND(cumulative_revenue / total_revenue * 100, 2) AS cumulative_revenue_percent
FROM ranked_products
WHERE cumulative_revenue / total_revenue <= 0.8;


-- Where is revenue leaking or underperforming?
WITH pizza_metrics AS (
    SELECT
        pizza_name,
        SUM(quantity) AS total_quantity,
        SUM(total_price) AS total_revenue
    FROM pizza_sales_clean
    GROUP BY pizza_name
),
benchmarks AS (
    SELECT
        AVG(total_quantity) AS avg_quantity,
        AVG(total_revenue) AS avg_revenue
    FROM pizza_metrics
)
SELECT
    p.pizza_name,
    p.total_quantity,
    p.total_revenue
FROM pizza_metrics p
CROSS JOIN benchmarks b
WHERE
    p.total_quantity > b.avg_quantity
    AND p.total_revenue < b.avg_revenue
ORDER BY p.total_quantity DESC;

