-- 27_in_exists_join_same_answer.sql
-- Practice: three ways to ask "which customers have orders?" (IN, EXISTS, JOIN) and when they differ.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER, total INTEGER NOT NULL);
INSERT INTO customers VALUES (1,'Sara'),(2,'Omar'),(3,'Lina'),(4,'Adam');
INSERT INTO orders VALUES (1,1,50),(2,1,30),(3,2,20),(4,NULL,99);

-- 1. IN: customers whose id appears in orders.
SELECT name FROM customers WHERE id IN (SELECT customer_id FROM orders) ORDER BY name;

-- 2. EXISTS: the same question, asked row by row.
SELECT name FROM customers c WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id) ORDER BY name;

-- 3. JOIN: Sara shows twice because she has two orders (the join repeats the customer).
SELECT c.name FROM customers c JOIN orders o ON o.customer_id = c.id ORDER BY c.name;

-- 4. JOIN with DISTINCT fixes the repeat.
SELECT DISTINCT c.name FROM customers c JOIN orders o ON o.customer_id = c.id ORDER BY c.name;

-- 5. The opposite question, customers with no orders. NOT EXISTS gives the right answer.
SELECT name FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id) ORDER BY name;

-- 6. NOT IN gives NO rows, because one order has a NULL customer_id. This is the trap from the quiz notes.
SELECT name FROM customers WHERE id NOT IN (SELECT customer_id FROM orders) ORDER BY name;

-- 7. NOT IN is safe if the NULLs are removed first.
SELECT name FROM customers WHERE id NOT IN (SELECT customer_id FROM orders WHERE customer_id IS NOT NULL) ORDER BY name;
