## SQL Retail Sales Analysis

CREATE DATABASE IF NOT EXISTS retail;
USE retail;

CREATE TABLE retail_data (
transactions_id INT,
sale_date DATE,
sale_time TIME,
customer_id INT,
gender VARCHAR(15),
age VARCHAR(15),
category VARCHAR(20),
quantity VARCHAR(30),
price_per_unit VARCHAR(15),
cogs VARCHAR(20),
total_sale varchar(15)
) ENGINE=InnoDB;

ALTER TABLE retail_data
RENAME COLUMN quantiy TO quantity;

SELECT * FROM retail_data;

SELECT COUNT(*)
FROM retail_data;

DESCRIBE retail_data;

SHOW TABLE STATUS WHERE NAME = 'retail_data'; # to get the status and info about the current table

## Dataset analysis and NULL values findings

START TRANSACTION;

SET SQL_SAFE_UPDATES = 0;

UPDATE retail_data
SET age = NULL
WHERE age = '';

UPDATE retail_data
SET quantity = NULL
WHERE quantity = '';

UPDATE retail_data
SET price_per_unit = NULL
WHERE price_per_unit = '';

UPDATE retail_data
SET cogs = NULL
WHERE cogs = '';

UPDATE retail_data
SET total_sale = NULL
WHERE total_sale = '';

SELECT *
FROM retail_data
WHERE 
transactions_id IS NULL
OR 
sale_date IS NULL
OR 
sale_time IS NULL
OR
customer_id IS NULL
OR
gender IS NULL
OR 
age IS NULL
OR
category IS NULL
OR
quantity IS NULL
OR
price_per_unit IS NULL
OR 
cogs IS NULL
OR 
total_sale IS NULL;

ALTER TABLE retail_data
MODIFY age INT,
MODIFY quantity INT,
MODIFY price_per_unit INT,
MODIFY cogs FLOAT,
MODIFY total_sale FLOAT;

SET SQL_SAFE_UPDATES = 1;

COMMIT;

## dataset cleaning 
-- by deleting the NULL records we can clean the dataset as we do not have external information with which we can replace NULLS

SET SQL_SAFE_UPDATES = 0;

DELETE FROM retail_data
WHERE
age IS NULL
OR
quantity IS NULL
OR 
price_per_unit IS NULL
OR
cogs IS NULL
OR 
total_sale IS NULL;

SET SQL_SAFE_UPDATES = 1;

SELECT COUNT(*) FROM retail_data; -- 1986

-- Data Exploration (EDA)

-- How Many Sales We have?

SELECT COUNT(*) AS total_sales
FROM retail_data;

-- How Many Customers We have?

SELECT COUNT(*) AS total_customers 
FROM retail_data;

SELECT customer_id,
	   COUNT(*) AS total_customer_ids
FROM retail_data
GROUP BY customer_id;

-- How Many Unique Customers Count We have?

SELECT COUNT(DISTINCT customer_id) AS unique_cust_id
FROM retail_data; 

-- How Many Unique Category We have?

SELECT DISTINCT category
FROM retail_data;

-- ## Data Analysis & Business Key Problems

-- 1) Write a SQL query to retrieve all columns for sales made on '2022-11-05

SELECT *
FROM retail_data
WHERE sale_date = '2022-11-05';

-- 2) Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 4 in the month of Nov-2022:

SELECT *
FROM retail_data
WHERE category = 'Clothing' AND quantity >= 4 AND sale_date >= '2022-11-01' AND sale_date <= '2022-12-01';

-- 3) Write a SQL query to calculate the total sales (total_sale) for each category.:

SELECT category,
	   SUM(total_sale) AS total_sales,
       COUNT(*) AS total_orders
FROM retail_data
GROUP BY category;

-- 4) Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.

SELECT r.category,
	   ROUND(AVG(r.age),2) AS avg_age
FROM retail_data r
WHERE r.category = 'Beauty';

-- 5) Write a SQL query to find all transactions where the total_sale is greater than 1000.

SELECT *
FROM retail_data r
WHERE r.total_sale > 1000;

-- 6) Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.

SELECT r.category,
	   r.gender,
       COUNT(*) AS total_transactions
FROM retail_data r
GROUP BY r.category, r.gender
ORDER BY r.category;

-- 7) Write a SQL query to calculate the average sale for each month. Find out best selling month in each year.

-- avg sale for each month

SELECT r2.month,
	   r2.avg_sale
FROM
(
SELECT MONTH(r.sale_date) AS month,
	   ROUND(AVG(r.total_sale),2) AS avg_sale
FROM retail_data r
GROUP BY month
) r2;

-- best selling month in each year

SELECT r2.year,
	   r2.month,
       r2.avg_sales,
       r2.rnk
FROM 
(
SELECT YEAR(r.sale_date) AS year,
	   MONTH(r.sale_date) AS month,
       ROUND(AVG(r.total_sale),2) AS avg_sales,
       RANK() OVER(
	          PARTITION BY YEAR(r.sale_date)
              ORDER BY AVG(r.total_sale) DESC
              ) AS rnk
FROM retail_data r
GROUP BY year,month
)r2
WHERE r2.rnk = 1;

-- 8) Write a SQL query to find the top 5 customers based on the highest total sales.

SELECT r.customer_id,
	   SUM(r.total_sale) AS total_sales
FROM retail_data r
GROUP BY r.customer_id
ORDER BY total_sales DESC
LIMIT 5;

# OR
 
SELECT total_sale_rank.customer_id,
	   total_sale_rank.total_sales,
       total_sale_rank.rnk
FROM
(SELECT r.customer_id,
	   SUM(r.total_sale) AS total_sales,
       RANK() OVER(
			  ORDER BY SUM(r.total_sale) DESC
              ) AS rnk
FROM retail_data r
GROUP BY r.customer_id) total_sale_rank
WHERE total_sale_rank.rnk <= 5;

-- 9) Write a SQL query to find the number of unique customers who purchased items from each category.

SELECT r.category,
	   COUNT(DISTINCT r.customer_id) AS unique_total_customers
FROM retail_data r
GROUP BY r.category;

-- 10) Write a SQL query to create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17).

SELECT shifts.shift,
	   COUNT(*) AS total_orders
FROM
(SELECT CASE
	       WHEN HOUR(r.sale_time) < 12 THEN 'Morning'
		   WHEN HOUR(r.sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
           ELSE 'Evening'
	   END shift
FROM retail_data r) shifts
GROUP BY shifts.shift;

# OR

WITH hourly_sales
AS 
(SELECT *,
	    CASE
			WHEN HOUR(r.sale_time) < 12 THEN 'Morning'
            WHEN HOUR(r.sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
		END shift
FROM retail_data r
)
SELECT shift,
	   COUNT(*) AS total_orders
FROM hourly_sales
GROUP BY shift;

-- end of project

SELECT * FROM retail_data;