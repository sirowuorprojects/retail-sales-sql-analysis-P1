-- Q1. View all sales records 
SELECT *
FROM retail.retail_sales_project;

-- Q2. Show customer orders with order ID, product, quantity and total amount
SELECT order_id, customer_name, product_name, quantity, total_amount
FROM retail.retail_sales_project;

-- Q3. Find the completed orders 
SELECT order_id, customer_name, total_amount
FROM retail.retail_sales_project
WHERE order_status = 'Completed';

-- Q4. Find sales in Nairobi and Mombasa 
SELECT order_id, customer_name, city, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE city IN ('Nairobi', 'Mombasa');

-- Q5. Find completed electronics orders 
SELECT order_id, customer_id, customer_name, category, total_amount
FROM retail.retail_sales_project
WHERE category = 'Electronics'
  AND order_status = 'Completed';

-- Q6. Find orders that are not cancelled 
SELECT order_id, customer_name, order_status, total_amount
FROM retail.retail_sales_project
WHERE order_status <> 'Cancelled';

-- Q7. Find orders for Electronics, Furniture and Stationery 
SELECT order_id, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE category IN ('Electronics', 'Furniture', 'Stationery');

-- Q8. Find orders with a total amount from 50 to 200, inclusive
SELECT order_id, customer_name, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE total_amount BETWEEN 50 AND 200;

-- Q9. Find orders placed from 1 January 2026 to 30 June 2026 
SELECT order_id, order_date, customer_name, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE order_date BETWEEN '2026-01-01' AND '2026-06-30';

-- Q10. Find completed orders of 100 or more in Nairobi, Mombasa and Kisumu (17 rows)
SELECT order_id, customer_name, city, product_name, total_amount, order_status
FROM retail.retail_sales_project
WHERE order_status = 'Completed'
  AND total_amount >= 100
  AND city IN ('Nairobi', 'Mombasa', 'Kisumu');