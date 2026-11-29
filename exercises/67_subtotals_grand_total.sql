-- 67_subtotals_grand_total.sql
-- Practice: a report with subtotals per group and a grand total, built with UNION ALL (SQLite has no ROLLUP).
-- PostgreSQL and SQL Server have GROUP BY ROLLUP for this. Not run there.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE sales (region TEXT, product TEXT, amount INTEGER);
INSERT INTO sales VALUES
 ('North','Pens',100),('North','Pens',50),('North','Ink',70),
 ('South','Pens',80),('South','Paper',120),
 ('East','Ink',30);

-- Detail rows, then a subtotal row per region, then one grand total row.
-- The lvl column (0 detail, 1 subtotal, 2 grand total) controls the order: detail first, subtotal after its region, grand total last.
SELECT region, product, total FROM (
  SELECT region, product, SUM(amount) AS total, 0 AS lvl FROM sales GROUP BY region, product
  UNION ALL
  SELECT region, 'Subtotal', SUM(amount), 1 FROM sales GROUP BY region
  UNION ALL
  SELECT 'All regions', 'Grand total', SUM(amount), 2 FROM sales
)
ORDER BY CASE WHEN lvl = 2 THEN 1 ELSE 0 END, region, lvl, product;
-- Expected:
-- East|Ink|30
-- East|Subtotal|30
-- North|Ink|70
-- North|Pens|150
-- North|Subtotal|220
-- South|Paper|120
-- South|Pens|80
-- South|Subtotal|200
-- All regions|Grand total|450

-- Check: the subtotals add up to the grand total (220 + 200 + 30 = 450).
SELECT (SELECT SUM(amount) FROM sales) = (SELECT SUM(s) FROM (SELECT SUM(amount) AS s FROM sales GROUP BY region)) AS totals_match;
-- Expected: 1

-- Share of the grand total per region, using a window over the grouped rows.
SELECT region, SUM(amount) AS total,
       ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS pct
FROM sales GROUP BY region ORDER BY total DESC;
-- Expected: North|220|48.9, South|200|44.4, East|30|6.7
