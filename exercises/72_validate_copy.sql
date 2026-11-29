-- 72_validate_copy.sql
-- Track: data quality and change.
-- Builds on: 68_add_column_backfill.sql (changing data that exists), 24_reconcile_two_lists.sql (compare two lists), 18_data_quality_checks.sql (checks as queries).
-- Next: a repeatable checks script that runs all checks and prints PASS or FAIL (planned).
-- Practice: after copying data from an old table to a new one, prove the copy is right: row counts, totals, missing rows, changed rows.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE old_orders (id INTEGER PRIMARY KEY, customer TEXT, amount REAL);
INSERT INTO old_orders VALUES (1,'Sam',10.5),(2,'Lee',20),(3,'Noor',15.25),(4,'Kai',8),(5,'Mia',30);

-- The "new" table, copied with two deliberate mistakes: row 4 was lost and row 3's amount was rounded.
CREATE TABLE new_orders (id INTEGER PRIMARY KEY, customer TEXT, amount REAL);
INSERT INTO new_orders SELECT id, customer, amount FROM old_orders WHERE id <> 4;
UPDATE new_orders SET amount = 15 WHERE id = 3;

-- Check 1: row counts.
SELECT (SELECT COUNT(*) FROM old_orders) AS old_rows, (SELECT COUNT(*) FROM new_orders) AS new_rows;
-- Expected: 5|4   (different, so something is wrong)

-- Check 2: totals. Equal counts can hide errors, so compare a total too.
SELECT (SELECT SUM(amount) FROM old_orders) AS old_total, (SELECT SUM(amount) FROM new_orders) AS new_total;
-- Expected: 83.75|75.5   (old 83.75 minus Kai 8 minus the 0.25 rounding)

-- Check 3: rows missing from the new table (LEFT JOIN, keep rows with no match).
SELECT o.id, o.customer FROM old_orders o LEFT JOIN new_orders n ON n.id = o.id WHERE n.id IS NULL;
-- Expected: 4|Kai

-- Check 4: rows that exist in both but differ. IS NOT is the NULL-safe "not equal" in SQLite.
SELECT o.id, o.amount AS old_amount, n.amount AS new_amount
FROM old_orders o JOIN new_orders n ON n.id = o.id
WHERE o.customer IS NOT n.customer OR o.amount IS NOT n.amount;
-- Expected: 3|15.25|15.0

-- Check 5: rows only in the new table (extra rows that should not be there).
SELECT n.id FROM new_orders n LEFT JOIN old_orders o ON o.id = n.id WHERE o.id IS NULL;
-- Expected: no rows

-- Summary: one row per check, 0 = fine.
SELECT 'missing' AS check_name, COUNT(*) AS problems FROM old_orders o LEFT JOIN new_orders n ON n.id = o.id WHERE n.id IS NULL
UNION ALL
SELECT 'changed', COUNT(*) FROM old_orders o JOIN new_orders n ON n.id = o.id WHERE o.customer IS NOT n.customer OR o.amount IS NOT n.amount
UNION ALL
SELECT 'extra', COUNT(*) FROM new_orders n LEFT JOIN old_orders o ON o.id = n.id WHERE o.id IS NULL;
-- Expected: missing|1, changed|1, extra|0

-- Gotcha: using = or <> with a NULL value gives NULL (not true), so a plain <> check can miss rows where one side is NULL.
-- IS NOT compares NULLs correctly. SQL Server and PostgreSQL use IS DISTINCT FROM for the same job. Not run there.
