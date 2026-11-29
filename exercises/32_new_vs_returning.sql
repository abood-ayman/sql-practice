-- 32_new_vs_returning.sql
-- Practice: split each month's customers into new (first order ever) and returning, using MIN() per customer and a join.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE orders (order_id INTEGER PRIMARY KEY, customer TEXT, order_date TEXT);
INSERT INTO orders VALUES (1,'ann','2026-01-05'),(2,'bob','2026-01-09'),(3,'ann','2026-02-02'),
 (4,'cy','2026-02-11'),(5,'bob','2026-02-20'),(6,'ann','2026-03-01'),(7,'dee','2026-03-04'),(8,'cy','2026-03-15');

-- 1. Each customer's first month.
SELECT customer, MIN(substr(order_date,1,7)) AS first_month FROM orders GROUP BY customer ORDER BY customer;

-- 2. Per month: how many distinct customers were new and how many returning.
WITH first AS (SELECT customer, MIN(substr(order_date,1,7)) AS first_month FROM orders GROUP BY customer),
     active AS (SELECT DISTINCT customer, substr(order_date,1,7) AS month FROM orders)
SELECT a.month,
       SUM(a.month = f.first_month) AS new_customers,
       SUM(a.month > f.first_month) AS returning_customers
FROM active a JOIN first f ON f.customer = a.customer
GROUP BY a.month ORDER BY a.month;

-- 3. Customers who ordered in January and did NOT order in March (expected: bob).
SELECT DISTINCT customer FROM orders WHERE order_date LIKE '2026-01%'
AND customer NOT IN (SELECT customer FROM orders WHERE order_date LIKE '2026-03%');

-- 4. Gotcha: COUNT(*) on orders counts orders, not customers. Use COUNT(DISTINCT customer) for people.
SELECT substr(order_date,1,7) AS month, COUNT(*) AS orders, COUNT(DISTINCT customer) AS customers FROM orders GROUP BY 1 ORDER BY 1;
