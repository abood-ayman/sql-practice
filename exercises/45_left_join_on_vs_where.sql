-- 45_left_join_on_vs_where.sql
-- Practice: the classic LEFT JOIN trap. A filter in ON keeps unmatched rows, the same filter in WHERE removes them.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE customers (customer_id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE orders (order_id INTEGER PRIMARY KEY, customer_id INTEGER, status TEXT, total INTEGER);
INSERT INTO customers VALUES (1,'Ann'),(2,'Bob'),(3,'Cy');
INSERT INTO orders VALUES (1,1,'paid',50),(2,1,'cancelled',20),(3,2,'cancelled',30);   -- Cy has no orders at all

-- 1. Plain LEFT JOIN: every customer appears, Cy with NULLs.
SELECT c.name, o.order_id, o.status FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id ORDER BY c.name, o.order_id;

-- 2. Filter in WHERE: the NULL rows fail the test, so Bob and Cy disappear. The LEFT JOIN now behaves like an INNER JOIN.
SELECT c.name, o.order_id FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id WHERE o.status = 'paid' ORDER BY c.name;

-- 3. Filter in ON: all customers stay, and only paid orders are matched.
SELECT c.name, o.order_id FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'paid' ORDER BY c.name;

-- 4. If you do want WHERE, allow the NULL case on purpose. Bob is still missing (he has only cancelled orders), so ON is the better fix.
SELECT c.name, o.order_id FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status = 'paid' OR o.order_id IS NULL ORDER BY c.name;

-- 5. Paid total per customer with 0 for people without paid orders (filter in ON, COALESCE on the sum).
SELECT c.name, COALESCE(SUM(o.total), 0) AS paid_total FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'paid' GROUP BY c.customer_id ORDER BY c.name;

-- 6. Rule of thumb: conditions on the right-hand table go in ON. Conditions on the left-hand table can go in WHERE.
