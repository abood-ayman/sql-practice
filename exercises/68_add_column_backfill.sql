-- 68_add_column_backfill.sql
-- Practice: change a table that already has data. ADD COLUMN, backfill old rows, then check nothing was missed.
-- SQLite keeps ALTER TABLE small (ADD COLUMN, RENAME, DROP COLUMN). SQL Server and PostgreSQL allow more. Not run there.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE customers (id INTEGER PRIMARY KEY, full_name TEXT, country_code TEXT);
INSERT INTO customers VALUES (1,'Sam Lee','EG'),(2,'Noor Ali','SA'),(3,'Kai Roe','EG'),(4,'Mia Fox',NULL);

-- Step 1: add the new column. Old rows get NULL (or the DEFAULT if one is given).
ALTER TABLE customers ADD COLUMN region TEXT;
SELECT COUNT(*) AS rows_without_region FROM customers WHERE region IS NULL;
-- Expected: 4

-- Step 2: backfill from a lookup table, not by typing values row by row.
CREATE TABLE country_region (country_code TEXT PRIMARY KEY, region TEXT);
INSERT INTO country_region VALUES ('EG','North Africa'),('SA','Middle East');

UPDATE customers
SET region = (SELECT cr.region FROM country_region cr WHERE cr.country_code = customers.country_code);

-- Step 3: check. Which rows were not filled, and why?
SELECT id, full_name, country_code FROM customers WHERE region IS NULL;
-- Expected: 4|Mia Fox| (no country code, so nothing to look up)

-- Step 4: decide on the leftovers on purpose, instead of leaving NULL by accident.
UPDATE customers SET region = 'Unknown' WHERE region IS NULL;
SELECT region, COUNT(*) FROM customers GROUP BY region ORDER BY region;
-- Expected: Middle East|1, North Africa|2, Unknown|1

-- Adding a column with a default and NOT NULL in one step works in SQLite only WITH a default:
ALTER TABLE customers ADD COLUMN active INTEGER NOT NULL DEFAULT 1;
SELECT SUM(active) FROM customers;
-- Expected: 4
-- Without a DEFAULT, "ADD COLUMN x INTEGER NOT NULL" would fail because the old rows would have no value.
