-- 42_archive_rows_safely.sql
-- Practice: moving old rows to an archive table safely: INSERT ... SELECT, DELETE, one transaction, and a count check.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE orders (order_id INTEGER PRIMARY KEY, customer TEXT, order_date TEXT, total INTEGER);
CREATE TABLE orders_archive (order_id INTEGER PRIMARY KEY, customer TEXT, order_date TEXT, total INTEGER, archived_on TEXT);
INSERT INTO orders VALUES (1,'ann','2025-01-10',50),(2,'bob','2025-06-15',80),(3,'ann','2026-02-01',20),(4,'cy','2026-03-05',90);

-- 1. Preview: which rows are older than 2026-01-01? Always look before deleting.
SELECT * FROM orders WHERE order_date < '2026-01-01' ORDER BY order_id;

-- 2. Move them inside one transaction, so either both steps happen or neither does.
BEGIN;
INSERT INTO orders_archive (order_id, customer, order_date, total, archived_on)
  SELECT order_id, customer, order_date, total, '2026-04-01' FROM orders WHERE order_date < '2026-01-01';
DELETE FROM orders WHERE order_date < '2026-01-01';
COMMIT;

-- 3. Check: nothing lost. 2 rows archived, 2 rows left, 4 in total.
SELECT (SELECT COUNT(*) FROM orders) AS in_orders, (SELECT COUNT(*) FROM orders_archive) AS in_archive,
       (SELECT COUNT(*) FROM orders) + (SELECT COUNT(*) FROM orders_archive) AS total_rows;

-- 4. Run the same move again: nothing matches, so nothing happens (safe to repeat). Without the WHERE, DELETE would remove everything.
BEGIN;
INSERT INTO orders_archive (order_id, customer, order_date, total, archived_on)
  SELECT order_id, customer, order_date, total, '2026-04-02' FROM orders WHERE order_date < '2026-01-01';
DELETE FROM orders WHERE order_date < '2026-01-01';
COMMIT;
SELECT COUNT(*) AS archive_rows_after_repeat FROM orders_archive;

-- 5. Undo a mistake with ROLLBACK: delete inside a transaction, look, then roll back.
BEGIN;
DELETE FROM orders;
SELECT COUNT(*) AS rows_inside_transaction FROM orders;
ROLLBACK;
SELECT COUNT(*) AS rows_after_rollback FROM orders;

-- 6. Gotcha: if the archive table already has the same order_id, the INSERT fails and the transaction should be rolled back, so the DELETE must not run on its own.
