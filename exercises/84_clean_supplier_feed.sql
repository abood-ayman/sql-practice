-- 84_clean_supplier_feed.sql
-- Track: data quality and change.
-- Builds on: 16_clean_messy_text.sql (trim, case, replace), 14_duplicates.sql (find duplicates), 72_validate_copy.sql (check a copy), 73_checks_pass_fail.sql (PASS/FAIL checks).
-- Next: 85_transaction_all_or_nothing.sql (planned: run a cleaning step safely inside a transaction).
-- Practice: load a messy feed into a raw table, build a clean table from it, and keep the rejected rows with a reason.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE supplier_feed_raw (row_no INTEGER, sku TEXT, name TEXT, price TEXT, qty TEXT);
INSERT INTO supplier_feed_raw VALUES
 (1,' ab-100 ','Blue Pen ','1.50','10'),
 (2,'AB-100','blue pen','1.50','10'),      -- same item as row 1 after cleaning
 (3,'cd-200','Notebook','  4.25','5'),
 (4,'EF-300','Stapler','n/a','3'),          -- price not a number
 (5,'GH-400','Tape','2.00','-4'),           -- negative quantity
 (6,'','Marker','1.10','7');                -- missing sku

-- Step 1: normalise text and numbers in a view (nothing is changed in the raw table).
CREATE VIEW feed_step1 AS
SELECT row_no,
       UPPER(TRIM(sku)) AS sku,
       LOWER(TRIM(name)) AS name,
       CAST(TRIM(price) AS REAL) AS price,
       TRIM(price) AS price_text,
       CAST(TRIM(qty) AS INTEGER) AS qty
FROM supplier_feed_raw;

-- Step 2: say why a row is rejected. CAST('n/a' AS REAL) gives 0.0, so check the text too.
CREATE VIEW feed_reasons AS
SELECT *,
       CASE WHEN sku = '' THEN 'missing sku'
            WHEN price <= 0 THEN 'bad price'
            WHEN qty < 0 THEN 'negative qty'
       END AS reject_reason
FROM feed_step1;

SELECT row_no, sku, name, price, qty, reject_reason FROM feed_reasons ORDER BY row_no;
-- Expected:
-- 1|AB-100|blue pen|1.5|10|
-- 2|AB-100|blue pen|1.5|10|
-- 3|CD-200|notebook|4.25|5|
-- 4|EF-300|stapler|0.0|3|bad price
-- 5|GH-400|tape|2.0|-4|negative qty
-- 6||marker|1.1|7|missing sku

-- Step 3: clean table = accepted rows, one per sku (keep the lowest row_no).
CREATE TABLE supplier_clean AS
SELECT sku, name, price, qty FROM feed_reasons
WHERE reject_reason IS NULL
  AND row_no = (SELECT MIN(r2.row_no) FROM feed_reasons r2 WHERE r2.sku = feed_reasons.sku);
SELECT * FROM supplier_clean ORDER BY sku;
-- Expected: AB-100|blue pen|1.5|10 and CD-200|notebook|4.25|5

-- Step 4: nothing may disappear without a reason. 6 raw = 2 clean + 1 duplicate + 3 rejected.
SELECT (SELECT COUNT(*) FROM supplier_feed_raw) AS raw_rows,
       (SELECT COUNT(*) FROM supplier_clean) AS clean_rows,
       (SELECT COUNT(*) FROM feed_reasons WHERE reject_reason IS NOT NULL) AS rejected,
       (SELECT COUNT(*) FROM feed_reasons WHERE reject_reason IS NULL) - (SELECT COUNT(*) FROM supplier_clean) AS duplicates_dropped;
-- Expected: 6|2|3|1

-- Gotcha: CAST('n/a' AS REAL) is 0.0, not an error, so a bad price shows up as 0. That is why the check is price <= 0.
-- A real price of 0 would also be rejected here, which is a choice to confirm with the data owner.
-- Not covered: SQL Server would use TRY_CAST, which returns NULL for bad text. I have not run that.
