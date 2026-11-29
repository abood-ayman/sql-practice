-- 35_lag_lead_change.sql
-- Practice: compare each row with the previous or next row using LAG and LEAD: change, percent change, and trend labels.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite (window functions need 3.25 or newer).
-- Self-contained: it makes its own small table.

CREATE TABLE monthly (product TEXT, month TEXT, units INTEGER);
INSERT INTO monthly VALUES ('pump','2026-01',100),('pump','2026-02',120),('pump','2026-03',90),('pump','2026-04',90),
 ('valve','2026-01',40),('valve','2026-02',50),('valve','2026-03',65);

-- 1. Previous month and the change, per product. The first month has no previous row, so LAG gives NULL.
SELECT product, month, units,
       LAG(units) OVER (PARTITION BY product ORDER BY month) AS prev_units,
       units - LAG(units) OVER (PARTITION BY product ORDER BY month) AS change
FROM monthly ORDER BY product, month;

-- 2. Percent change, rounded. NULLIF protects against dividing by zero.
SELECT product, month, units,
       ROUND(100.0 * (units - LAG(units) OVER w) / NULLIF(LAG(units) OVER w, 0), 1) AS pct_change
FROM monthly WINDOW w AS (PARTITION BY product ORDER BY month) ORDER BY product, month;

-- 3. Label the trend. LAG with a default of 0 as the third argument avoids NULL for the first row.
SELECT product, month, units,
       CASE WHEN LAG(units) OVER w IS NULL THEN 'first'
            WHEN units > LAG(units) OVER w THEN 'up'
            WHEN units < LAG(units) OVER w THEN 'down'
            ELSE 'flat' END AS trend
FROM monthly WINDOW w AS (PARTITION BY product ORDER BY month) ORDER BY product, month;

-- 4. LEAD looks forward: next month's units (NULL for the last month).
SELECT product, month, units, LEAD(units) OVER (PARTITION BY product ORDER BY month) AS next_units
FROM monthly ORDER BY product, month;

-- 5. Gotcha: filtering on a window result needs a subquery, because WHERE runs before window functions. Months that fell:
SELECT product, month, units, prev FROM (
  SELECT product, month, units, LAG(units) OVER (PARTITION BY product ORDER BY month) AS prev FROM monthly
) WHERE units < prev ORDER BY product, month;
