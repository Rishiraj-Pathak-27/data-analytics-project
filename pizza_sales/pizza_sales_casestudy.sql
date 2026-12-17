CREATE DATABASE IF NOT EXISTS pizza_sales;
USE pizza_sales;

SHOW TABLES;

# order_details table

SELECT * FROM order_details;
DESCRIBE order_details;
SELECT COUNT(*) FROM order_details;

-- some modifications and changes

ALTER TABLE order_details
MODIFY pizza_id VARCHAR(30);

-- order_details indexes

CREATE INDEX idx_order_details_id
ON order_details(order_details_id);

SHOW INDEX FROM order_details;

# orders table
SELECT * FROM orders;
DESCRIBE orders;
SELECT COUNT(*) FROM orders;

-- some modifications and changes

ALTER TABLE orders
MODIFY date DATE;

ALTER TABLE orders
MODIFY time TIME;

-- orders index
CREATE INDEX idx_orders_id
ON orders(order_id);

SHOW INDEX FROM orders;

# pizzas table
SELECT * FROM pizzas;
DESCRIBE pizzas;
SELECT COUNT(*) FROM pizzas;

-- some modifications and changes

ALTER TABLE pizzas
MODIFY pizza_id VARCHAR(50);

ALTER TABLE pizzas
MODIFY pizza_type_id VARCHAR(30);

ALTER TABLE pizzas
MODIFY size CHAR(4);

ALTER TABLE pizzas 
MODIFY size CHAR(4) CHECK (LENGTH(size) <= 4);

INSERT INTO pizzas VALUES
('abcd','dcba','XXXL',59.2);

-- pizzas index

CREATE INDEX idx_pizza_id
ON pizzas(pizza_id);

SHOW INDEX FROM pizzas;

# pizza_type table
ALTER TABLE pizza_type
RENAME TO pizza_types;

SELECT * FROM pizza_types;
DESCRIBE pizza_types;
SELECT COUNT(*) FROM pizza_types;

-- some modifications and changes

ALTER TABLE pizza_types
MODIFY pizza_type_id VARCHAR(30);

ALTER TABLE pizza_types
MODIFY name VARCHAR(50);

ALTER TABLE pizza_types
MODIFY category VARCHAR(50);

ALTER TABLE pizza_types
MODIFY ingredients VARCHAR(500);

-- pizza_types index

CREATE INDEX idx_pizza_type_id
ON pizza_types(pizza_type_id);

SHOW INDEX FROM pizza_types;

-- Questions based on pizza sales case study 

## Basic Questions

# 1. Retrieve the total number of orders placed. 

SELECT * FROM order_details;

SELECT COUNT(*)
FROM orders;

# 2. Calculate the total revenue generated from pizza sales.

SELECT ROUND(SUM(p.price*od.quantity),2) AS total_revenue
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id;

# 3. Identify the highest-priced pizza.

SELECT pt.name AS pizza_name,
	   p.price AS highest_priced_pizza
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;

# 4. Identify the most common pizza size ordered.

SELECT p.size, COUNT(od.order_details_id) AS pizzas_ordered
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY pizzas_ordered DESC
LIMIT 1;

-- for s size

SELECT p.size, COUNT(od.order_details_id) AS pizzas_ordered
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id
WHERE p.size = 'S'
GROUP BY p.size;

-- for m

SELECT p.size, COUNT(od.order_details_id) AS pizzas_ordered
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id
WHERE p.size = 'M'
GROUP BY p.size;

-- for l

SELECT p.size, COUNT(od.order_details_id) AS pizzas_ordered
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id
WHERE p.size = 'L'
GROUP BY p.size;

-- for xl

SELECT p.size, COUNT(od.order_details_id) AS pizzas_ordered
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id
WHERE p.size = 'XL'
GROUP BY p.size;

-- for xxl

SELECT p.size, COUNT(od.order_details_id) AS pizzas_ordered
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id
WHERE p.size = 'XXL'
GROUP BY p.size;


# 5) List the top 5 most ordered pizza types along with their quantities.

SELECT pt.name,
       SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;

-- --------------------------------------------------------------------------------------

## Intermediate Questions

# 1) Join the necessary tables to find the total quantity of each pizza category ordered.

SELECT pt.category AS pizza_category,
	   SUM(od.quantity) AS total_quantity_ordered
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.category
ORDER BY total_quantity_ordered DESC;

# 2) Determine the distribution of orders by hour of the day.

SELECT HOUR(o.time),
	   COUNT(o.order_id) AS total_orders
FROM orders o
GROUP BY HOUR(o.time)
ORDER BY total_orders DESC;

# 3) Join relevant tables to find the category-wise distribution of pizzas.

SELECT pt.category,
	   COUNT(pt.name)
FROM pizza_types pt
GROUP BY pt.category;

# 4) Group the orders by date and calculate the average number of pizzas ordered per day.

SELECT ROUND(AVG(per_day_sales),0) avg_orders_per_day
FROM (
SELECT o.date,
	   SUM(od.quantity) AS per_day_sales
FROM orders o
JOIN order_details od
ON o.order_id = od.order_id
GROUP BY o.date) o2;

# 5) Determine the top 3 most ordered pizza types based on revenue.

SELECT * FROM pizzas;

SELECT pt.name,
	   SUM(p.price * od.quantity) AS revenue,
       COUNT(od.quantity) AS total_pizzas_sold
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 3;

-- ----------------------------------------------------------------------------------------

# Advance Questions

-- 1) Calculate the percentage contribution of each pizza type to total revenue.

# contribution = (revenue of each pizza type/total revenue)*100

## query for each pizza

-- revenue of each pizza type
SELECT pt.name,
	   ROUND(SUM(p.price * od.quantity),2) AS type_revenue
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.name;

-- total revenue
SELECT ROUND(SUM(p.price * od.quantity),2) AS total_revenue
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id;

-- final query

SELECT type_rev.name,
	   type_rev.type_revenue,
       total_rev.total_revenue,
       ROUND((type_rev.type_revenue/total_rev.total_revenue)*100,2) AS contribution
FROM (
	SELECT pt.name,
	   ROUND(SUM(p.price * od.quantity),2) AS type_revenue
	FROM pizza_types pt
	JOIN pizzas p
	ON pt.pizza_type_id = p.pizza_type_id
	JOIN order_details od
	ON p.pizza_id = od.pizza_id
	GROUP BY pt.name
) type_rev
CROSS JOIN (
	SELECT ROUND(SUM(p.price * od.quantity),2) AS total_revenue
    FROM pizzas p
    JOIN order_details od
    ON p.pizza_id = od.pizza_id
) total_rev;

# OR using window function

SELECT pt.name,
	   ROUND(SUM(p.price * od.quantity),2) AS type_revenue,
       ROUND(SUM(SUM(p.price * od.quantity)) OVER(), 2) AS total_revenue,
       ROUND(SUM(p.price * od.quantity) * 100 / SUM(SUM(p.price * od.quantity)) OVER(), 2) AS contribution
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.name;

## query for each pizza category
-- normal method

SELECT type_rev.category,
	   type_rev.type_revenue,
       total_rev.total_revenue,
       ROUND((type_rev.type_revenue / total_rev.total_revenue) * 100,2) AS contribution
FROM ( 
	SELECT pt.category,
		   ROUND(SUM(p.price * od.quantity),2) AS type_revenue
	FROM pizza_types pt
    JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
    JOIN order_details od
    ON p.pizza_id = od.pizza_id
    GROUP BY pt.category
) type_rev
CROSS JOIN(
	SELECT ROUND(SUM(p.price * od.quantity),2) AS total_revenue
    FROM pizzas p
    JOIN order_details od
    ON p.pizza_id = od.pizza_id
)total_rev;

DESCRIBE pizza_types;

-- using window function

SELECT pt.category,
	   ROUND(SUM(p.price * od.quantity),2) AS type_revenue,
       ROUND(SUM(SUM(p.price * od.quantity)) OVER(),2) AS total_revenue,
       ROUND(
			 (SUM(p.price * od.quantity) * 100) / SUM(SUM(p.price * od.quantity)) OVER(), 2
       ) contribution
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.category;

-- 2) Analyze the cumulative(running total) revenue generated over time.
-- eg.

# 300  300
# 200  500
# 100  600
# 1500 2100 

SELECT o.date,
	   ROUND(SUM(p.price * od.quantity),2) AS revenue,
	   ROUND(SUM(SUM(p.price * od.quantity)) OVER(ORDER BY o.date),2) AS cumulative_revenue
FROM orders o
JOIN order_details od
ON o.order_id = od.order_id
JOIN pizzas p
ON od.pizza_id = p.pizza_id
GROUP BY o.date
ORDER BY o.date;

# OR

SELECT rev.date,
	   ROUND(rev.revenue,2) AS revenue,
       ROUND(SUM(SUM(rev.revenue)) OVER(ORDER BY rev.date),2) AS cumulative_revenue
FROM (
SELECT o.date,
	   SUM(p.price * od.quantity) AS revenue
FROM orders o
JOIN order_details od
ON o.order_id = od.order_id
JOIN pizzas p
ON od.pizza_id = p.pizza_id
GROUP BY o.date
) rev
GROUP BY rev.date
ORDER BY rev.date;

-- 3) Determine the top 3 most ordered pizza types based on revenue for each pizza category.

SELECT top_three.name,
	   top_three.category,
       top_three.type_revenue,
       top_three.rnk
FROM 
(
SELECT type_rev.name,
	   type_rev.category,
	   ROUND(type_rev.type_revenue,2) AS type_revenue,
       RANK() OVER w AS rnk 
FROM 
(
	SELECT pt.name,
		   pt.category,
		   SUM(p.price * od.quantity) AS type_revenue
	FROM pizza_types pt
	JOIN pizzas p
	ON pt.pizza_type_id = p.pizza_type_id
	JOIN order_details od
	ON p.pizza_id = od.pizza_id
	GROUP BY pt.name,pt.category
) type_rev
WINDOW w AS (PARTITION BY type_rev.category
            ORDER BY type_rev.type_revenue DESC)) AS top_three
WHERE top_three.rnk <= 3;

