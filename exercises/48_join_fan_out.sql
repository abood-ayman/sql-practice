-- 48_join_fan_out.sql
-- Practice: DISTINCT, COUNT(DISTINCT), and the "fan-out" mistake where a JOIN repeats rows and inflates a SUM.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE orders (id INTEGER PRIMARY KEY, customer TEXT, total INTEGER);
CREATE TABLE items (id INTEGER PRIMARY KEY, order_id INTEGER, product TEXT);
INSERT INTO orders VALUES (1,'ann',100),(2,'bob',50),(3,'ann',30);
INSERT INTO items VALUES (1,1,'pen'),(2,1,'book'),(3,1,'bag'),(4,2,'pen'),(5,3,'pen'),(6,3,'pen');

-- 1. DISTINCT removes repeated values. COUNT(DISTINCT) counts each value once.
SELECT DISTINCT customer FROM orders ORDER BY customer;
SELECT COUNT(customer) AS rows_, COUNT(DISTINCT customer) AS customers FROM orders;

-- 2. Correct total: 180.
SELECT SUM(total) AS real_total FROM orders;

-- 3. The mistake: join to items, then SUM. Order 1 has 3 items, so its 100 is counted 3 times, order 3 twice.
SELECT SUM(o.total) AS inflated_total FROM orders o JOIN items i ON i.order_id = o.id;

-- 4. See the fan-out: rows per order after the join.
SELECT o.id, COUNT(*) AS rows_after_join FROM orders o JOIN items i ON i.order_id = o.id GROUP BY o.id ORDER BY o.id;

-- 5. Fix A: aggregate items first, then join one row per order.
SELECT SUM(o.total) AS fixed_total
FROM orders o JOIN (SELECT order_id, COUNT(*) AS n FROM items GROUP BY order_id) x ON x.order_id = o.id;

-- 6. Fix B: use EXISTS when you only need "has at least one item".
SELECT SUM(total) AS fixed_total_exists FROM orders o WHERE EXISTS (SELECT 1 FROM items i WHERE i.order_id = o.id);

-- 7. COUNT(DISTINCT) rescues counts, but not sums: distinct orders after the join is still 3.
SELECT COUNT(*) AS joined_rows, COUNT(DISTINCT o.id) AS distinct_orders FROM orders o JOIN items i ON i.order_id = o.id;
