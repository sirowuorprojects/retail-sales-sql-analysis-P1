# Retail Sales Project

**Level:** Beginner  
**Database:** PostgreSQL (`retail_db`)  
**Schema and table:** `retail.retail_sales_project`

## Project Overview

This project uses SQL to explore a retail sales dataset of customer orders from five Kenyan cities during 2026. It covers setting up a database, importing a CSV file, checking data quality, answering business questions and summarising sales performance.

## Objectives

1. **Set up a database:** create a schema and table, then load the sales data.
2. **Check the data:** confirm record counts, unique IDs, missing values and correct totals.
3. **Answer business questions:** select and filter records using SQL.
4. **Analyse sales:** summarise performance by status, category, city, product, customer and month.
5. **Report findings:** turn query results into clear business insights.

## Project Structure

```
├── README.md                           # Project documentation
├── retail_sales_project 1.csv          # Sales dataset
└── RETAIL SALES PROJECT 1 CODES.sql    # SQL queries (Q1 to Q10)
```

## Dataset

The dataset has **96 orders**, **10 customers**, **10 products** and **5 categories**, with order dates from 2 January to 28 December 2026.

| Column | Data type | Description |
|---|---|---|
| `order_id` | VARCHAR(10) | Unique order ID (primary key) |
| `order_date` | DATE | Date of the order (DD/MM/YYYY in the CSV) |
| `customer_id` | VARCHAR(10) | Customer ID |
| `customer_name` | VARCHAR(100) | Customer name |
| `city` | VARCHAR(50) | Nairobi, Mombasa, Kisumu, Nakuru or Machakos |
| `country` | VARCHAR(50) | Kenya |
| `product_id` | VARCHAR(10) | Product ID |
| `product_name` | VARCHAR(100) | Product name |
| `category` | VARCHAR(50) | Accessories, Appliances, Electronics, Furniture or Stationery |
| `quantity` | INT | Units ordered |
| `unit_price` | NUMERIC(10,2) | Price per unit |
| `total_amount` | NUMERIC(10,2) | Quantity × unit price |
| `order_status` | VARCHAR(20) | Completed, Pending or Cancelled |

## Database Setup

### 1. Create the database

```sql
CREATE DATABASE retail_db;

-- The CSV stores dates as day/month/year
ALTER DATABASE retail_db SET datestyle TO 'ISO, DMY';
```

Now connect to `retail_db` (in psql: `\c retail_db`; in pgAdmin: open a new Query Tool on `retail_db`).

### 2. Create the schema and table

```sql
CREATE SCHEMA retail;

CREATE TABLE retail.retail_sales_project (
    order_id       VARCHAR(10) PRIMARY KEY,
    order_date     DATE NOT NULL,
    customer_id    VARCHAR(10) NOT NULL,
    customer_name  VARCHAR(100) NOT NULL,
    city           VARCHAR(50),
    country        VARCHAR(50),
    product_id     VARCHAR(10) NOT NULL,
    product_name   VARCHAR(100),
    category       VARCHAR(50),
    quantity       INT CHECK (quantity > 0),
    unit_price     NUMERIC(10,2) CHECK (unit_price >= 0),
    total_amount   NUMERIC(10,2),
    order_status   VARCHAR(20)
);
```

### 3. Import the data

In psql, run this from the project folder:

```
\copy retail.retail_sales_project FROM 'retail_sales_project 1.csv' WITH (FORMAT csv, HEADER true)
```

In pgAdmin, right-click the table, choose **Import/Export Data**, select the CSV file and turn **Header** on.

## Data Quality Checks

```sql
-- Record, order, customer and product counts
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS orders,
       COUNT(DISTINCT customer_id) AS customers,
       COUNT(DISTINCT product_id) AS products
FROM retail.retail_sales_project;

-- Missing values in any column
SELECT *
FROM retail.retail_sales_project AS r
WHERE NOT (r IS NOT NULL);

-- Totals that do not match quantity x unit price
SELECT *
FROM retail.retail_sales_project
WHERE total_amount <> quantity * unit_price;
```

**Result:** 96 rows with 96 unique order IDs, no missing values and no incorrect totals.

## Business Questions and SQL Queries

### Q1. View all sales records

```sql
SELECT *
FROM retail.retail_sales_project;
```

**Result:** 96 rows

### Q2. Show customer orders with order ID, product, quantity and total amount

```sql
SELECT order_id, customer_name, product_name, quantity, total_amount
FROM retail.retail_sales_project;
```

**Result:** 96 rows

### Q3. Find the completed orders

```sql
SELECT order_id, customer_name, total_amount
FROM retail.retail_sales_project
WHERE order_status = 'Completed';
```

**Result:** 60 rows

### Q4. Find orders from Nairobi and Mombasa

```sql
SELECT order_id, customer_name, city, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE city IN ('Nairobi', 'Mombasa');
```

**Result:** 50 rows

### Q5. Find completed Electronics orders

```sql
SELECT order_id, customer_id, customer_name, category, total_amount
FROM retail.retail_sales_project
WHERE category = 'Electronics'
  AND order_status = 'Completed';
```

**Result:** 20 rows

### Q6. Find orders that are not cancelled

```sql
SELECT order_id, customer_name, order_status, total_amount
FROM retail.retail_sales_project
WHERE order_status <> 'Cancelled';
```

**Result:** 77 rows

### Q7. Find orders for Electronics, Furniture and Stationery

```sql
SELECT order_id, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE category IN ('Electronics', 'Furniture', 'Stationery');
```

**Result:** 66 rows

### Q8. Find orders with a total amount from 50 to 200 (inclusive)

```sql
SELECT order_id, customer_name, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE total_amount BETWEEN 50 AND 200;
```

**Result:** 42 rows

### Q9. Find orders placed from 1 January 2026 to 30 June 2026

```sql
SELECT order_id, order_date, customer_name, product_name, category, total_amount
FROM retail.retail_sales_project
WHERE order_date BETWEEN '2026-01-01' AND '2026-06-30';
```

**Result:** 48 rows

### Q10. Find completed orders of 100 or more in Nairobi, Mombasa and Kisumu

```sql
SELECT order_id, customer_name, city, product_name, total_amount, order_status
FROM retail.retail_sales_project
WHERE order_status = 'Completed'
  AND total_amount >= 100
  AND city IN ('Nairobi', 'Mombasa', 'Kisumu');
```

**Result:** 17 rows

## Sales Analysis

Except for the first summary, these figures count **completed orders only**. The dataset does not state a currency.

### Sales by order status

```sql
SELECT order_status,
       COUNT(*) AS orders,
       SUM(total_amount) AS total_value
FROM retail.retail_sales_project
GROUP BY order_status
ORDER BY total_value DESC;
```

| Status | Orders | Total value |
|---|---:|---:|
| Completed | 60 | 9,318.01 |
| Cancelled | 19 | 5,215.54 |
| Pending | 17 | 2,655.37 |

### Revenue by category

```sql
SELECT category,
       COUNT(*) AS orders,
       SUM(quantity) AS units_sold,
       SUM(total_amount) AS revenue
FROM retail.retail_sales_project
WHERE order_status = 'Completed'
GROUP BY category
ORDER BY revenue DESC;
```

| Category | Orders | Units | Revenue | Share |
|---|---:|---:|---:|---:|
| Furniture | 14 | 42 | 3,180.75 | 34.1% |
| Electronics | 20 | 63 | 2,811.65 | 30.2% |
| Appliances | 4 | 6 | 1,799.94 | 19.3% |
| Accessories | 13 | 42 | 1,144.25 | 12.3% |
| Stationery | 9 | 23 | 381.42 | 4.1% |

### Revenue by city

```sql
SELECT city,
       COUNT(*) AS orders,
       SUM(total_amount) AS revenue
FROM retail.retail_sales_project
WHERE order_status = 'Completed'
GROUP BY city
ORDER BY revenue DESC;
```

| City | Orders | Revenue | Share |
|---|---:|---:|---:|
| Nairobi | 14 | 3,419.66 | 36.7% |
| Nakuru | 14 | 2,314.95 | 24.8% |
| Kisumu | 12 | 1,840.37 | 19.8% |
| Mombasa | 13 | 1,189.11 | 12.8% |
| Machakos | 7 | 553.92 | 5.9% |

### Revenue by product

```sql
SELECT product_name,
       COUNT(*) AS orders,
       SUM(quantity) AS units_sold,
       SUM(total_amount) AS revenue
FROM retail.retail_sales_project
WHERE order_status = 'Completed'
GROUP BY product_name
ORDER BY revenue DESC;
```

| Product | Orders | Units | Revenue |
|---|---:|---:|---:|
| Office Chair | 4 | 15 | 2,242.50 |
| Espresso Machine | 4 | 6 | 1,799.94 |
| Bluetooth Speaker | 8 | 28 | 1,652.00 |
| Desk Lamp | 10 | 27 | 938.25 |
| Backpack | 4 | 17 | 769.25 |
| Laptop Stand | 6 | 19 | 759.81 |
| Wireless Mouse | 6 | 16 | 399.84 |
| Water Bottle | 9 | 25 | 375.00 |
| Pen Set | 6 | 15 | 277.50 |
| Notebook Pack | 3 | 8 | 103.92 |

### Top 5 customers

```sql
SELECT customer_id, customer_name,
       COUNT(*) AS orders,
       SUM(total_amount) AS revenue
FROM retail.retail_sales_project
WHERE order_status = 'Completed'
GROUP BY customer_id, customer_name
ORDER BY revenue DESC
LIMIT 5;
```

| Customer | Orders | Revenue |
|---|---:|---:|
| John Mwangi | 6 | 1,886.67 |
| Grace Otieno | 8 | 1,635.90 |
| Peter Kimani | 8 | 1,449.23 |
| Amina Hassan | 2 | 1,123.25 |
| Lucy Wanjiru | 6 | 865.72 |

### Monthly sales trend

```sql
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month,
       COUNT(*) AS orders,
       SUM(total_amount) AS revenue
FROM retail.retail_sales_project
WHERE order_status = 'Completed'
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;
```

| Month (2026) | Orders | Revenue |
|---|---:|---:|
| January | 5 | 2,032.67 |
| February | 5 | 661.49 |
| March | 4 | 619.24 |
| April | 6 | 1,333.74 |
| May | 7 | 609.69 |
| June | 6 | 942.43 |
| July | 4 | 405.50 |
| August | 3 | 666.98 |
| September | 2 | 278.00 |
| October | 6 | 786.22 |
| November | 6 | 223.66 |
| December | 6 | 758.39 |

### Average order value

```sql
SELECT ROUND(AVG(total_amount), 2) AS average_order_value
FROM retail.retail_sales_project
WHERE order_status = 'Completed';
```

**Result:** 155.30

## Key Findings

- **Completed revenue is 9,318.01** from 60 orders, an average of 155.30 per order.
- **Cancellations are significant:** 19 of 96 orders (19.8%) were cancelled, worth 5,215.54. Another 17 orders (2,655.37) are still pending.
- **Furniture and Electronics lead**, together earning 64.3% of completed revenue.
- **Office Chair is the top product** by revenue (2,242.50), while Bluetooth Speaker sold the most units (28).
- **Nairobi is the strongest city** with 36.7% of completed revenue. Machakos is the smallest at 5.9%.
- **January was the best month** (2,032.67) and September had the fewest completed orders (2).

## Recommendations

1. Record the reason for each cancellation and review high-value cancelled orders first.
2. Follow up on pending orders so they can be completed.
3. Keep key Furniture and Electronics products well stocked.
4. Test promotions in Mombasa and Machakos, where revenue is lowest.

## Limitations

- The dataset is small (96 orders), so trends should be read with caution.
- It has no cost data, so profit cannot be calculated.
- It covers one year only, so seasonal patterns cannot be confirmed.
- Some orders are dated late December 2026. Check these dates before relying on December figures.

## Skills Demonstrated

`CREATE TABLE` · `SELECT` · `WHERE` · `AND` · `IN` · `BETWEEN` · `<>` · `GROUP BY` · `ORDER BY` · `LIMIT` · `COUNT` · `SUM` · `AVG` · `ROUND` · `TO_CHAR`

## How to Use

1. Clone or download this repository.
2. Follow the steps under **Database Setup**.
3. Open `RETAIL SALES PROJECT 1 CODES.sql` and run the queries one at a time.

## Author

**[Your Name]**  
GitHub: [your-github-username](https://github.com/your-github-username)
