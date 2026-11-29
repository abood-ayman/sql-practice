-- 24_reconcile_two_lists.sql
-- Practice: compare two lists (like two spreadsheets) and find what is missing or different.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE sheet_a (item TEXT PRIMARY KEY, qty INTEGER);
CREATE TABLE sheet_b (item TEXT PRIMARY KEY, qty INTEGER);
INSERT INTO sheet_a VALUES ('pipe',10),('valve',4),('bolt',100),('gasket',20);
INSERT INTO sheet_b VALUES ('pipe',10),('valve',5),('bolt',100),('flange',7);

-- 1. Items only in sheet A.
SELECT item FROM sheet_a EXCEPT SELECT item FROM sheet_b ORDER BY item;

-- 2. Items only in sheet B.
SELECT item FROM sheet_b EXCEPT SELECT item FROM sheet_a ORDER BY item;

-- 3. Items in both sheets but with a different quantity.
SELECT a.item, a.qty AS qty_a, b.qty AS qty_b, b.qty - a.qty AS diff
FROM sheet_a a JOIN sheet_b b ON b.item = a.item WHERE a.qty <> b.qty;

-- 4. One reconciliation report: every item from either sheet with a status.
--    SQLite 3.37 has no FULL JOIN, so a LEFT JOIN is combined with the rows only in B.
SELECT a.item, a.qty AS qty_a, b.qty AS qty_b,
       CASE WHEN b.item IS NULL THEN 'only in A' WHEN a.qty = b.qty THEN 'match' ELSE 'quantity differs' END AS status
FROM sheet_a a LEFT JOIN sheet_b b ON b.item = a.item
UNION ALL
SELECT b.item, NULL, b.qty, 'only in B' FROM sheet_b b WHERE b.item NOT IN (SELECT item FROM sheet_a)
ORDER BY 1;

-- 5. Count per status.
SELECT status, COUNT(*) AS items FROM (
  SELECT CASE WHEN b.item IS NULL THEN 'only in A' WHEN a.qty = b.qty THEN 'match' ELSE 'quantity differs' END AS status
  FROM sheet_a a LEFT JOIN sheet_b b ON b.item = a.item
  UNION ALL
  SELECT 'only in B' FROM sheet_b WHERE item NOT IN (SELECT item FROM sheet_a)
) GROUP BY status ORDER BY status;
