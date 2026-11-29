-- 73_checks_pass_fail.sql
-- Track: data quality and change.
-- Builds on: 72_validate_copy.sql (the checks), 18_data_quality_checks.sql (checks as queries), 33_filter_conditional_counts.sql (conditional counts).
-- Next: put the checks in a view so one SELECT shows the current state (planned).
-- Practice: run many checks in one query and get a PASS or FAIL per check plus one overall result.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE customers (id INTEGER PRIMARY KEY, email TEXT, country TEXT);
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER, amount REAL, order_date TEXT);
INSERT INTO customers VALUES (1,'sam@example.com','EG'),(2,'lee@example.com','SA'),(3,NULL,'EG'),(4,'lee@example.com','SA');
INSERT INTO orders VALUES
 (1,1,10,'2026-03-01'),(2,2,20,'2026-03-02'),(3,9,15,'2026-03-02'),   -- customer 9 does not exist
 (4,1,-5,'2026-03-03'),(5,2,30,'2099-01-01');                          -- negative amount, future date

-- One row per check: how many bad rows, and PASS if zero.
WITH checks AS (
  SELECT 'customer email missing' AS check_name, COUNT(*) AS bad FROM customers WHERE email IS NULL
  UNION ALL
  SELECT 'duplicate emails', COUNT(*) FROM (SELECT email FROM customers WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*) > 1)
  UNION ALL
  SELECT 'orders with unknown customer', COUNT(*) FROM orders o LEFT JOIN customers c ON c.id = o.customer_id WHERE c.id IS NULL
  UNION ALL
  SELECT 'negative or zero amount', COUNT(*) FROM orders WHERE amount <= 0
  UNION ALL
  SELECT 'order date in the future', COUNT(*) FROM orders WHERE order_date > '2026-03-31'
  UNION ALL
  SELECT 'country code not 2 letters', COUNT(*) FROM customers WHERE length(country) <> 2
)
SELECT check_name, bad, CASE WHEN bad = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM checks ORDER BY bad DESC, check_name;
-- Expected (sorted by bad count, then name):
-- customer email missing|1|FAIL
-- duplicate emails|1|FAIL
-- negative or zero amount|1|FAIL
-- order date in the future|1|FAIL
-- orders with unknown customer|1|FAIL
-- country code not 2 letters|0|PASS

-- Overall result: one row.
WITH checks AS (
  SELECT COUNT(*) AS bad FROM customers WHERE email IS NULL
  UNION ALL SELECT COUNT(*) FROM orders WHERE amount <= 0
  UNION ALL SELECT COUNT(*) FROM orders o LEFT JOIN customers c ON c.id = o.customer_id WHERE c.id IS NULL
)
SELECT SUM(bad) AS total_bad, CASE WHEN SUM(bad) = 0 THEN 'ALL PASS' ELSE 'FAILED' END AS overall FROM checks;
-- Expected: 3|FAILED

-- Fix one problem and run the check again: remove the order with the unknown customer.
DELETE FROM orders WHERE customer_id NOT IN (SELECT id FROM customers);
SELECT COUNT(*) AS unknown_customer_orders FROM orders o LEFT JOIN customers c ON c.id = o.customer_id WHERE c.id IS NULL;
-- Expected: 0

-- Gotcha: a check that returns 0 only proves it looked for that problem. Write a check for every rule you care about,
-- and test the check itself against bad data (like the made-up rows above) so you know it can fail.
